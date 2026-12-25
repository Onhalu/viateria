/**
 * Classify a FAPI invoice for medal-code issuance.
 * Skip reasons are returned as HTTP 200 so FAPI does not retry them.
 */

import {
  parseViateriaNotes,
  purchaseKeysFromInvoice,
  type FapiInvoice,
} from "../_shared/fapi.ts";

export type SkipReason =
  | "unpaid"
  | "cancelled"
  | "unsupported_type"
  | "in_app_purchase"
  | "unmapped_form"
  | "missing_email"
  | "missing_invoice_group"
  | "missing_paid_on";

export type InvoiceCustomer = {
  email: string;
  name: string | null;
  surname: string | null;
};

const PROCESSABLE_TYPES = new Set(["invoice", "simplified_invoice"]);

export function truthyFlag(value: unknown): boolean {
  return value === true || value === 1 || value === "1" || value === "true";
}

export function invoiceType(invoice: FapiInvoice): string {
  return String(invoice.type ?? "")
    .trim()
    .toLowerCase()
    .replaceAll("-", "_");
}

export function fapiFormId(invoice: FapiInvoice): number | null {
  const raw = invoice.form;
  if (typeof raw === "number" && Number.isInteger(raw) && raw > 0) return raw;
  if (typeof raw === "string" && raw.trim()) {
    const parsed = Number(raw.trim());
    if (Number.isInteger(parsed) && parsed > 0) return parsed;
  }
  if (raw && typeof raw === "object" && !Array.isArray(raw)) {
    return fapiFormId({ form: (raw as { id?: unknown }).id });
  }
  return null;
}

export function invoiceGroupId(invoice: FapiInvoice): string | null {
  const raw = invoice.invoice_group_id;
  if (raw == null) return null;
  const text = String(raw).trim();
  return text ? text : null;
}

export function parsePaidOn(value: unknown): Date | null {
  if (value instanceof Date && !Number.isNaN(value.getTime())) return value;
  if (typeof value === "number" && Number.isFinite(value)) {
    const ms = value < 1e12 ? value * 1000 : value;
    const date = new Date(ms);
    return Number.isNaN(date.getTime()) ? null : date;
  }
  if (typeof value !== "string") return null;
  const trimmed = value.trim();
  if (!trimmed) return null;
  // FAPI datetimes are often "YYYY-MM-DD HH:MM:SS" without a zone.
  const normalized = /^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$/.test(trimmed)
    ? `${trimmed.replace(" ", "T")}Z`
    : trimmed;
  const date = new Date(normalized);
  return Number.isNaN(date.getTime()) ? null : date;
}

function asRecord(value: unknown): Record<string, unknown> | null {
  if (value && typeof value === "object" && !Array.isArray(value)) {
    return value as Record<string, unknown>;
  }
  return null;
}

function firstNonEmpty(...values: unknown[]): string | null {
  for (const value of values) {
    if (typeof value !== "string") continue;
    const trimmed = value.trim();
    if (trimmed) return trimmed;
  }
  return null;
}

export function customerFromInvoice(
  invoice: FapiInvoice,
): InvoiceCustomer | null {
  const customer = asRecord(invoice.customer);
  if (!customer) return null;
  const email = firstNonEmpty(customer.email);
  if (!email) return null;
  // FAPI uses first_name / last_name. `name` is company or full name.
  // SmartEmailing wants name / surname.
  const name = firstNonEmpty(customer.first_name, customer.name);
  const surname = firstNonEmpty(customer.last_name, customer.surname);
  return { email, name, surname };
}

function notesContainInAppMarker(invoice: FapiInvoice): boolean {
  for (const value of [invoice.notes, invoice.clients_note, invoice.client_note]) {
    if (typeof value !== "string") continue;
    const text = value.toLowerCase();
    if (text.includes("viateria:") || text.includes("viateria-plus")) {
      return true;
    }
    if (parseViateriaNotes(value)) return true;
  }
  return false;
}

function customFieldsContainInAppKeys(invoice: FapiInvoice): boolean {
  for (const field of invoice.custom_fields ?? []) {
    const name = String(field.name ?? "").trim().toLowerCase();
    if (
      name === "user_id" ||
      name === "userid" ||
      name === "viateria_user_id" ||
      name === "challenge_id" ||
      name === "challengeid" ||
      name === "viateria_challenge_id"
    ) {
      return true;
    }
  }
  const keys = purchaseKeysFromInvoice(invoice);
  return Boolean(keys.userId || keys.challengeId);
}

export function isInAppPurchase(invoice: FapiInvoice): boolean {
  return notesContainInAppMarker(invoice) ||
    customFieldsContainInAppKeys(invoice);
}

export function skipReasonBeforeFormLookup(
  invoice: FapiInvoice,
): SkipReason | null {
  if (truthyFlag(invoice.cancelled)) return "cancelled";
  const type = invoiceType(invoice);
  if (
    type === "proforma" ||
    type === "credit_note" ||
    type === "payment_confirmation" ||
    truthyFlag(invoice.proforma) ||
    truthyFlag(invoice.credit_note)
  ) {
    return "unsupported_type";
  }
  if (type && !PROCESSABLE_TYPES.has(type)) return "unsupported_type";
  if (!type) return "unsupported_type";
  if (!truthyFlag(invoice.paid) || parsePaidOn(invoice.paid_on) == null) {
    return truthyFlag(invoice.paid) ? "missing_paid_on" : "unpaid";
  }
  if (isInAppPurchase(invoice)) return "in_app_purchase";
  if (!invoiceGroupId(invoice)) return "missing_invoice_group";
  return null;
}
