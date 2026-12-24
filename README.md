# Viateria

Gamified tourist challenges (SPEC v1). Hikers and cyclists pick a published challenge, follow OSM-mapped waypoints, verify each stop with a **live camera photo**, and earn a square diploma.

Catalog content is **not** hardcoded in the app. Challenges, waypoints, and promo stripes are authored in **Supabase** (`draft` | `published` | `archived`). The client only renders `published` rows.

## SPEC v1 (in scope)

- Challenge catalog: **open** (all waypoints after access) and **story** (next waypoint unlocks only after the previous is complete)
- Free / paid catalog; **FAPI sales forms** unlock paid challenges (Stripe edge functions remain unused by the CTA)
- **VerifyWaypoint**: GPS within 120 m, otherwise a **live camera photo**
- **RoutePlanner**: hike / bike, km, elevation, time, difficulty, OpenStreetMap link
- Promo widget on the catalog welcome, between Featured and Regions. DB-driven stripes with audience targeting. Exclusive `is_promo` challenges stay out of the ordinary catalog.
- Diploma **1080×1080 PNG** rendered by the `diploma` Edge Function (cs copy). Confetti still plays on a successful verify.
- Custom i18n: **cs / en / de**
- Secrets via environment — never committed
- **Mapa tab**: MapLibre OSM basemap, památky by type, search/filters/list/locate

## Out of scope

Offline cache, Story Unlock Modal media, Open-Meteo, SOS, GPX export, leaderboards, regional stats map.

## Stack

Flutter, MapLibre (`maplibre_gl`) + OSM vector styles, Supabase (Auth, Postgres, Storage), FAPI sales forms, custom i18n.

## Setup

```bash
flutter pub get
cp .env.example .env   # fill SUPABASE_URL, SUPABASE_ANON_KEY, STRIPE_PUBLISHABLE_KEY (legacy)
flutter run --dart-define-from-file=.env
```

Without env vars the app shows a configuration screen instead of inventing catalog content.

## Web release (WEDOS / Limitlessdreams)

Production URL: <http://viateria.limitlessdreams.cz/> (domain root, `base-href` `/`). Hosting is WEDOS; Limitlessdreams handles FTP. Android/iOS builds are unchanged.

The compile-time names are the same as local `.env` / `String.fromEnvironment` in `lib/config/app_config.dart` and `lib/map/map_style_config.dart`:

| `--dart-define` / secret | Required for a working site | Source |
| --- | --- | --- |
| `SUPABASE_URL` | **Yes** | `AppConfig.fromEnvironment` |
| `SUPABASE_ANON_KEY` | **Yes** | `AppConfig.fromEnvironment` |
| `MAP_STYLE_URL` | No (falls back to OpenFreeMap Liberty) | `MapStyleConfig.styleUrlFromEnv` |
| `STRIPE_PUBLISHABLE_KEY` | No (unused by pay CTAs) | `AppConfig.fromEnvironment` |
| `USE_ASSET_PLACE_CATALOG` | No (default reads `public.places`) | `AppConfig.fromEnvironment` |
| `FACEBOOK_APP_ID` | No (empty falls back to the system share sheet) | `diplomaFacebookAppId` |

`FACEBOOK_APP_ID` is the Meta app id used as `source_application` for Instagram Stories and Facebook Stories. Leave it empty until Ondřej supplies the value. Without it, both story buttons share through the system sheet. Desktop web still downloads the PNG and opens the network.

### 1. GitHub Actions secrets

Repo → **Settings → Secrets and variables → Actions → New repository secret**. Names must match the table above (do not invent aliases).

| Secret | Meaning |
| --- | --- |
| `FTP_HOST` | WEDOS FTP hostname |
| `FTP_USER` | FTP username |
| `FTP_PASS` | FTP password |
| `FTP_PATH` | Remote directory relative to the FTP home. Leave unset/empty to use `domains/viateria.limitlessdreams.cz`. Never `/` (main hub) and never `subdom/…` (HTTP 500). |

Pushes to `main` and **Actions → Web release → Run workflow** build `flutter build web --release --base-href=/ --pwa-strategy=none` and upload the `viateria-web` artifact. The empty `flutter_service_worker.js` overwrites any previously deployed offline-first worker. CI then cache-busts `flutter_bootstrap.js`, `manifest.json`, and `main.dart.js` with `?v=<commit>`. If `FTP_HOST` / `FTP_USER` / `FTP_PASS` are set, the same job then FTPS-uploads `build/web` into that remote directory. Deploy never runs on pull requests.

