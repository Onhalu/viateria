import {
  customerFromInvoice,
  fapiFormId,
  isInAppPurchase,
  skipReasonBeforeFormLookup,
} from "./invoice.ts";
import type { FapiInvoice } from "../_shared/fapi.ts";

function assert(condition: boolean, message: string) {
  if (!condition) throw new Error(message);
}

function paidMedal(overrides: Partial<FapiInvoice> = {}): FapiInvoice {
  return {
    id: 42,
    number: "20260042",
    type: "invoice",
    paid: true,
    paid_on: "2026-06-15 10:00:00",
    cancelled: false,
    form: 188757,
    invoice_group_id: 9001,
    customer: {
      email: "Buyer@Example.COM",
      first_name: "Eva",
      last_name: "Nováková",
    },
    notes: "",
    custom_fields: [],
    items: [{ id: 1, name: "Medaile" }],
    ...overrides,
  };
}

Deno.test("paid tax invoice is eligible before form lookup", () => {
  assert(skipReasonBeforeFormLookup(paidMedal()) === null, "eligible");
  assert(
    skipReasonBeforeFormLookup(paidMedal({ type: "simplified_invoice" })) ===
      null,
    "simplified",
  );
});

Deno.test("proforma, credit note, unpaid, and cancelled invoices skip", () => {
  assert(
    skipReasonBeforeFormLookup(paidMedal({ type: "proforma" })) ===
      "unsupported_type",
    "proforma",
  );
  assert(
    skipReasonBeforeFormLookup(paidMedal({ type: "credit_note" })) ===
      "unsupported_type",
    "credit_note",
  );
  assert(
    skipReasonBeforeFormLookup(paidMedal({ paid: false, paid_on: null })) ===
      "unpaid",
    "unpaid",
  );
  assert(
    skipReasonBeforeFormLookup(paidMedal({ cancelled: true })) === "cancelled",
    "cancelled",
  );
  assert(
    skipReasonBeforeFormLookup(paidMedal({ paid: true, paid_on: null })) ===
      "missing_paid_on",
    "paid without paid_on",
  );
});

Deno.test("in-app viateria notes and custom fields skip", () => {
  assert(
    isInAppPurchase(paidMedal({ notes: "viateria:user:challenge:diploma" })),
    "notes",
  );
  assert(
    skipReasonBeforeFormLookup(
      paidMedal({ notes: "viateria-plus:user:membership" }),
    ) === "in_app_purchase",
    "plus notes",
  );
  assert(
    skipReasonBeforeFormLookup(
      paidMedal({
        custom_fields: [{ name: "user_id", value: "abc" }],
      }),
    ) === "in_app_purchase",
    "user_id field",
  );
  assert(
    skipReasonBeforeFormLookup(
      paidMedal({
        custom_fields: [{ name: "challenge_id", value: "" }],
      }),
    ) === "in_app_purchase",
    "challenge_id field present",
  );
});

Deno.test("form id accepts a number or { id }", () => {
  assert(fapiFormId(paidMedal({ form: 188757 })) === 188757, "number");
  assert(fapiFormId(paidMedal({ form: "188757" })) === 188757, "string");
  assert(fapiFormId(paidMedal({ form: { id: 188757 } })) === 188757, "object");
  assert(fapiFormId(paidMedal({ form: null })) === null, "missing");
});

Deno.test("customer email is required and names map to SmartEmailing", () => {
  const customer = customerFromInvoice(paidMedal());
  assert(customer?.email === "Buyer@Example.COM", "email kept until fold");
  assert(customer?.name === "Eva", "first name");
  assert(customer?.surname === "Nováková", "surname");
  assert(
    customerFromInvoice(paidMedal({ customer: { email: "  " } })) === null,
    "blank email",
  );
  assert(customerFromInvoice(paidMedal({ customer: null })) === null, "missing");
});
