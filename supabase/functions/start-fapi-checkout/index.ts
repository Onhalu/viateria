import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  createClient,
  type SupabaseClient,
} from "https://esm.sh/@supabase/supabase-js@2.47.10";
import {
  appendFapiPrefill,
  callerCanReadChallenge,
  checkoutAmountCents,
  checkoutDedupePlan,
  readIdempotencyKey,
  fapiPrefillParams,
  httpUrlOrNull,
  isMissingSchemaObject,
  parseRewardVariant,
  selectActiveDiscountStripe,
  selectActivePrice,
  selectSaleFormUrl,
  type PriceRow,
  type SaleFormRow,
  type DiscountStripe,
  type PromoAssignment,
  type PromoTargetType,
} from "../_shared/fapi.ts";
import { fetchOfferForFormUrl } from "../_shared/fapi_offer.ts";
import { corsHeaders, preflightResponse } from "../_shared/cors.ts";
import {
  plusRowFromDb,
  startVanderyPlusCheckout,
  VANDERY_PLUS_PRODUCT,
} from "../_shared/vandery_plus.ts";

/**
 * Authenticated start of a FAPI sales-form checkout.
 *
 * Upserts `purchases` as pending with the chosen reward_variant, then returns
 * the challenge's FAPI form URL with prefilled metadata so `fapi-webhook`
 * can match the paid invoice back to this user + challenge.
 *
 * `Idempotency-Key` (or body `idempotency_key` / `order_id`, uuid v4) is
 * stored on the pending row. A retry of the same variant and amount returns
 * the same URL and does not write the row again. 0 Kč enroll uses this path.
 *
 * Required form custom fields (create in FAPI → Prodej → Vlastní pole):
 *   user_id, challenge_id, reward_variant
 * Optional secrets for URL prefill: FAPI_CUSTOM_FIELD_ID_USER / _CHALLENGE / _REWARD
 * Notes fallback (always set): fapi-form-notes=viateria:<user_id>:<challenge_id>:<reward_variant>
 */
Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return preflightResponse(req);
  }

  const authHeader = req.headers.get("Authorization");
  if (!authHeader) {
    return json(req, { error: "missing authorization" }, 401);
  }

  const supabase = createClient(
    Deno.env.get("SUPABASE_URL") ?? "",
    Deno.env.get("SUPABASE_ANON_KEY") ?? "",
    { global: { headers: { Authorization: authHeader } } },
  );

  const {
    data: { user },
    error: userError,
  } = await supabase.auth.getUser();
  if (userError || !user) {
    return json(req, { error: "unauthorized" }, 401);
  }

  let parsed: unknown;
  try {
    parsed = await req.json();
  } catch {
    return json(req, { error: "invalid json" }, 400);
  }
  const body = parsed && typeof parsed === "object" && !Array.isArray(parsed)
    ? parsed as Record<string, unknown>
    : null;

  // Membership is not a challenge purchase. JWT user only — ignore body.user_id.
  if (body && body.product === VANDERY_PLUS_PRODUCT) {
    const admin = serviceClient();
    try {
      const result = await startVanderyPlusCheckout({
        formUrl: Deno.env.get("FAPI_FORM_URL_VANDERY_PLUS") ?? null,
        userId: user.id,
        email: user.email ?? null,
        now: new Date().toISOString(),
        loadByUser: (userId) => loadMembership(admin, userId),
        insertPending: (userId, expiresAt) =>
          writePending(admin, { userId, expiresAt, existingId: null }),
        markPending: (current, expiresAt) =>
          writePending(admin, {
            userId: current.userId,
            expiresAt,
            existingId: current.id,
          }),
      });
      return json(req, result.body, result.status);
    } catch (checkoutError) {
      console.error("vandery plus checkout failed", checkoutError);
      return json(req, { error: "membership checkout failed" }, 500);
    }
  }

  const idempotencyKey = readIdempotencyKey(
    req.headers.get("Idempotency-Key"),
    body,
  );
  const challengeId = typeof body?.challenge_id === "string"
    ? body.challenge_id
    : undefined;
  if (!challengeId) {
    return json(req, { error: "challenge_id required" }, 400);
  }
  const rewardVariant = parseRewardVariant(body?.reward_variant);

  // Same gate as catalog RLS (`private.challenge_readable` via the public
  // wrapper). service_role below bypasses RLS, so this check has to happen
  // on the user JWT first. A missing migration or any error fails closed.
  const { data: readable, error: readableError } = await supabase.rpc(
    "challenge_readable",
    { p_challenge_id: challengeId },
  );
  if (!callerCanReadChallenge(readable, readableError)) {
    return json(req, { error: "challenge not available" }, 404);
  }

  const admin = createClient(
    Deno.env.get("SUPABASE_URL") ?? "",
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
  );

  const { data: challenge, error } = await admin
    .from("challenges")
    .select(
      "id, pricing_type, price_cents, diploma_price_cents, medal_price_cents, currency, status, fapi_form_url_diploma, fapi_form_url_medal",
    )
    .eq("id", challengeId)
    .eq("status", "published")
    .single();

  if (error || !challenge) {
    return json(req, { error: "challenge not available" }, 404);
  }

  const isMedal = rewardVariant === "medal_and_diploma";
  const locale = await profileLocale(admin, user.id);
  const formUrl = await activeSaleFormUrl(
    admin,
    challengeId,
    rewardVariant,
    locale,
  ) ?? httpUrlOrNull(
    isMedal ? challenge.fapi_form_url_medal : challenge.fapi_form_url_diploma,
  );
  if (!formUrl) {
    return json(req, { error: "fapi form url missing" }, 400);
  }

  const existing = await loadExistingPurchase(admin, user.id, challengeId);
  if (existing?.status === "paid") {
    // One purchase per challenge. medal_and_diploma already includes the
    // diploma, so a second buy is rejected rather than upgraded.
    return json(req, { error: "already_purchased" }, 409);
  }

  const prices = await activeChallengePrice(admin, challengeId);
  const promoPrices = await activeDiscountPrices(
    admin,
    user.id,
    challengeId,
  );
  const listedCents = checkoutAmountCents({
    isMedal,
    diplomaPriceCents: prices?.diploma_price_cents ??
      challenge.diploma_price_cents ?? challenge.price_cents,
    medalPriceCents: prices?.medal_price_cents ??
      challenge.medal_price_cents ?? challenge.price_cents,
    promoDiplomaPriceCents: promoPrices?.diploma ?? null,
    promoMedalPriceCents: promoPrices?.medal ?? null,
  });
  // The form is what the customer pays. Use its price when the public
  // form resource can be read, including 0. The CMS cache is only a
  // placeholder for the pending row if that read fails; fapi-webhook
  // replaces amount_cents from the paid invoice.
  let amountCents = listedCents;
  let currency = prices?.currency ?? challenge.currency ?? "eur";
  try {
    const offer = await fetchOfferForFormUrl(formUrl);
    if (offer?.price_cents != null) {
      amountCents = offer.price_cents;
      if (offer.currency) currency = offer.currency;
    }
  } catch (offerError) {
    console.error("fapi offer price lookup failed", offerError);
  }

  const url = appendFapiPrefill(
    formUrl,
    fapiPrefillParams({
      userId: user.id,
      challengeId,
      rewardVariant,
      email: user.email,
      customFieldIdUser: Deno.env.get("FAPI_CUSTOM_FIELD_ID_USER"),
      customFieldIdChallenge: Deno.env.get("FAPI_CUSTOM_FIELD_ID_CHALLENGE"),
      customFieldIdReward: Deno.env.get("FAPI_CUSTOM_FIELD_ID_REWARD"),
    }),
  );

  const plan = checkoutDedupePlan(existing, {
    idempotencyKey,
    rewardVariant,
    amountCents,
  });
  if (plan === "replay") {
    return json(req, { url, order_id: idempotencyKey, deduped: true });
  }

  const row: Record<string, unknown> = {
    user_id: user.id,
    challenge_id: challengeId,
    status: "pending",
    amount_cents: amountCents,
    currency,
    reward_variant: rewardVariant,
  };
  if (idempotencyKey) row.idempotency_key = idempotencyKey;

  let purchaseError = (await admin.from("purchases").upsert(
    row,
    { onConflict: "user_id,challenge_id" },
  )).error;
  if (
    purchaseError && idempotencyKey && isMissingSchemaObject(purchaseError)
  ) {
    delete row.idempotency_key;
    purchaseError = (await admin.from("purchases").upsert(
      row,
      { onConflict: "user_id,challenge_id" },
    )).error;
  }
  if (purchaseError) {
    console.error(
      "start-fapi-checkout purchase upsert failed",
      purchaseError.message,
    );
    return json(req, { error: "purchase upsert failed" }, 500);
  }

  return json(req, { url, order_id: idempotencyKey });
});

