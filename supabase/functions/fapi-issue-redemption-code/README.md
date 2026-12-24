# fapi-issue-redemption-code

Issues one Vandery redemption code after a paid FAPI medal invoice on vyslapni.cz and imports the buyer into SmartEmailing.

This function is separate from `fapi-webhook`. Do not change `fapi-webhook` for this flow.

Setup, secrets, and the FAPI notification URL: [`docs/fapi-redemption-codes.md`](../../../docs/fapi-redemption-codes.md).

```bash
deno test --allow-read supabase/functions/fapi-issue-redemption-code/
```