WEDOS FTPS needs `curl --ssl-reqd --ftp-pasv --ftp-skip-pasv-ip --ftp-create-dirs` with per-file retries (`tool/wedos_ftp_upload.sh`). A one-shot `lftp mirror` fails with `425 Security: Bad IP connecting`.

### 2. Local web build

```bash
flutter build web --release --base-href=/ --pwa-strategy=none --dart-define-from-file=.env
cp web/.htaccess build/web/.htaccess
```

`<base href="$FLUTTER_BASE_HREF">` in `web/index.html` is rewritten to `/` by `--base-href=/`.

### 3. Apache `.htaccess` (WEDOS)

Apache must serve `index.html` for unknown paths (Flutter web SPA) **and** override WEDOS's default `Cache-Control: max-age=259200` (3 days). Without the cache rules, browsers keep a stale `main.dart.js` after FTP deploy.

`web/.htaccess` is copied into `build/web` by CI. If an FTP client skips dotfiles, upload that file to the domain root. Header rules (`Header always unset Cache-Control` / `Expires`, then `Header always set Cache-Control`) so WEDOS cannot append a second `max-age=259200`. The no-cache `FilesMatch` is last so it wins over the generic `.otf` immutable rule for `MaterialIcons-Regular.otf`:

| Files | `Cache-Control` | Why |
| --- | --- | --- |
| `index.html`, `flutter_bootstrap.js`, `flutter_service_worker.js`, `version.json`, `manifest.json`, `main.dart.js`, `FontManifest.json`, `AssetManifest.bin.json`, `AssetManifest.json`, `MaterialIcons-Regular.otf` | `no-cache, no-store, must-revalidate` | Entrypoints, manifests, unhashed JS, and the icon font must be revalidated on every visit so a new release is picked up. |
| `flutter.js`, deferred `main.dart.js_N.part.js`, `.last_build_id` | `no-cache, no-store, must-revalidate` | These filenames are **not** content-hashed; a multi-day cache serves yesterday’s bundle. |
| canvaskit, icons, fonts (except MaterialIcons), wasm, images | `public, max-age=31536000, immutable` | Static / hashed assets; long cache is fine. |

### Map style (`MAP_STYLE_URL`)

```bash
flutter run --dart-define=MAP_STYLE_URL=https://api.maptiler.com/maps/streets-v2/style.json?key=YOUR_KEY
# or:
flutter run --dart-define-from-file=.env
```

| Value | Basemap |
| --- | --- |
| Production MapTiler / Stadia / self-hosted style JSON | Use this before release |
| Empty / omitted | Non-prod fallback: `https://tiles.openfreemap.org/styles/liberty` |

**TODO before release:** set a production style URL. Do **not** use `https://tile.openstreetmap.org` as a raster CDN.

Code: `lib/map/map_style_config.dart`. Map places load from Supabase `public.places` (`SupabasePlaceCatalog`). `assets/map/pois.geojson` stays in the repo for tests and for an explicit `USE_ASSET_PLACE_CATALOG=true` dart-define; it is not the production default.

### Supabase

Apply `supabase/migrations/0001_init.sql` (CLI: `supabase db push` or the SQL editor).

Tables: `profiles`, `challenges`, `challenge_i18n`, `waypoints`, `waypoint_i18n`, `challenge_story_steps`, `challenge_story_step_i18n`, `challenge_progress`, `waypoint_progress`, `promo_stripes`, `promo_stripe_i18n`, `promo_segments`, `promo_segment_members`, `promo_assignments`, `purchases`, `places`.

### Promo widget (SPEC-promo-widget)

`supabase/migrations/0015_promo_widget.sql` adds `challenges.is_promo`, stripe `kind` (`exclusive` | `discount`) and optional `promo_diploma_price_cents` / `promo_medal_price_cents`, audience tables, and `list_my_promos()`. The app calls that RPC with the signed-in session. It does not ship `service_role`.

Apply the migration yourself (SQL editor or `supabase db push`). This change does not run it.

The catalog list is hero, then Featured (Vybrané), then the promo slot, then Regions. Zero active stripes (or a failed promo fetch) collapse the slot. One stripe is a forest card. Two or more snap in a carousel. Tap opens the linked challenge. `shellFill` stays on the welcome header and the bottom nav only.

Ordinary catalog queries exclude `is_promo = true`. An exclusive challenge is readable when the caller matches a published, in-window stripe for that challenge. A discount stripe leaves the challenge listed. `start-fapi-checkout` uses `promo_*_price_cents` from an active discount stripe when those values are set.