type ExistingPurchase = {
  status?: string | null;
  idempotency_key?: string | null;
  reward_variant?: string | null;
  amount_cents?: number | null;
};

async function loadExistingPurchase(
  admin: SupabaseClient,
  userId: string,
  challengeId: string,
): Promise<ExistingPurchase | null> {
  const full = await admin
    .from("purchases")
    .select("status, idempotency_key, reward_variant, amount_cents")
    .eq("user_id", userId)
    .eq("challenge_id", challengeId)
    .maybeSingle();
  if (!full.error) return (full.data as ExistingPurchase | null) ?? null;
  if (!isMissingSchemaObject(full.error)) {
    console.error("purchase lookup failed", full.error.message);
  }
  const basic = await admin
    .from("purchases")
    .select("status")
    .eq("user_id", userId)
    .eq("challenge_id", challengeId)
    .maybeSingle();
  if (basic.error) {
    console.error("purchase lookup failed", basic.error.message);
    return null;
  }
  return (basic.data as ExistingPurchase | null) ?? null;
}

async function profileLocale(
  admin: SupabaseClient,
  userId: string,
): Promise<string> {
  const { data, error } = await admin
    .from("profiles")
    .select("locale")
    .eq("id", userId)
    .maybeSingle();
  if (error || !data) return "cs";
  const locale = (data as { locale?: string }).locale;
  if (locale === "cs" || locale === "en" || locale === "de") return locale;
  return "cs";
}

