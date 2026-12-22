# FitWear API

Laravel 13 REST API for **FitWear, Clothes Exchange**. The Flutter app is in `../fitwear_app`.

## Setup (Windows + Laragon)

1. Start Laragon (MySQL 8.4). PHP 8.3+ and Composer must be on the PATH.
2. `composer install`
3. `copy .env.example .env` then `php artisan key:generate`
4. Create the databases: `fitwear` and `fitwear_testing` (utf8mb4).
5. `php artisan migrate --seed` (seeders are idempotent; safe to re-run).
6. `php artisan serve --host=0.0.0.0 --port=8000`
7. Android emulator base URL: `http://10.0.2.2:8000/api/v1`. A real phone: your PC's LAN IP.
8. OTP codes are written to `storage/logs/laravel.log` while `FITWEAR_SMS_DRIVER=log`.
9. Before every commit: `vendor/bin/pint` and `php artisan test`.

## Environment variables

| Variable | Default | Meaning |
|---|---|---|
| `FITWEAR_ACCESS_TOKEN_TTL` | 60 | Access token lifetime (minutes) |
| `FITWEAR_REFRESH_TOKEN_TTL_DAYS` | 30 | Refresh token lifetime (days) |
| `FITWEAR_OTP_TTL` | 300 | OTP validity (seconds) |
| `FITWEAR_OTP_COOLDOWN` | 60 | Seconds before another code can be requested |
| `FITWEAR_SMS_DRIVER` | log | SMS provider (`log` is refused in production) |
| `FITWEAR_LOOKUPS_CACHE_TTL` | 3600 | Lookup cache lifetime (seconds) |
| `GOOGLE_CLIENT_IDS` | empty | Comma-separated Google OAuth client IDs accepted as token audience (Android, iOS, web) |
| `APPLE_CLIENT_IDS` | app.fitwear | Apple bundle / Services IDs accepted as token audience |
| `GOOGLE_PLACES_API_KEY` | empty | Server key for place search and reverse geocoding. Empty = city-list fallback |
| `SCOUT_DRIVER` | database | Search engine. Use `meilisearch` in production |
| `MEILISEARCH_HOST` / `MEILISEARCH_KEY` | localhost / empty | Meilisearch connection when `SCOUT_DRIVER=meilisearch` |
| `REVERB_APP_ID` / `REVERB_APP_KEY` / `REVERB_APP_SECRET` | empty | Realtime chat server credentials (generate your own per environment) |
| `REVERB_HOST` / `REVERB_PORT` / `REVERB_SCHEME` | localhost / 8080 / http | Where the app connects for realtime; public, sent in `/config` |
| `FITWEAR_PUSH_DRIVER` | log | Push notifications: `log` (development) or `fcm` |
| `FCM_PROJECT_ID` / `FCM_CREDENTIALS_PATH` | empty | Firebase project and the service-account JSON path (keep it outside the web root) |
| `FITWEAR_OFFER_TTL_HOURS` | 48 | Unanswered offers expire after this |
| `FITWEAR_AUTO_CONFIRM_HOURS` | 72 | An exchange confirmed by one side completes after this |
| `PAYMENTS_GATEWAY` | fake | `fake` (local test checkout, refused in production) or `paymob` |
| `PAYMOB_SECRET_KEY` / `PAYMOB_PUBLIC_KEY` / `PAYMOB_HMAC_SECRET` | empty | Paymob credentials (dashboard) |
| `PAYMOB_INTEGRATION_IDS` | empty | Comma-separated integration IDs offered at checkout |
| `PAYMENTS_FALLBACK_EMAIL` | payments@fitwear.app | Sent to Paymob for members without an email |
| `PAYOUTS_MANUAL_COUNT` | 3 | A member's first payouts wait for admin approval |
| `FITWEAR_BANNED_WORDS` | replica,... | Comma-separated words that hold a new account's listing for review |
| `FITWEAR_MODERATION_NEW_ACCOUNT_DAYS` | 7 | Accounts younger than this get automatic listing checks |
| `FITWEAR_AUTO_HIDE_REPORTS` | 3 | Distinct reporters before an item is hidden for review |
| `MAIL_MAILER` | log | Password reset codes go to `storage/logs/laravel.log` while this is `log` |

All other tunables are in `config/fitwear.php`. Fees and feature flags live in the database (`fee_settings`, `app_settings`).

## API conventions

