# FitWear API

Laravel 13 REST API for **FitWear, Clothes Exchange**. The Flutter app lives in a separate repository (`fit_wear`).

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

All other tunables are in `config/fitwear.php`. Fees and feature flags live in the database (`fee_settings`, `app_settings`).

## API conventions

- Base path `/api/v1`, `Accept: application/json`, `Accept-Language: ar|en`.
- Success: `{ "success": true, "message": "...", "data": ..., "meta": {...} }`
- Error: `{ "success": false, "message": "...", "code": "validation_failed", "errors": {...} }`
- Lists use cursor pagination: `meta.next_cursor`, `meta.has_more`, `meta.per_page` (max 50).
- `429` responses carry `Retry-After`. Create endpoints accept an `Idempotency-Key` header.
- Auth: Sanctum bearer access token (60 min) + rotating refresh token (`POST /auth/refresh`). Reusing an old refresh token revokes that device's session.

## Endpoints (milestone 2)

`GET /config`, `/categories`, `/size-systems`, `/materials`, `/colors`, `/tags`, `/cities`, `/brands?search=&local_only=&cursor=`
`POST /auth/otp/send`, `/auth/otp/verify`, `/auth/register`, `/auth/login`, `/auth/refresh`, `/auth/logout`, `/auth/logout-all`, `GET /me`

## Notes

- Horizon needs `pcntl`, which Windows lacks: run `php artisan queue:work` locally.
- Tests run on MySQL (`fitwear_testing`) because later milestones use MySQL spatial functions.
