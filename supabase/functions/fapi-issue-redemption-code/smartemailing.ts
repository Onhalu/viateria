/**
 * SmartEmailing contact import for a newly issued Vandery code.
 * The plaintext code is sent in the request body and must never be logged.
 */

export const SMARTEMAILING_IMPORT_URL =
  "https://app.smartemailing.cz/api/v3/import";

export type SmartEmailingConfig = {
  username: string;
  apiKey: string;
  listId: number;
  codeFieldId: number;
  challengeFieldId: number | null;
};

export type SmartEmailingContact = {
  email: string;
  name: string | null;
  surname: string | null;
  formattedCode: string;
  challengeTitle: string | null;
};

export function parsePositiveInt(raw: string | null | undefined): number | null {
  if (raw == null) return null;
  const trimmed = raw.trim();
  if (!/^[0-9]+$/.test(trimmed)) return null;
  const value = Number(trimmed);
  return Number.isInteger(value) && value > 0 ? value : null;
}

export function smartEmailingConfigFromEnv(
  get: (name: string) => string | undefined,
): SmartEmailingConfig | null {
  const username = (get("SMARTEMAILING_USERNAME") ?? "").trim();
  const apiKey = (get("SMARTEMAILING_API_KEY") ?? "").trim();
  const listId = parsePositiveInt(get("SE_VANDERY_LIST_ID"));
  const codeFieldId = parsePositiveInt(get("SE_FIELD_VANDERY_KOD_ID"));
  const challengeFieldId = parsePositiveInt(get("SE_FIELD_VANDERY_VYZVA_ID"));
  if (!username || !apiKey || listId == null || codeFieldId == null) {
    return null;
  }
  return { username, apiKey, listId, codeFieldId, challengeFieldId };
}

export function smartEmailingImportBody(
  config: SmartEmailingConfig,
  contact: SmartEmailingContact,
): Record<string, unknown> {
  const customfields: Array<{ id: number; value: string }> = [
    { id: config.codeFieldId, value: contact.formattedCode },
  ];
  if (config.challengeFieldId != null && contact.challengeTitle) {
    customfields.push({
      id: config.challengeFieldId,
      value: contact.challengeTitle,
    });
  }
  const row: Record<string, unknown> = {
    emailaddress: contact.email,
    contactlists: [{ id: config.listId, status: "confirmed" }],
    customfields,
  };
  if (contact.name) row.name = contact.name;
  if (contact.surname) row.surname = contact.surname;
  return {
    settings: {
      update: true,
      add_namedays: true,
      add_genders: true,
      add_salutions: true,
      preserve_unsubscribed: true,
      skip_invalid_emails: false,
    },
    data: [row],
  };
}

export async function importSmartEmailingContact(
  config: SmartEmailingConfig,
  contact: SmartEmailingContact,
  fetchImpl: typeof fetch = fetch,
): Promise<{ ok: true } | { ok: false; status: number | null }> {
  const auth = btoa(`${config.username}:${config.apiKey}`);
  let response: Response;
  try {
    response = await fetchImpl(SMARTEMAILING_IMPORT_URL, {
      method: "POST",
      headers: {
        Authorization: `Basic ${auth}`,
        Accept: "application/json",
        "Content-Type": "application/json",
      },
      body: JSON.stringify(smartEmailingImportBody(config, contact)),
    });
  } catch {
    return { ok: false, status: null };
  }
  if (response.status < 200 || response.status >= 300) {
    return { ok: false, status: response.status };
  }
  return { ok: true };
}
