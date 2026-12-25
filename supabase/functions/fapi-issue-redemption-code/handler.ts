/**
 * FAPI paid medal invoice → one hashed redemption code + SmartEmailing import.
 *
 * Separate from fapi-webhook. In-app Viateria / VANDERY+ invoices are skipped.
 * Skip outcomes are HTTP 200. SmartEmailing failures are HTTP 500 so FAPI
 * retries; the next delivery derives the same code.
 */

import {
  FAPI_API_BASE,
  fetchFapiInvoice,
  isInvoiceSecurityValid,
  isWebhookTokenValid,
  parseNotification,
  webhookTokenFromRequest,
  type FapiInvoice,
} from "../_shared/fapi.ts";
import {
  deriveMatchingCode,
  deriveRedemptionCode,
  expiresAtFromPaidOn,
  MAX_CODE_ATTEMPTS,
} from "./code.ts";
import {
  customerFromInvoice,
  fapiFormId,
  invoiceGroupId,
  parsePaidOn,
  skipReasonBeforeFormLookup,
  type SkipReason,
} from "./invoice.ts";
import { safeLog } from "./log.ts";
import {
  importSmartEmailingContact,
  smartEmailingConfigFromEnv,
  type SmartEmailingConfig,
  type SmartEmailingContact,
} from "./smartemailing.ts";

export type IssueRow = {
  created: boolean;
  id?: string;
  code_hash?: string;
  se_synced_at?: string | null;
  error?: string;
};

export type FormMapping = {
  challengeId: string;
  title: string | null;
};

export type HandlerDeps = {
  env: { get(name: string): string | undefined };
  fetchInvoice: (
    invoiceId: string,
    username: string,
    apiKey: string,
    apiBase: string,
  ) => Promise<FapiInvoice>;
  lookupForm: (formId: number) => Promise<FormMapping | null>;
  issueCode: (input: {
    invoiceGroupId: string;
    invoiceId: string;
    formId: number;
    challengeId: string;
    buyerEmail: string;
    codeHash: string;
    codeHint: string;
    expiresAt: string;
  }) => Promise<IssueRow>;
  claimSync: (id: string) => Promise<{
    claimed: boolean;
    seSyncedAt: string | null;
  }>;
  releaseClaim: (id: string) => Promise<void>;
  markSynced: (id: string) => Promise<void>;
  importContact: (
    config: SmartEmailingConfig,
    contact: SmartEmailingContact,
  ) => Promise<{ ok: true } | { ok: false; status: number | null }>;
};

export function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

function skipped(reason: SkipReason | string): Response {
  return json({ status: "skipped", reason });
}

