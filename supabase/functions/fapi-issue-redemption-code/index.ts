import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.47.10";
import {
  defaultFetchInvoice,
  handleIssueRedemptionCode,
  importSmartEmailingContact,
  type FormMapping,
  type IssueRow,
} from "./handler.ts";

/**
 * FAPI paid-invoice notification for vyšlápni.cz medal forms.
 *
 * Point the medal-form webhook at this function, not at fapi-webhook:
 *   https://<project>.supabase.co/functions/v1/fapi-issue-redemption-code?token=<FAPI_REDEMPTION_WEBHOOK_SECURITY>
 *
 * fapi-webhook stays responsible for in-app challenge checkout and VANDERY+.
 */
Deno.serve(async (req) => {
  const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

  return await handleIssueRedemptionCode(req, {
    env: Deno.env,
    fetchInvoice: defaultFetchInvoice,
    lookupForm: async (formId) => {
      if (!supabaseUrl || !serviceKey) {
        throw new Error("supabase service role missing");
      }
      const admin = createClient(supabaseUrl, serviceKey);
      const { data, error } = await admin
        .from("challenge_redemption_forms")
        .select("challenge_id, active")
        .eq("fapi_form_id", formId)
        .eq("active", true)
        .maybeSingle();
      if (error) throw new Error(error.message);
      if (!data?.challenge_id) return null;
      const title = await challengeTitle(admin, data.challenge_id as string);
      return {
        challengeId: data.challenge_id as string,
        title,
      } satisfies FormMapping;
    },
    issueCode: async (input) => {
      if (!supabaseUrl || !serviceKey) {
        throw new Error("supabase service role missing");
      }
      const admin = createClient(supabaseUrl, serviceKey);
      const { data, error } = await admin.rpc(
        "issue_redemption_code_for_invoice",
        {
          p_fapi_invoice_group_id: input.invoiceGroupId,
          p_fapi_invoice_id: input.invoiceId,
          p_fapi_form_id: input.formId,
          p_challenge_id: input.challengeId,
          p_buyer_email: input.buyerEmail,
          p_code_hash: input.codeHash,
          p_code_hint: input.codeHint,
          p_expires_at: input.expiresAt,
        },
      );
      if (error) throw new Error(error.message);
      return asIssueRow(data);
    },
    claimSync: async (id) => {
      if (!supabaseUrl || !serviceKey) {
        throw new Error("supabase service role missing");
      }
      const admin = createClient(supabaseUrl, serviceKey);
      const { data, error } = await admin.rpc("claim_redemption_code_se_sync", {
        p_id: id,
      });
      if (error) throw new Error(error.message);
      const row = data && typeof data === "object" && !Array.isArray(data)
        ? data as Record<string, unknown>
        : {};
      return {
        claimed: row.claimed === true,
        seSyncedAt: typeof row.se_synced_at === "string"
          ? row.se_synced_at
          : null,
      };
    },
    releaseClaim: async (id) => {
      if (!supabaseUrl || !serviceKey) {
        throw new Error("supabase service role missing");
      }
      const admin = createClient(supabaseUrl, serviceKey);
      const { error } = await admin.rpc("release_redemption_code_se_claim", {
        p_id: id,
      });
      if (error) throw new Error(error.message);
    },
    markSynced: async (id) => {
      if (!supabaseUrl || !serviceKey) {
        throw new Error("supabase service role missing");
      }
      const admin = createClient(supabaseUrl, serviceKey);
      const { error } = await admin.rpc("mark_redemption_code_se_synced", {
        p_id: id,
      });
      if (error) throw new Error(error.message);
    },
    importContact: importSmartEmailingContact,
  });
});

async function challengeTitle(
  admin: ReturnType<typeof createClient>,
  challengeId: string,
): Promise<string | null> {
  const published = await admin
    .from("challenge_titles")
    .select("title_cs")
    .eq("challenge_id", challengeId)
    .eq("status", "published")
    .order("valid_from", { ascending: false })
    .limit(1)
    .maybeSingle();
  const fromTitles = published.data?.title_cs;
  if (typeof fromTitles === "string" && fromTitles.trim()) {
    return fromTitles.trim();
  }

  const i18n = await admin
    .from("challenge_i18n")
    .select("title")
    .eq("challenge_id", challengeId)
    .eq("locale", "cs")
    .maybeSingle();
  const fromI18n = i18n.data?.title;
  if (typeof fromI18n === "string" && fromI18n.trim()) return fromI18n.trim();
  return null;
}

function asIssueRow(data: unknown): IssueRow {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    return { created: false };
  }
  const row = data as Record<string, unknown>;
  return {
    created: row.created === true,
    id: typeof row.id === "string" ? row.id : undefined,
    code_hash: typeof row.code_hash === "string" ? row.code_hash : undefined,
    se_synced_at: typeof row.se_synced_at === "string"
      ? row.se_synced_at
      : row.se_synced_at == null
      ? null
      : String(row.se_synced_at),
    error: typeof row.error === "string" ? row.error : undefined,
  };
}
