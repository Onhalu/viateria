import { invoiceSecurityHash, type FapiInvoice } from "../_shared/fapi.ts";
import { deriveRedemptionCode } from "./code.ts";
import {
  handleIssueRedemptionCode,
  type FormMapping,
  type HandlerDeps,
  type IssueRow,
} from "./handler.ts";
import { logLineContainsCode } from "./log.ts";
import type { SmartEmailingContact } from "./smartemailing.ts";

function assert(condition: boolean, message: string) {
  if (!condition) throw new Error(message);
}

const TOKEN = "redemption-webhook-token";
const CODE_SECRET = "test-redemption-secret";
const GROUP = "9001";
const FORM_ID = 188757;
const CHALLENGE_ID = "7f5eaf37-9efb-47da-935f-ff9e986cc197";

type StoreRow = {
  id: string;
  code_hash: string;
  se_synced_at: string | null;
  se_sync_claimed_at: number | null;
};

function envMap(overrides: Record<string, string | undefined> = {}) {
  const values: Record<string, string | undefined> = {
    FAPI_REDEMPTION_WEBHOOK_SECURITY: TOKEN,
    FAPI_API_USERNAME: "fapi-user",
    FAPI_API_KEY: "fapi-key",
    REDEMPTION_CODE_SECRET: CODE_SECRET,
    SMARTEMAILING_USERNAME: "se-user",
    SMARTEMAILING_API_KEY: "se-key",
    SE_VANDERY_LIST_ID: "12",
    SE_FIELD_VANDERY_KOD_ID: "34",
    SE_FIELD_VANDERY_VYZVA_ID: "56",
    ...overrides,
  };
  return { get: (name: string) => values[name] };
}

function paidInvoice(overrides: Partial<FapiInvoice> = {}): FapiInvoice {
  return {
    id: 42,
    number: "20260042",
    type: "invoice",
    paid: true,
    paid_on: "2026-06-15T10:00:00Z",
    cancelled: false,
    form: FORM_ID,
    invoice_group_id: GROUP,
    customer: {
      email: "buyer@example.com",
      first_name: "Eva",
      last_name: "Novakova",
    },
    notes: "",
    custom_fields: [],
    items: [{ id: 7, name: "Medaile Pálava" }],
    ...overrides,
  };
}

async function notificationRequest(
  invoice: FapiInvoice,
  options: { token?: string | null; secretSet?: boolean } = {},
): Promise<Request> {
  const time = "1710000000";
  const security = await invoiceSecurityHash(invoice, time) ?? "bad";
  const token = options.token === undefined ? TOKEN : options.token;
  const url = token == null
    ? "https://example.test/fapi-issue-redemption-code"
    : `https://example.test/fapi-issue-redemption-code?token=${
      encodeURIComponent(token)
    }`;
  const body = new URLSearchParams({
    id: String(invoice.id),
    time,
    security,
  });
  return new Request(url, {
    method: "POST",
    headers: { "content-type": "application/x-www-form-urlencoded" },
    body,
  });
}

function memoryDeps(options: {
  invoice: FapiInvoice;
  env?: Record<string, string | undefined>;
  mapping?: FormMapping | null;
  collideFirstHash?: string;
  importOk?: boolean;
  store?: Map<string, StoreRow>;
  imports?: SmartEmailingContact[];
  importDelayMs?: number;
}): HandlerDeps {
  const store = options.store ?? new Map<string, StoreRow>();
  const imports = options.imports ?? [];
  let collided = false;
  return {
    env: envMap(options.env),
    fetchInvoice: async () => options.invoice,
    lookupForm: async (formId) => {
      if (options.mapping === null) return null;
      if (options.mapping) return options.mapping;
      if (formId !== FORM_ID) return null;
      return { challengeId: CHALLENGE_ID, title: "Toulky Pálavou" };
    },
    issueCode: async (input) => {
      const existing = store.get(input.invoiceGroupId);
      if (existing) {
        return {
          created: false,
          id: existing.id,
          code_hash: existing.code_hash,
          se_synced_at: existing.se_synced_at,
        } satisfies IssueRow;
      }
      if (
        options.collideFirstHash &&
        !collided &&
        input.codeHash === options.collideFirstHash
      ) {
        collided = true;
        return { created: false, error: "hash_collision" };
      }
      const row: StoreRow = {
        id: "code-1",
        code_hash: input.codeHash,
        se_synced_at: null,
        se_sync_claimed_at: null,
      };
      store.set(input.invoiceGroupId, row);
      return {
        created: true,
        id: row.id,
        code_hash: row.code_hash,
        se_synced_at: null,
      };
    },
    claimSync: async (id) => {
      for (const row of store.values()) {
        if (row.id !== id) continue;
        if (row.se_synced_at) {
          return { claimed: false, seSyncedAt: row.se_synced_at };
        }
        const now = Date.now();
        if (
          row.se_sync_claimed_at != null &&
          now - row.se_sync_claimed_at < 120_000
        ) {
          return { claimed: false, seSyncedAt: null };
        }
        row.se_sync_claimed_at = now;
        return { claimed: true, seSyncedAt: null };
      }
      throw new Error("missing row");
    },
    releaseClaim: async (id) => {
      for (const row of store.values()) {
        if (row.id === id && row.se_synced_at == null) {
          row.se_sync_claimed_at = null;
        }
      }
    },
    markSynced: async (id) => {
      for (const row of store.values()) {
        if (row.id === id) {
          row.se_synced_at = "2026-06-15T10:01:00Z";
          row.se_sync_claimed_at = null;
        }
      }
    },
    importContact: async (_config, contact) => {
      imports.push(contact);
      if (options.importDelayMs) {
        await new Promise((resolve) => setTimeout(resolve, options.importDelayMs));
      }
      if (options.importOk === false) return { ok: false, status: 503 };
      return { ok: true };
    },
  };
}