export async function handleIssueRedemptionCode(
  req: Request,
  deps: HandlerDeps,
): Promise<Response> {
  if (req.method === "OPTIONS") {
    return json({ status: "OK" });
  }
  if (req.method !== "POST") {
    return json({ status: "FAILED", message: "POST required" }, 405);
  }

  const webhookSecret = deps.env.get("FAPI_REDEMPTION_WEBHOOK_SECURITY") ?? "";
  const token = webhookTokenFromRequest(req);
  if (!isWebhookTokenValid(webhookSecret, token)) {
    if (webhookSecret.length === 0) {
      safeLog("error", "webhook_secret_unset");
    }
    return json({ status: "FAILED", message: "invalid webhook token" }, 401);
  }

  const payload = await req.text();
  const notice = parseNotification(payload, req.headers.get("content-type"));
  if (!notice.invoiceId || !notice.time || !notice.security) {
    return json(
      { status: "FAILED", message: "id, time, security required" },
      400,
    );
  }

  const username = deps.env.get("FAPI_API_USERNAME") ?? "";
  const apiKey = deps.env.get("FAPI_API_KEY") ??
    deps.env.get("FAPI_API_TOKEN") ??
    "";
  if (!username || !apiKey) {
    safeLog("error", "fapi_credentials_missing");
    return json({ status: "FAILED", message: "fapi credentials missing" }, 500);
  }

  let invoice: FapiInvoice;
  try {
    invoice = await deps.fetchInvoice(
      notice.invoiceId,
      username,
      apiKey,
      deps.env.get("FAPI_API_BASE") ?? FAPI_API_BASE,
    );
  } catch {
    safeLog("error", "invoice_lookup_failed", { invoiceId: notice.invoiceId });
    return json({ status: "FAILED", message: "invoice lookup failed" }, 500);
  }

  if (!await isInvoiceSecurityValid(invoice, notice.time, notice.security)) {
    return json({ status: "FAILED", message: "Invalid security" }, 400);
  }

  const earlySkip = skipReasonBeforeFormLookup(invoice);
  if (earlySkip) {
    if (earlySkip === "missing_email") {
      safeLog("warn", "missing_email", { invoiceId: notice.invoiceId });
    }
    return skipped(earlySkip);
  }

  const formId = fapiFormId(invoice);
  if (formId == null) {
    return skipped("unmapped_form");
  }

  let mapping: FormMapping | null;
  try {
    mapping = await deps.lookupForm(formId);
  } catch {
    safeLog("error", "form_lookup_failed", { formId });
    return json({ status: "FAILED", message: "form lookup failed" }, 500);
  }
  if (!mapping) {
    return skipped("unmapped_form");
  }

  const customer = customerFromInvoice(invoice);
  if (!customer) {
    safeLog("warn", "missing_email", {
      invoiceId: notice.invoiceId,
      formId,
    });
    return skipped("missing_email");
  }

  const groupId = invoiceGroupId(invoice);
  const paidOn = parsePaidOn(invoice.paid_on);
  if (!groupId) return skipped("missing_invoice_group");
  if (!paidOn) return skipped("missing_paid_on");

  const codeSecret = deps.env.get("REDEMPTION_CODE_SECRET") ?? "";
  if (!codeSecret) {
    safeLog("error", "code_secret_unset");
    return json({ status: "FAILED", message: "code secret missing" }, 500);
  }

  const invoiceId = String(invoice.id ?? notice.invoiceId);
  const expiresAt = expiresAtFromPaidOn(paidOn).toISOString();
  const buyerEmail = customer.email.trim().toLowerCase();

  let issued: IssueRow | null = null;
  let formattedCode: string | null = null;

  for (let attempt = 0; attempt < MAX_CODE_ATTEMPTS; attempt++) {
    const derived = await deriveRedemptionCode({
      secret: codeSecret,
      invoiceGroupId: groupId,
      attempt,
      paidOn,
    });
    let row: IssueRow;
    try {
      row = await deps.issueCode({
        invoiceGroupId: groupId,
        invoiceId,
        formId,
        challengeId: mapping.challengeId,
        buyerEmail,
        codeHash: derived.codeHash,
        codeHint: derived.codeHint,
        expiresAt,
      });
    } catch {
      safeLog("error", "issue_rpc_failed", {
        invoiceId,
        invoiceGroupId: groupId,
      });
      return json({ status: "FAILED", message: "issue failed" }, 500);
    }

    if (row.error === "hash_collision") {
      continue;
    }
    if (!row.id || !row.code_hash) {
      safeLog("error", "issue_rpc_incomplete", { invoiceId });
      return json({ status: "FAILED", message: "issue failed" }, 500);
    }

    if (row.code_hash === derived.codeHash) {
      issued = row;
      formattedCode = derived.formatted;
      break;
    }

    // Existing row from an earlier attempt (collision bump or retry).
    const matched = await deriveMatchingCode({
      secret: codeSecret,
      invoiceGroupId: groupId,
      paidOn,
      expectedHash: row.code_hash,
    });
    if (!matched) {
      safeLog("error", "stored_hash_unmatched", {
        invoiceId,
        invoiceGroupId: groupId,
        codeId: row.id,
      });
      return json({ status: "FAILED", message: "code mismatch" }, 500);
    }
    issued = row;
    formattedCode = matched.formatted;
    break;
  }

  if (!issued || !formattedCode || !issued.id) {
    safeLog("error", "code_attempts_exhausted", {
      invoiceId,
      invoiceGroupId: groupId,
    });
    return json({ status: "FAILED", message: "code collision" }, 500);
  }

  if (issued.se_synced_at) {
    safeLog("info", "already_issued", {
      invoiceId,
      invoiceGroupId: groupId,
      codeId: issued.id,
    });
    return json({ status: "already_issued" });
  }

  let claim: { claimed: boolean; seSyncedAt: string | null };
  try {
    claim = await deps.claimSync(issued.id);
  } catch {
    safeLog("error", "se_sync_claim_failed", {
      invoiceId,
      codeId: issued.id,
    });
    return json({ status: "FAILED", message: "sync claim failed" }, 500);
  }
  if (claim.seSyncedAt) {
    safeLog("info", "already_issued", {
      invoiceId,
      invoiceGroupId: groupId,
      codeId: issued.id,
    });
    return json({ status: "already_issued" });
  }
  if (!claim.claimed) {
    safeLog("info", "se_sync_in_flight", {
      invoiceId,
      codeId: issued.id,
    });
    return json({ status: "FAILED", message: "sync in flight" }, 500);
  }

  const seConfig = smartEmailingConfigFromEnv((name) => deps.env.get(name));
  if (!seConfig) {
    await releaseQuietly(deps, issued.id);
    safeLog("error", "smartemailing_config_missing", {
      invoiceId,
      codeId: issued.id,
    });
    return json(
      { status: "FAILED", message: "smartemailing config missing" },
      500,
    );
  }

  const imported = await deps.importContact(seConfig, {
    email: buyerEmail,
    name: customer.name,
    surname: customer.surname,
    formattedCode,
    challengeTitle: mapping.title,
  });
  if (!imported.ok) {
    await releaseQuietly(deps, issued.id);
    safeLog("error", "smartemailing_import_failed", {
      invoiceId,
      codeId: issued.id,
      status: imported.status,
    });
    return json(
      { status: "FAILED", message: "smartemailing import failed" },
      500,
    );
  }

  try {
    await deps.markSynced(issued.id);
  } catch {
    safeLog("error", "se_synced_stamp_failed", {
      invoiceId,
      codeId: issued.id,
    });
    return json({ status: "FAILED", message: "sync stamp failed" }, 500);
  }

  safeLog("info", "issued", {
    invoiceId,
    invoiceGroupId: groupId,
    formId,
    codeId: issued.id,
    created: issued.created,
  });
  return json({ status: "issued" });
}

async function releaseQuietly(deps: HandlerDeps, id: string): Promise<void> {
  try {
    await deps.releaseClaim(id);
  } catch {
    safeLog("error", "se_sync_claim_release_failed", { codeId: id });
  }
}

export function defaultFetchInvoice(
  invoiceId: string,
  username: string,
  apiKey: string,
  apiBase: string,
): Promise<FapiInvoice> {
  return fetchFapiInvoice(invoiceId, username, apiKey, apiBase);
}

export { importSmartEmailingContact };
