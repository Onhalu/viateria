import { hashCode, normalizeCode } from "../redeem-challenge-code/code.ts";
import {
  CODE_ALPHABET,
  deriveMatchingCode,
  deriveRedemptionCode,
  expiresAtFromPaidOn,
  formatRedemptionCode,
  redemptionCodeYear,
  suffixFromHmac,
} from "./code.ts";

function assert(condition: boolean, message: string) {
  if (!condition) throw new Error(message);
}

const SECRET = "test-redemption-secret";
const GROUP = "9001";

Deno.test("alphabet is 32 chars and excludes 0/O/1/I", () => {
  assert(CODE_ALPHABET.length === 32, "length");
  assert(!/[01OI]/.test(CODE_ALPHABET), CODE_ALPHABET);
  assert(new Set(CODE_ALPHABET).size === 32, "unique");
});

Deno.test("suffix uses 5-bit alphabet indexes with no forbidden glyphs", () => {
  const bytes = new Uint8Array(32);
  for (let i = 0; i < bytes.length; i++) bytes[i] = i * 17;
  const suffix = suffixFromHmac(bytes);
  assert(suffix.length === 6, suffix);
  for (const char of suffix) {
    assert(CODE_ALPHABET.includes(char), char);
    assert(!"01OI".includes(char), char);
  }
});

Deno.test("derived code is VYS-YYYY-XXXXXX and normalizes for redeem", async () => {
  const paidOn = new Date("2026-06-15T10:00:00Z");
  const derived = await deriveRedemptionCode({
    secret: SECRET,
    invoiceGroupId: GROUP,
    attempt: 0,
    paidOn,
  });
  assert(/^VYS-2026-[A-Z2-9]{6}$/.test(derived.formatted), derived.formatted);
  assert(derived.normalized === `VYS2026${derived.suffix}`, derived.normalized);
  assert(derived.normalized.length === 13, "normalized length");
  assert(normalizeCode(derived.formatted) === derived.normalized, "normalize");
  assert(normalizeCode(derived.normalized) === derived.normalized, "already");
  assert(await hashCode(derived.normalized) === derived.codeHash, "hash");
  assert(derived.codeHint === derived.suffix.slice(-4), "hint");
});

Deno.test("same invoice group and attempt always derive the same code", async () => {
  const paidOn = new Date("2026-03-01T12:00:00Z");
  const a = await deriveRedemptionCode({
    secret: SECRET,
    invoiceGroupId: GROUP,
    attempt: 0,
    paidOn,
  });
  const b = await deriveRedemptionCode({
    secret: SECRET,
    invoiceGroupId: GROUP,
    attempt: 0,
    paidOn,
  });
  assert(a.formatted === b.formatted, `${a.formatted} vs ${b.formatted}`);
  const otherAttempt = await deriveRedemptionCode({
    secret: SECRET,
    invoiceGroupId: GROUP,
    attempt: 1,
    paidOn,
  });
  assert(otherAttempt.formatted !== a.formatted, "attempt changes suffix");
});

Deno.test("December paid_on rolls the printed year forward", () => {
  assert(
    redemptionCodeYear(new Date("2026-12-01T00:00:00Z")) === 2027,
    "december utc",
  );
  assert(
    redemptionCodeYear(new Date("2026-11-30T22:30:00Z")) === 2026,
    "still november in prague? 23:30 CET is still 30 Nov",
  );
  // 2026-11-30 23:30 UTC is 2026-12-01 00:30 in Prague (CET, UTC+1).
  assert(
    redemptionCodeYear(new Date("2026-11-30T23:30:00Z")) === 2027,
    "prague december rollover",
  );
  assert(
    redemptionCodeYear(new Date("2026-06-01T00:00:00Z")) === 2026,
    "june",
  );
});

Deno.test("expires_at is paid_on plus one year", () => {
  const paidOn = new Date("2026-06-15T10:00:00Z");
  const expires = expiresAtFromPaidOn(paidOn);
  assert(expires.toISOString() === "2027-06-15T10:00:00.000Z", expires.toISOString());
});

Deno.test("deriveMatchingCode recovers a collision-bumped hash", async () => {
  const paidOn = new Date("2026-06-15T10:00:00Z");
  const bumped = await deriveRedemptionCode({
    secret: SECRET,
    invoiceGroupId: GROUP,
    attempt: 2,
    paidOn,
  });
  const matched = await deriveMatchingCode({
    secret: SECRET,
    invoiceGroupId: GROUP,
    paidOn,
    expectedHash: bumped.codeHash,
  });
  assert(matched?.formatted === bumped.formatted, "recovered");
  assert(matched?.attempt === 2, "attempt");
});

Deno.test("format keeps the redeem alphabet", () => {
  const formatted = formatRedemptionCode(2027, "ABCDEF");
  assert(formatted === "VYS-2027-ABCDEF", formatted);
  assert(normalizeCode(formatted) === "VYS2027ABCDEF", "normalized");
});