**Test A** is in the migration: challenge slug `promo-mock` (`is_promo`), one published exclusive stripe `c0ffee00-0000-4000-8000-000000000002` ending 14 days after apply, and **no** `promo_assignments` row, so every signed-in user sees it. Empty segments `new_users` and `cz_users` are seeded too.

**Test B** — show that stripe only to Ondřej. Look up the profile, then insert one assignment. Any assignment row replaces “everyone”:

```sql
select id, display_name, email
from public.profiles
where display_name ilike '%ondřej%'
   or display_name ilike '%ondrej%'
   or email ilike '%ondrej%';

insert into public.promo_assignments (promo_stripe_id, target_type, user_id)
values (
  'c0ffee00-0000-4000-8000-000000000002',
  'user',
  '<ondrej-profile-uuid>'
);
```

Delete that row to restore Test A.

Author content in the dashboard. Only `status = published` is visible. Publish translations for `cs`, `en`, and `de`.

Edge functions:

- `fapi-offer` — authenticated; reads the public FAPI form resource for both reward variants and returns price cents plus terms. Not deployed until `supabase functions deploy fapi-offer`. The app never reads `challenge_prices` for the pay buttons. Browser calls use the shared CORS helper.
- `start-fapi-checkout` — authenticated; calls `challenge_readable` (same promo gate as the catalog) before upserting a pending purchase and returning the FAPI form URL. Free challenges are accepted. Redeploy so a zero-price form can start checkout. Browser calls use the shared CORS helper (`supabase/functions/_shared/cors.ts`).
- `fapi-webhook` — requires `FAPI_WEBHOOK_SECURITY`; marks an existing pending `purchases` row `paid` on a verified FAPI paid-invoice notification
- `send-email` — Auth Send Email hook; requires `SEND_EMAIL_HOOK_SECRET` and a valid webhook signature before it sends
- `create-checkout-session` / `stripe-webhook` — leftover Stripe path; not used by the Flutter pay CTAs

Set function secrets: `FAPI_API_USERNAME`, `FAPI_API_KEY`, required `FAPI_WEBHOOK_SECURITY`, required `SEND_EMAIL_HOOK_SECRET`, and optional `FAPI_CUSTOM_FIELD_ID_*`. Details: `supabase/functions/fapi-webhook/README.md`. Legacy Stripe secrets stay documented for the unused functions: `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`.

Rollbacks live in `supabase/rollbacks/` and are not applied by `supabase db push`. Each file opens its own transaction. Run them with `psql -v ON_ERROR_STOP=1 -f` so a refused guard is a non-zero exit. Without `ON_ERROR_STOP`, psql prints the error and still exits 0.

```bash
psql -v ON_ERROR_STOP=1 -f supabase/rollbacks/20261109145619_revoke_handle_new_user_execute.rollback.sql
```

That command is supposed to fail. To apply one file, opt in during the same session:

```bash
psql -v ON_ERROR_STOP=1 \
  -c "SELECT set_config('viateria.allow_rollback','on',false)" \
  -f supabase/rollbacks/20261109145619_revoke_handle_new_user_execute.rollback.sql
```

`supabase/rollbacks/run.sh` always invokes `psql -v ON_ERROR_STOP=1 -f`. `ALLOW_ROLLBACK=1` sets the guard first.

`start-fapi-checkout`, `fapi-offer`, and `diploma` read `ALLOWED_ORIGINS` (comma-separated browser origins). Production web is `https://viateria.limitlessdreams.cz`. They never send `Access-Control-Allow-Origin: *`. A foreign `Origin` gets no allow-origin header, and every response sends `Vary: Origin`. Preflight is `204`. Localhost origins (`localhost`, `127.0.0.1`, `::1`, any port) are accepted only outside production: a local `SUPABASE_URL` (`127.0.0.1`, `localhost`, or `kong`), or `ENVIRONMENT` / `SUPABASE_ENV` of `local`, `development`, `test`, or `staging`. A hosted project, including hosted staging, is treated as production when that variable is unset, so localhost is refused even if it is listed. Set `ALLOWED_ORIGINS` before deploy, and set `ENVIRONMENT=staging` on a hosted staging project that should accept localhost. This change does not deploy the functions. `redeem-challenge-code` is unchanged. The Flutter client still does not receive `service_role`.

