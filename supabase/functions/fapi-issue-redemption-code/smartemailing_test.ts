import {
  smartEmailingConfigFromEnv,
  smartEmailingImportBody,
} from "./smartemailing.ts";

function assert(condition: boolean, message: string) {
  if (!condition) throw new Error(message);
}

Deno.test("import body matches the required SmartEmailing settings", () => {
  const config = smartEmailingConfigFromEnv((name) => {
    const values: Record<string, string> = {
      SMARTEMAILING_USERNAME: "se-user",
      SMARTEMAILING_API_KEY: "se-key",
      SE_VANDERY_LIST_ID: "12",
      SE_FIELD_VANDERY_KOD_ID: "34",
      SE_FIELD_VANDERY_VYZVA_ID: "56",
    };
    return values[name];
  });
  assert(config != null, "config");
  const body = smartEmailingImportBody(config!, {
    email: "buyer@example.com",
    name: "Eva",
    surname: "Novakova",
    formattedCode: "VYS-2026-ABCDEF",
    challengeTitle: "Toulky Pálavou",
  });
  const settings = body.settings as Record<string, unknown>;
  assert(settings.update === true, "update");
  assert(settings.add_namedays === true, "namedays");
  assert(settings.add_genders === true, "genders");
  assert(settings.add_salutions === true, "salutions");
  assert(settings.preserve_unsubscribed === true, "preserve");
  assert(settings.skip_invalid_emails === false, "skip invalid");
  const data = body.data as Array<Record<string, unknown>>;
  assert(data[0].emailaddress === "buyer@example.com", "email");
  assert(data[0].name === "Eva", "name");
  assert(data[0].surname === "Novakova", "surname");
  const lists = data[0].contactlists as Array<{ id: number; status: string }>;
  assert(lists[0].id === 12 && lists[0].status === "confirmed", "list");
  const fields = data[0].customfields as Array<{ id: number; value: string }>;
  assert(fields[0].id === 34 && fields[0].value === "VYS-2026-ABCDEF", "code");
  assert(fields[1].id === 56 && fields[1].value === "Toulky Pálavou", "title");
});

Deno.test("challenge title field is omitted when the env id is unset", () => {
  const config = smartEmailingConfigFromEnv((name) => {
    const values: Record<string, string> = {
      SMARTEMAILING_USERNAME: "se-user",
      SMARTEMAILING_API_KEY: "se-key",
      SE_VANDERY_LIST_ID: "12",
      SE_FIELD_VANDERY_KOD_ID: "34",
    };
    return values[name];
  });
  const body = smartEmailingImportBody(config!, {
    email: "buyer@example.com",
    name: null,
    surname: null,
    formattedCode: "VYS-2026-ABCDEF",
    challengeTitle: "Toulky Pálavou",
  });
  const data = body.data as Array<Record<string, unknown>>;
  const fields = data[0].customfields as Array<{ id: number }>;
  assert(fields.length === 1, "only the code field");
});