- Base path `/api/v1`, `Accept: application/json`, `Accept-Language: ar|en`.
- Success: `{ "success": true, "message": "...", "data": ..., "meta": {...} }`
- Error: `{ "success": false, "message": "...", "code": "validation_failed", "errors": {...} }`
- Lists use cursor pagination: `meta.next_cursor`, `meta.has_more`, `meta.per_page` (max 50).
- `429` responses carry `Retry-After`. Create endpoints accept an `Idempotency-Key` header.
- Auth: Sanctum bearer access token (60 min) + rotating refresh token (`POST /auth/refresh`). Reusing an old refresh token revokes that device's session.

## Endpoints

Public: `GET /config`, `/categories`, `/size-systems`, `/materials`, `/colors`, `/tags`, `/cities`, `/brands?search=&local_only=&cursor=`, `/legal/{terms|privacy|prohibited-items}`

Auth: `POST /auth/otp/send`, `/auth/otp/verify`, `/auth/register`, `/auth/login`, `/auth/social`, `/auth/password/forgot`, `/auth/password/reset`, `/auth/refresh`, `/auth/logout`, `/auth/logout-all`

Member: `GET|PUT|DELETE /me`, `POST|DELETE /me/avatar`, `GET|PUT /me/sizes`, `GET|POST /me/addresses`, `PUT|DELETE /me/addresses/{id}`, `POST /me/consents`, `POST /me/phone`, `POST /me/phone/verify`, `POST|GET /me/export`, `GET /places/autocomplete`, `GET /places/reverse-geocode`, `GET /places/{placeId}`

Items: `GET /items` (filters, `sort=nearest|newest|price_asc|price_desc|popular`, `lat`/`lng`/`radius_km`, cursor), `/items/count`, `/items/map?bbox=s,w,n,e`, `/items/{id}`, `/items/{id}/similar`, `/search/suggestions?q=`, `/users/{id}`, `/users/{id}/items`. Member: `POST /items`, `PUT|DELETE /items/{id}`, publish, status, photos, `GET /me/items`, `POST|DELETE /items/{id}/favorite`, `GET /me/favorites`, `GET|POST /me/saved-searches`, `PUT|DELETE /me/saved-searches/{id}`, `GET /fees/preview`.

Deals: `POST /items/{id}/deals`, `GET /deals?role=buying|selling&state=open|closed`, `GET /deals/{id}`, `POST /deals/{id}/counter|accept|decline|cancel|arrange|ship|received|review`. Chat: `POST /items/{id}/conversation`, `GET /conversations`, `GET /conversations/unread`, `GET /conversations/{id}`, `GET|POST /conversations/{id}/messages`, `POST /conversations/{id}/read|typing`. Safety: `GET /me/blocks`, `POST|DELETE /users/{id}/block`. Notifications: `GET /me/notifications`, `POST /me/notifications/read`, `POST|DELETE /me/devices`. Public: `GET /users/{id}/reviews`. Realtime auth: `POST /broadcasting/auth` (private channels `users.{id}` and `conversations.{id}`).

Money: `POST /deals/{id}/pay` (hosted checkout link), `POST /deals/{id}/dispute`, `POST /deals/{id}/dispute/withdraw`, `GET /me/wallet`, `GET /me/wallet/transactions`, `GET|POST /me/payouts`, `GET /me/invoices`, `GET /me/invoices/{number}/link`. Provider callback: `POST /payments/webhooks/{gateway}` (signature-verified, no token).

Run `php artisan storage:link` once so profile photos are served from `public/storage`.

## Admin panel

Filament at `/admin`. Create the first admin with `php artisan staff:create you@example.com "Name" --role=admin` (prints a one-time password). Moderators (`--role=moderator`) handle members, items and reports; admins also handle money, fees and settings. Every action is written to the audit log.

## Notes

- The scheduler sends saved-search alerts hourly and expires offers every 15 minutes: run `php artisan schedule:work` locally.
- Ledger reconciliation runs daily at 03:00 (`php artisan ledger:reconcile`).
- Realtime chat: `php artisan reverb:start`. Without it the app still works and refreshes chats every 15 seconds.
- Switching to Meilisearch: set the env vars, then `php artisan scout:sync-index-settings` and `php artisan scout:import "App\Models\Item"`.
- Horizon needs `pcntl`, which Windows lacks: run `php artisan queue:work` locally.
- Tests run on MySQL (`fitwear_testing`) because later milestones use MySQL spatial functions.