`supabase/migrations/0018_verify_waypoint_challenge_readable.sql` makes `verify_waypoint` use `private.challenge_readable` and adds the public wrapper checkout calls. It is 0018 so it sorts after the story migrations `0016` / `0017`. Apply it yourself before deploying `start-fapi-checkout`. This change does not run it.

Storage bucket: `waypoint-photos` (`{user_id}/{challenge_id}/{waypoint_id}/{uuid}.jpg`).

### Auth

One Supabase client (`Supabase.initialize` in `lib/main.dart`). `auth.uid()` is the user for `profiles`, `purchases`, `challenge_progress`, `waypoint_progress`, and photo uploads. The app does not call anonymous sign-in, and it never ships the `service_role` key.

There is no legacy anonymous user to merge. Visited map places and the last-opened challenge were device-local (`SharedPreferences`). The first signed-in account adopts that snapshot; each later account on the same device keeps its own copy, keyed by `auth.uid()`.

**Signed out.** The router sends every shell route to `/auth`. That gate was already there: published challenges, waypoints, and promos are `authenticated`-only in RLS, so the catalog cannot load without a session. `public.places` is readable by `anon`, but the map UI lives inside the signed-in shell, so it is not browsed while signed out. Verify, purchases, and profile stay on `auth.uid()`.

**Signed in.** Email + password, email magic link (or the 6-digit code), Google, and Apple all create the same kind of session. Logout is on the profile screen. If Google or Apple is not enabled in the Supabase dashboard yet, that button shows a clear error and email sign-in still works.

OAuth uses PKCE (`FlutterAuthClientOptions.authFlowType`, the supabase_flutter 2.17 default). The SDK's deep-link observer exchanges the `code`; the app does not call `getSessionFromUrl` itself.

| Platform | `redirectTo` the app sends |
| --- | --- |
| iOS and Android | `com.viateria.viateria://login-callback` |
| Web | Current origin, query and fragment stripped. Production: `https://viateria.limitlessdreams.cz/` |

Google Cloud and Apple Developer do **not** get the app deep link. They get Supabase's provider callback: `https://yzmbxxgesnbsqygzgdky.supabase.co/auth/v1/callback`.

**Password length.** Supabase Dashboard → Authentication already requires 10 characters (set 2026-11-09 by Ondřej). Sign-up and the new-password screen mirror that minimum, with the error in cs / en / de. Sign-in intentionally does not check length, so a password saved under the old 6–9 character rule still logs in.

**Forgot password.** Sign-in emails a reset link with `resetPasswordForEmail`. `redirectTo` is the same value as OAuth and magic link (the table above). Those URLs already belong in Supabase Auth → Additional Redirect URLs; recovery does not add another one. Opening the link starts a recovery session and the app stays on the new-password screen until `updateUser` saves the password.

Dashboard checklist (providers, redirect URLs, Google web client, Apple Services ID) is in the pull request for this change. Apply `supabase/migrations/0010_oauth_profile_name.sql` so a Google or Apple name is copied onto `profiles.display_name` at signup. That column is display-only; RLS is unchanged.

### FAPI

1. Create sales forms in FAPI (digital diploma, medal + diploma) per locale. Do not invent URLs in the repo. After migrations 0023+, the checkout source of truth is `challenge_sale_forms` (locale → cs → en → de). `challenges.fapi_form_url_diploma` / `fapi_form_url_medal` stay as the legacy fallback until a later contract migration. A null/empty URL disables that pay CTA.
2. Create custom fields named `user_id`, `challenge_id`, `reward_variant` and add them to both forms (see `supabase/functions/fapi-webhook/README.md`).
3. Deploy `fapi-offer`, `start-fapi-checkout`, and `fapi-webhook`. `fapi-offer` is the price and terms source for every challenge. `sync-fapi-prices` does not exist.
4. Point the FAPI paid notification at `/functions/v1/fapi-webhook?token=<FAPI_WEBHOOK_SECURITY>`. The secret is required; an empty value rejects the notification.

Prices under the CTAs come from `fapi-offer` (the public FAPI form resource for the active sale-form URL). The challenge page does not render FAPI terms; the checkout form collects consent. A FAPI price of 0 is shown as free. A variant with no sale form stays disabled and omits the price line. While that call is in flight the buttons stay visible with a loading price; if the function is missing or the form cannot be read, the buttons show a fallback and do not use `challenge_prices` or `diploma_price_cents`. The pending purchase row prefers that same form price and falls back to the CMS cache only when the form cannot be read; `fapi-webhook` replaces the amount from the paid invoice. An active **discount** promo stripe still overrides that CMS placeholder with `promo_diploma_price_cents` / `promo_medal_price_cents` when the form price was not read. Exclusive stripes do not change the price. The catalog reads `challenge_catalog_v` when the view is present and falls back to `challenges` + `challenge_i18n` until then. Signed-in copy uses `profiles.locale` (fallback cs → en → de).

