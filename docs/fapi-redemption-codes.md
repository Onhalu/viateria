# FAPI medal purchases → Vandery redemption codes

When a customer pays a mapped medal form on [vyslapni.cz](https://vyslapni.cz), `fapi-issue-redemption-code` issues exactly one single-use code `VYS-YYYY-XXXXXX`, stores only its SHA-256 hash in `public.challenge_redemption_codes`, and imports the buyer plus the code into SmartEmailing. SmartEmailing sends the email. The buyer redeems the code in the Vandery app with **Mám kód pro otevření výzvy** (`redeem-challenge-code`).

This path is separate from `fapi-webhook`. In-app challenge checkout and VANDERY+ stay on `fapi-webhook`. Do not point those forms at this function.

**Ask first before applying the migration, setting production secrets, or deploying the Edge function.** This document is the setup review artifact. Do not run production migrations or production deploys from the implementation PR.

CSV import of already-issued codes remains in [`docs/redemption-codes-import.md`](redemption-codes-import.md).

## Mapped FAPI forms

`public.challenge_redemption_forms` is the allow-list. Only an **active** row issues a code.

| FAPI form id | Challenge | Challenge id |
| --- | --- | --- |
| `188757` | Toulky Pálavou | `7f5eaf37-9efb-47da-935f-ff9e986cc197` |
| `228996` | Na střechu Beskyd | `f7d9a26d-cb6e-4391-934c-8b3ce9b6b293` |
| `315679` | Poutní záhady Moravy | `3eb22c56-4785-40b7-8d48-34d06b1fc707` |
| `315673` | Tajemství Českého středohoří | `7cb91390-1509-49c7-a0b6-b3f63fcdf202` |
| `315682` | Po stopách rozhleden | `81ec84d0-d28d-4551-b92e-23fa5f7b47af` |
| `315667` | Výzva srdce Orlických hor | `504286d2-913c-41a8-8738-b3540e3556c1` |
| `315688` | Toulky po Vysočině | `0f48698b-832f-432f-b40e-020a53085a87` |

The seed insert is guarded by `WHERE EXISTS (SELECT 1 FROM public.challenges WHERE id = …)` so a clean local database without those challenge rows still applies.

## Edge Function secrets

Set these on the Supabase project that will run the function. Never commit the values.

```bash
# Required. Timing-safe compare against ?token=. Unset secret rejects every call.
supabase secrets set FAPI_REDEMPTION_WEBHOOK_SECURITY="<random string>"

# Same FAPI API credentials as fapi-webhook.
supabase secrets set FAPI_API_USERNAME="<fapi login email>"
supabase secrets set FAPI_API_KEY="<fapi API token>"

# HMAC key for deterministic codes. Rotating it makes unsynced retries fail
# closed (stored hash no longer matches). Keep it stable after the first issue.
supabase secrets set REDEMPTION_CODE_SECRET="<random string>"

supabase secrets set SMARTEMAILING_USERNAME="<smartemailing login email>"
supabase secrets set SMARTEMAILING_API_KEY="<smartemailing API key>"
supabase secrets set SE_VANDERY_LIST_ID="<contact list id>"
supabase secrets set SE_FIELD_VANDERY_KOD_ID="<custom field id for the code>"

# Optional. When set, the published Czech challenge title is written too.
supabase secrets set SE_FIELD_VANDERY_VYZVA_ID="<custom field id for the challenge>"
```

`FAPI_API_TOKEN` is accepted as an alias of `FAPI_API_KEY`. `FAPI_API_BASE` defaults to `https://api.fapi.cz`.

`SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` are provided by the Edge runtime.

Use a **different** webhook token from `FAPI_WEBHOOK_SECURITY`. The two functions must not share a URL.

## FAPI notification URL

On each mapped medal form (or as a dedicated paid-invoice webhook that only those forms should hit), set:

```
https://<project>.supabase.co/functions/v1/fapi-issue-redemption-code?token=<FAPI_REDEMPTION_WEBHOOK_SECURITY>
```

FAPI POSTs `id` (or `invoice`), `time`, `security`. The function:

1. Rejects a missing or wrong token with 401. An unset secret fails closed.
2. `GET /invoices/{id}` and verifies the official SHA-1 `security` hash.
3. Returns HTTP 200 `{ "status": "skipped", "reason": "…" }` for unpaid, cancelled, proforma, credit note, in-app `viateria:` / `viateria-plus` / `user_id` / `challenge_id` invoices, unmapped forms, and a missing buyer email.
4. Derives `VYS-YYYY-XXXXXX` from `HMAC-SHA256(REDEMPTION_CODE_SECRET, invoice_group_id:attempt)`. December `paid_on` (Europe/Prague) prints the next year. The alphabet is `ABCDEFGHJKLMNPQRSTUVWXYZ23456789`.
5. Inserts the hash through `issue_redemption_code_for_invoice`. A second document with the same `invoice_group_id` (proforma then tax invoice) returns the existing row.
6. Claims a two-minute SmartEmailing import lease, then imports the contact. A concurrent delivery that finds the lease held returns HTTP 500 so FAPI retries later. A non-2xx or network error releases the lease and returns HTTP 500 so FAPI retries. The retry derives the same code. After a successful import, `se_synced_at` is set and a later replay returns `{ "status": "already_issued" }` without calling SmartEmailing again.

The buyer email is stored as `lower(btrim(email))` and must match the Vandery account at redeem. The code expires one year after `paid_on`.

## SmartEmailing

Create (or reuse):

- A contact list for medal buyers. Put its numeric id in `SE_VANDERY_LIST_ID`.
- A custom field that holds the plaintext code. Put its id in `SE_FIELD_VANDERY_KOD_ID`.
- Optionally a custom field for the challenge title (`SE_FIELD_VANDERY_VYZVA_ID`).

Build the transactional / automation email on that list so it sends when the contact is imported with the code field filled. The Edge function only calls `POST https://app.smartemailing.cz/api/v3/import` with Basic auth. It does not send mail itself.

Import settings:

```json
{
  "update": true,
  "add_namedays": true,
  "add_genders": true,
  "add_salutions": true,
  "preserve_unsubscribed": true,
  "skip_invalid_emails": false
}
```

The contact is added to the list as `confirmed`. `preserve_unsubscribed` keeps an earlier unsubscribe.

## Database

Migration: `supabase/migrations/20261224120000_fapi_issue_redemption_code.sql`.

- Adds `fapi_invoice_group_id`, `fapi_invoice_id`, `fapi_form_id`, `se_synced_at`, `se_sync_claimed_at` to `challenge_redemption_codes`.
- Partial unique index on `fapi_invoice_group_id`.
- `challenge_redemption_forms`, RLS on, `service_role` only.
- `issue_redemption_code_for_invoice`, `claim_redemption_code_se_sync`, `release_redemption_code_se_claim`, and `mark_redemption_code_se_synced`, `EXECUTE` for `service_role` only.

Apply on staging only after explicit approval. Production apply is a separate Ask-first step.

## Local tests

```bash
deno test --allow-read supabase/functions/fapi-issue-redemption-code/
deno test --allow-read supabase/functions/redeem-challenge-code/code_test.ts
```

The unit tests cover deterministic HMAC codes, December year rollover, webhook auth, skip reasons, `invoice_group_id` idempotency, SmartEmailing retry, and that logs never contain the plaintext code.
