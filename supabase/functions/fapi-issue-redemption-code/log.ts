/**
 * Structured logs for issuance. Never include the plaintext code, HMAC
 * secret, webhook token, or SmartEmailing API key.
 */

const SECRET_KEYS = new Set([
  "code",
  "formatted",
  "formattedCode",
  "normalized",
  "suffix",
  "secret",
  "token",
  "apiKey",
  "api_key",
  "authorization",
]);

export function safeLog(
  level: "info" | "warn" | "error",
  event: string,
  fields: Record<string, unknown> = {},
): void {
  const payload: Record<string, unknown> = { event };
  for (const [key, value] of Object.entries(fields)) {
    if (SECRET_KEYS.has(key)) continue;
    payload[key] = value;
  }
  const line = JSON.stringify(payload);
  if (level === "error") console.error(line);
  else if (level === "warn") console.warn(line);
  else console.log(line);
}

/** True when a log line would leak a known plaintext code. */
export function logLineContainsCode(line: string, formattedCode: string): boolean {
  if (!formattedCode) return false;
  if (line.includes(formattedCode)) return true;
  const compact = formattedCode.replaceAll("-", "");
  return compact.length > 0 && line.includes(compact);
}
