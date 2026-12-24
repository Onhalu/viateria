/**
 * Deterministic Vandery redemption codes for FAPI medal purchases.
 *
 * Plaintext is derived, hashed, and handed to SmartEmailing. It is never
 * stored and must never be logged.
 *
 * Alphabet is 32 characters (no 0/O/1/I). Each character is 5 bits of
 * HMAC-SHA256, so there is no modulo bias.
 */

import { hashCode, normalizeCode } from "../redeem-challenge-code/code.ts";
import { pragueParts } from "../diploma/prague.ts";

export const CODE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
export const CODE_SUFFIX_LENGTH = 6;
export const MAX_CODE_ATTEMPTS = 16;

const encoder = new TextEncoder();

export type DerivedCode = {
  formatted: string;
  normalized: string;
  suffix: string;
  year: number;
  attempt: number;
  codeHash: string;
  codeHint: string;
};

export async function hmacSha256(
  secret: string,
  message: string,
): Promise<Uint8Array> {
  const key = await crypto.subtle.importKey(
    "raw",
    encoder.encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign(
    "HMAC",
    key,
    encoder.encode(message),
  );
  return new Uint8Array(signature);
}

/** 6 alphabet chars from the first 30 bits of the HMAC. */
export function suffixFromHmac(bytes: Uint8Array): string {
  if (bytes.length < 4) {
    throw new Error("hmac too short");
  }
  let buffer = 0;
  let bits = 0;
  let offset = 0;
  let suffix = "";
  while (suffix.length < CODE_SUFFIX_LENGTH) {
    if (bits < 5) {
      if (offset >= bytes.length) {
        throw new Error("hmac too short");
      }
      buffer = (buffer << 8) | bytes[offset];
      offset += 1;
      bits += 8;
    }
    bits -= 5;
    const index = (buffer >> bits) & 31;
    suffix += CODE_ALPHABET[index];
  }
  return suffix;
}

/**
 * Year printed in `VYS-YYYY-…`.
 * Europe/Prague calendar of `paid_on`. December uses the next year
 * (vyslapni-voucher-api convention).
 */
export function redemptionCodeYear(paidOn: Date): number {
  const parts = pragueParts(paidOn);
  return parts.month === 12 ? parts.year + 1 : parts.year;
}

export function formatRedemptionCode(year: number, suffix: string): string {
  return `VYS-${year}-${suffix}`;
}

export function expiresAtFromPaidOn(paidOn: Date): Date {
  const expires = new Date(paidOn.getTime());
  expires.setUTCFullYear(expires.getUTCFullYear() + 1);
  return expires;
}

export async function deriveRedemptionCode(input: {
  secret: string;
  invoiceGroupId: string;
  attempt: number;
  paidOn: Date;
}): Promise<DerivedCode> {
  const year = redemptionCodeYear(input.paidOn);
  const mac = await hmacSha256(
    input.secret,
    `${input.invoiceGroupId}:${input.attempt}`,
  );
  const suffix = suffixFromHmac(mac);
  const formatted = formatRedemptionCode(year, suffix);
  const normalized = normalizeCode(formatted);
  if (!normalized) {
    throw new Error("derived code failed normalization");
  }
  const codeHash = await hashCode(normalized);
  return {
    formatted,
    normalized,
    suffix,
    year,
    attempt: input.attempt,
    codeHash,
    codeHint: suffix.slice(-4),
  };
}

/**
 * Walk HMAC attempts until the derived hash matches a stored hash, or until
 * `maxAttempts`. Used on webhook retry so SmartEmailing gets the same code
 * that was stored, including after a collision bump.
 */
export async function deriveMatchingCode(input: {
  secret: string;
  invoiceGroupId: string;
  paidOn: Date;
  expectedHash: string;
  maxAttempts?: number;
}): Promise<DerivedCode | null> {
  const max = input.maxAttempts ?? MAX_CODE_ATTEMPTS;
  for (let attempt = 0; attempt < max; attempt++) {
    const derived = await deriveRedemptionCode({
      secret: input.secret,
      invoiceGroupId: input.invoiceGroupId,
      attempt,
      paidOn: input.paidOn,
    });
    if (derived.codeHash === input.expectedHash) return derived;
  }
  return null;
}