async function activeSaleFormUrl(
  admin: SupabaseClient,
  challengeId: string,
  rewardVariant: string,
  locale: string,
): Promise<string | null> {
  const { data, error } = await admin
    .from("challenge_sale_forms")
    .select(
      "locale, reward_variant, fapi_form_url, status, valid_from, valid_to",
    )
    .eq("challenge_id", challengeId)
    .eq("reward_variant", rewardVariant)
    .eq("status", "published");
  if (error) {
    if (isMissingSchemaObject(error)) return null;
    console.error("sale form lookup failed", error.message);
    return null;
  }
  return selectSaleFormUrl((data ?? []) as SaleFormRow[], rewardVariant, locale);
}

async function activeChallengePrice(
  admin: SupabaseClient,
  challengeId: string,
): Promise<PriceRow | null> {
  const { data, error } = await admin
    .from("challenge_prices")
    .select(
      "diploma_price_cents, medal_price_cents, currency, status, valid_from, valid_to",
    )
    .eq("challenge_id", challengeId)
    .eq("status", "published");
  if (error) {
    if (isMissingSchemaObject(error)) return null;
    console.error("challenge price lookup failed", error.message);
    return null;
  }
  return selectActivePrice((data ?? []) as PriceRow[]);
}

async function activeDiscountPrices(
  admin: SupabaseClient,
  userId: string,
  challengeId: string,
): Promise<{ diploma: number | null; medal: number | null } | null> {
  try {
    const { data: profile, error: profileError } = await admin
      .from("profiles")
      .select("locale, country_code")
      .eq("id", userId)
      .maybeSingle();
    if (profileError) throw profileError;

    const { data: memberships, error: memberError } = await admin
      .from("promo_segment_members")
      .select("segment_id")
      .eq("user_id", userId);
    if (memberError) throw memberError;

    const { data: stripes, error: stripeError } = await admin
      .from("promo_stripes")
      .select(
        "id, sort_order, starts_at, ends_at, promo_diploma_price_cents, promo_medal_price_cents, promo_assignments(target_type, user_id, segment_id, locale, country_code)",
      )
      .eq("challenge_id", challengeId)
      .eq("status", "published")
      .eq("kind", "discount");
    if (stripeError) throw stripeError;

    const segmentIds = new Set<string>();
    for (const row of memberships ?? []) {
      const id = (row as { segment_id?: string }).segment_id;
      if (id) segmentIds.add(id);
    }

    const selected = selectActiveDiscountStripe(
      (stripes ?? []).map((row) =>
        discountStripeFromRow(row as Record<string, unknown>)
      ),
      {
        userId,
        locale: (profile as { locale?: string } | null)?.locale ?? null,
        countryCode:
          (profile as { country_code?: string } | null)?.country_code ?? null,
        segmentIds,
      },
      new Date(),
    );
    if (!selected) return null;
    return {
      diploma: selected.promoDiplomaPriceCents,
      medal: selected.promoMedalPriceCents,
    };
  } catch (error) {
    console.error("promo price lookup failed", error);
    return null;
  }
}