async function readJson(response: Response): Promise<Record<string, unknown>> {
  return await response.json() as Record<string, unknown>;
}

Deno.test("webhook auth fails closed when the secret is unset or the token is wrong", async () => {
  const invoice = paidInvoice();
  const unset = await handleIssueRedemptionCode(
    await notificationRequest(invoice),
    memoryDeps({
      invoice,
      env: { FAPI_REDEMPTION_WEBHOOK_SECURITY: "" },
    }),
  );
  assert(unset.status === 401, `unset secret ${unset.status}`);

  const missing = await handleIssueRedemptionCode(
    await notificationRequest(invoice, { token: null }),
    memoryDeps({ invoice }),
  );
  assert(missing.status === 401, `missing token ${missing.status}`);

  const wrong = await handleIssueRedemptionCode(
    await notificationRequest(invoice, { token: "nope" }),
    memoryDeps({ invoice }),
  );
  assert(wrong.status === 401, `wrong token ${wrong.status}`);
});

Deno.test("proforma, unpaid, in-app, and unmapped forms skip with 200", async () => {
  const cases: Array<{ invoice: FapiInvoice; reason: string; mapping?: null }> =
    [
      { invoice: paidInvoice({ type: "proforma" }), reason: "unsupported_type" },
      {
        invoice: paidInvoice({ paid: false, paid_on: null }),
        reason: "unpaid",
      },
      {
        invoice: paidInvoice({ notes: "viateria:u:c:medal_and_diploma" }),
        reason: "in_app_purchase",
      },
      {
        invoice: paidInvoice({ form: 1 }),
        reason: "unmapped_form",
        mapping: null,
      },
    ];
  for (const entry of cases) {
    const response = await handleIssueRedemptionCode(
      await notificationRequest(entry.invoice),
      memoryDeps({ invoice: entry.invoice, mapping: entry.mapping }),
    );
    const body = await readJson(response);
    assert(response.status === 200, `${entry.reason} status ${response.status}`);
    assert(body.status === "skipped", `${entry.reason} body`);
    assert(body.reason === entry.reason, `${body.reason} != ${entry.reason}`);
  }
});

Deno.test("missing customer email skips with 200", async () => {
  const invoice = paidInvoice({ customer: { first_name: "Eva" } });
  const response = await handleIssueRedemptionCode(
    await notificationRequest(invoice),
    memoryDeps({ invoice }),
  );
  const body = await readJson(response);
  assert(response.status === 200, "status");
  assert(body.reason === "missing_email", String(body.reason));
});

Deno.test("paid mapped invoice issues once and imports SmartEmailing", async () => {
  const invoice = paidInvoice();
  const imports: SmartEmailingContact[] = [];
  const store = new Map<string, StoreRow>();
  const response = await handleIssueRedemptionCode(
    await notificationRequest(invoice),
    memoryDeps({ invoice, store, imports }),
  );
  const body = await readJson(response);
  assert(response.status === 200, `status ${response.status}`);
  assert(body.status === "issued", String(body.status));
  assert(imports.length === 1, "one import");
  assert(imports[0].email === "buyer@example.com", "email");
  assert(imports[0].challengeTitle === "Toulky Pálavou", "title");
  assert(/^VYS-2026-[A-Z2-9]{6}$/.test(imports[0].formattedCode), "code");
  assert(store.get(GROUP)?.se_synced_at != null, "synced");
});

Deno.test("proforma then tax invoice share invoice_group_id and issue once", async () => {
  const store = new Map<string, StoreRow>();
  const imports: SmartEmailingContact[] = [];
  const proforma = paidInvoice({
    id: 41,
    type: "proforma",
    paid: true,
  });
  const skipped = await handleIssueRedemptionCode(
    await notificationRequest(proforma),
    memoryDeps({ invoice: proforma, store, imports }),
  );
  assert((await readJson(skipped)).reason === "unsupported_type", "proforma");

  const invoice = paidInvoice({ id: 42, type: "invoice" });
  const first = await handleIssueRedemptionCode(
    await notificationRequest(invoice),
    memoryDeps({ invoice, store, imports }),
  );
  assert((await readJson(first)).status === "issued", "issued");

  const replay = await handleIssueRedemptionCode(
    await notificationRequest(invoice),
    memoryDeps({ invoice, store, imports }),
  );
  const replayBody = await readJson(replay);
  assert(replay.status === 200, "replay status");
  assert(replayBody.status === "already_issued", String(replayBody.status));
  assert(imports.length === 1, "SmartEmailing not called again");
});