### Challenge architecture migrations (not applied on prod)

Draft only. Apply order on prod, after an explicit OK, is **0018 → 0021 → 0022 → 0023 → 0024 → 0025 → 0026**. `0018_verify_waypoint_challenge_readable.sql` is already in `main` and may not be applied on prod yet. W0 (`0020` / history `20261005125735`) is already on prod. W4 (`0027`, dropping legacy columns) is not in this change. Do not `db push` these files to production from a pull request.

`20261006190006_diploma_generation.sql` is the DBA file synced on 2026-10-07 (no `set_diploma_name` / `name_edits`, PNG paths, buckets `diplomas` and `diploma-assets`). It is not applied on prod. The `diploma` Edge Function (`POST`, user JWT) checks entitlement, caches by `render_hash`, and returns a one-hour signed URL. Without entitlement it responds `402 not_entitled` and does not write the file. The app shows a blurred preview until then. Temporary backgrounds, the VANDERY mark, and Playfair live under `supabase/functions/diploma/assets/` (see `SEED.md`). The Flutter client never receives `service_role`.

### Stripe (unused by CTAs)

Stripe Price id columns and the two Stripe edge functions remain for a later cleanup. Pay CTAs no longer open Checkout.

## Tests

```bash
flutter analyze
flutter test
```

## Unlock rules

| Mode | After access |
| --- | --- |
| **open** | Every waypoint is available. Story steps are ignored. |
| **story** | Waypoint *n+1* unlocks only after waypoint *n* is verified |

Paid challenges require `purchases.status = paid`. The `verify_waypoint` RPC enforces photo path, access, story order, and the same promo readability rule as the catalog (`private.challenge_readable`). It does not check GPS or that a storage object exists.

### Story mode (SPEC-story-mode)

`supabase/migrations/0016_challenge_story_steps.sql` adds `challenge_story_steps` and `challenge_story_step_i18n` (`opening` | `before_waypoint` | `closing`). A `before_waypoint` row points at the waypoint it introduces. `0017_verify_waypoint_story_enrich.sql` returns `next_story_step_id`, `closing_story_step_id`, and `unlocked_waypoint_id` without changing the n+1 gate or the open-mode path. It keeps the exclusive-promo check from `0015`. `0018` then replaces that function with `private.challenge_readable` (published, and a promo audience match when `is_promo`) and still returns the three story ids.

The stop list is one vertical sequence. The opening chapter is always first and stays visible before payment (its card starts expanded, and a YouTube URL on any chapter plays in the card above the body). Once the reader has access, each unlocked `before_waypoint` chapter sits immediately before the stop it introduces. The closing chapter is always last, including before the last verify and before payment. A step with no YouTube URL, image, or body is skipped. The paywall gates the places after the intro: unverified stops stay locked (“Další zastávka” / “Next stop” / “Nächster Halt”) until the purchase is paid and the previous stop is verified. A verified stop keeps its real name, category icon, and map coordinate even while the purchase is still pending. `StoryChapterCard` is an inline cream card (beige border, Onest forest title). `shellFill` stays off the card. After a successful verify the list scrolls to the new chapter and expands it once. Reduce-motion scrolls without expanding. Completing a story challenge returns to that list (the diploma stays on the page). Open mode still opens the diploma.

On the map, unlocked and finished stops use the category icon on the real place coordinate. Locked stops are a sage `?` in a fog cluster at least 2 km from every true coordinate — not the real lat/lng and not a ±200 m jitter. Tapping `?` says “Nejdřív dolož předchozí místo” and does not pan. The route planner offers only unlocked stops.

**story-mock** (slug, free, published, three waypoints) is the prod fixture. Open it while signed in to walk opening → verify → next chapter → closing. Apply `0016` and `0017` yourself if a database was created from this repo; prod already has them.

## Project layout

```
lib/domain/          unlock rules, route planner, photo policy
lib/data/            Supabase repositories
lib/map/             MapLibre style, place catalog, search/filter
lib/l10n/            custom cs/en/de strings
lib/ui/              catalog, challenge, map, verify, diploma, settings
supabase/migrations  Postgres + RLS + Storage
supabase/functions   FAPI checkout + webhook (Stripe leftovers kept)
```