function discountStripeFromRow(row: Record<string, unknown>): DiscountStripe {
  return {
    id: String(row.id),
    sortOrder: typeof row.sort_order === "number" ? row.sort_order : 0,
    startsAt: typeof row.starts_at === "string" ? row.starts_at : null,
    endsAt: typeof row.ends_at === "string" ? row.ends_at : null,
    promoDiplomaPriceCents: centsOrNull(row.promo_diploma_price_cents),
    promoMedalPriceCents: centsOrNull(row.promo_medal_price_cents),
    assignments: assignmentsFromRaw(row.promo_assignments),
  };
}

function centsOrNull(value: unknown): number | null {
  return typeof value === "number" ? value : null;
}

function assignmentsFromRaw(raw: unknown): PromoAssignment[] {
  if (!Array.isArray(raw)) return [];
  const out: PromoAssignment[] = [];
  for (const row of raw) {
    if (!row || typeof row !== "object") continue;
    const record = row as Record<string, unknown>;
    const target = record.target_type;
    if (!isTargetType(target)) continue;
    out.push({
      targetType: target,
      userId: typeof record.user_id === "string" ? record.user_id : null,
      segmentId: typeof record.segment_id === "string"
        ? record.segment_id
        : null,
      locale: typeof record.locale === "string" ? record.locale : null,
      countryCode: typeof record.country_code === "string"
        ? record.country_code
        : null,
    });
  }
  return out;
}

function isTargetType(value: unknown): value is PromoTargetType {
  return value === "all" ||
    value === "user" ||
    value === "segment" ||
    value === "locale" ||
    value === "country";
}

function serviceClient() {
  return createClient(
    Deno.env.get("SUPABASE_URL") ?? "",
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
  );
}

async function loadMembership(
  admin: SupabaseClient,
  userId: string,
) {
  const { data, error } = await admin
    .from("vandery_plus_memberships")
    .select(
      "id, user_id, status, starts_at, expires_at, cancel_at_period_end, fapi_subscription_id, fapi_invoice_id, amount_cents, currency",
    )
    .eq("user_id", userId)
    .maybeSingle();
  if (error || !data) return null;
  return plusRowFromDb(data as Record<string, unknown>);
}

async function writePending(
  admin: SupabaseClient,
  input: { userId: string; expiresAt: string; existingId: string | null },
) {
  const payload = {
    user_id: input.userId,
    status: "pending",
    expires_at: input.expiresAt,
    cancel_at_period_end: false,
  };
  const query = input.existingId
    ? admin
      .from("vandery_plus_memberships")
      .update(payload)
      .eq("id", input.existingId)
      .select(
        "id, user_id, status, starts_at, expires_at, cancel_at_period_end, fapi_subscription_id, fapi_invoice_id, amount_cents, currency",
      )
      .single()
    : admin
      .from("vandery_plus_memberships")
      .insert(payload)
      .select(
        "id, user_id, status, starts_at, expires_at, cancel_at_period_end, fapi_subscription_id, fapi_invoice_id, amount_cents, currency",
      )
      .single();
  const { data, error } = await query;
  if (error || !data) {
    throw new Error(error?.message ?? "membership pending write failed");
  }
  const row = plusRowFromDb(data as Record<string, unknown>);
  if (!row) throw new Error("membership pending row unreadable");
  return row;
}

function json(req: Request, body: unknown, status = 200) {
  const headers = corsHeaders(req);
  headers.set("Content-Type", "application/json");
  return new Response(JSON.stringify(body), { status, headers });
}