Deno.test("retry after SmartEmailing 500 re-sends the identical code", async () => {
  const invoice = paidInvoice();
  const store = new Map<string, StoreRow>();
  const imports: SmartEmailingContact[] = [];
  const failed = await handleIssueRedemptionCode(
    await notificationRequest(invoice),
    memoryDeps({ invoice, store, imports, importOk: false }),
  );
  assert(failed.status === 500, `se fail ${failed.status}`);
  assert(store.get(GROUP)?.se_synced_at == null, "not stamped");
  const firstCode = imports[0]?.formattedCode;
  assert(!!firstCode, "first code captured");

  const retryImports: SmartEmailingContact[] = [];
  const retry = await handleIssueRedemptionCode(
    await notificationRequest(invoice),
    memoryDeps({ invoice, store, imports: retryImports }),
  );
  assert(retry.status === 200, `retry ${retry.status}`);
  assert((await readJson(retry)).status === "issued", "issued on retry");
  assert(retryImports[0]?.formattedCode === firstCode, "same code");
});

Deno.test("already se_synced_at skips SmartEmailing", async () => {
  const invoice = paidInvoice();
  const derived = await deriveRedemptionCode({
    secret: CODE_SECRET,
    invoiceGroupId: GROUP,
    attempt: 0,
    paidOn: new Date("2026-06-15T10:00:00Z"),
  });
  const store = new Map<string, StoreRow>([
    [GROUP, {
      id: "code-1",
      code_hash: derived.codeHash,
      se_synced_at: "2026-06-15T10:01:00Z",
      se_sync_claimed_at: null,
    }],
  ]);
  const imports: SmartEmailingContact[] = [];
  const response = await handleIssueRedemptionCode(
    await notificationRequest(invoice),
    memoryDeps({ invoice, store, imports }),
  );
  assert((await readJson(response)).status === "already_issued", "already");
  assert(imports.length === 0, "no import");
});

Deno.test("hash collision bumps the HMAC attempt", async () => {
  const invoice = paidInvoice();
  const first = await deriveRedemptionCode({
    secret: CODE_SECRET,
    invoiceGroupId: GROUP,
    attempt: 0,
    paidOn: new Date("2026-06-15T10:00:00Z"),
  });
  const second = await deriveRedemptionCode({
    secret: CODE_SECRET,
    invoiceGroupId: GROUP,
    attempt: 1,
    paidOn: new Date("2026-06-15T10:00:00Z"),
  });
  const imports: SmartEmailingContact[] = [];
  const response = await handleIssueRedemptionCode(
    await notificationRequest(invoice),
    memoryDeps({
      invoice,
      imports,
      collideFirstHash: first.codeHash,
    }),
  );
  assert((await readJson(response)).status === "issued", "issued");
  assert(imports[0]?.formattedCode === second.formatted, "attempt 1 code");
});

Deno.test("logs never contain the plaintext code", async () => {
  const invoice = paidInvoice();
  const imports: SmartEmailingContact[] = [];
  const lines: string[] = [];
  const original = {
    log: console.log,
    warn: console.warn,
    error: console.error,
  };
  const capture = (...args: unknown[]) => {
    lines.push(args.map(String).join(" "));
  };
  console.log = capture;
  console.warn = capture;
  console.error = capture;
  try {
    await handleIssueRedemptionCode(
      await notificationRequest(invoice),
      memoryDeps({ invoice, imports }),
    );
    await handleIssueRedemptionCode(
      await notificationRequest(invoice, { token: "wrong" }),
      memoryDeps({ invoice }),
    );
  } finally {
    console.log = original.log;
    console.warn = original.warn;
    console.error = original.error;
  }
  const code = imports[0]?.formattedCode ?? "";
  assert(code.length > 0, "code issued");
  for (const line of lines) {
    assert(!logLineContainsCode(line, code), `leaked in ${line}`);
    assert(!line.includes(CODE_SECRET), "secret leaked");
    assert(!line.includes(TOKEN), "token leaked");
  }
});

Deno.test("concurrent deliveries import SmartEmailing only once", async () => {
  const invoice = paidInvoice();
  const store = new Map<string, StoreRow>();
  const imports: SmartEmailingContact[] = [];
  const deps = memoryDeps({
    invoice,
    store,
    imports,
    importDelayMs: 40,
  });
  const [first, second] = await Promise.all([
    handleIssueRedemptionCode(await notificationRequest(invoice), deps),
    handleIssueRedemptionCode(await notificationRequest(invoice), deps),
  ]);
  const statuses = [first.status, second.status].sort();
  assert(statuses[0] === 200 && statuses[1] === 500, `statuses ${statuses}`);
  assert(imports.length === 1, `imports ${imports.length}`);
  assert(store.get(GROUP)?.se_synced_at != null, "synced after the winner");
});
