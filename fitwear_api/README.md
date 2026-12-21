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

Run `php artisan storage:link` once so profile photos are served from `public/storage`.

## Notes

- The scheduler sends saved-search alerts hourly: run `php artisan schedule:work` locally.
- Switching to Meilisearch: set the env vars, then `php artisan scout:sync-index-settings` and `php artisan scout:import "App\Models\Item"`.
- Horizon needs `pcntl`, which Windows lacks: run `php artisan queue:work` locally.
- Tests run on MySQL (`fitwear_testing`) because later milestones use MySQL spatial functions.
