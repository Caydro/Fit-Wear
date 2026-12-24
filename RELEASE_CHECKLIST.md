# Release checklist

Work through this list before every store release. Items marked "you" need your accounts or a decision only you can make.

## Accounts and keys (you)
- [ ] Google Play Console and Apple Developer accounts. App ID `app.fitwear` on both stores.
- [ ] Android upload keystore. Create it, keep it outside the repo, and fill in `android/key.properties` (storeFile, storePassword, keyAlias, keyPassword).
- [ ] Google Maps key restricted to the Android package and SHA-1, and to the iOS bundle ID. Put it in `android/local.properties` (`MAPS_API_KEY`) and `ios/Flutter/Secrets.xcconfig` (`GMS_API_KEY`).
- [ ] Server Places key (`GOOGLE_PLACES_API_KEY`), restricted to the API server's IP.
- [ ] Google and Apple sign-in client IDs (`GOOGLE_CLIENT_IDS`, `APPLE_CLIENT_IDS`).
- [ ] SMS provider for OTP (bind your provider in `AppServiceProvider`; the `log` driver is refused in production).
- [ ] Paymob merchant account. Set the `PAYMOB_*` variables, point the callback at `/api/v1/payments/webhooks/paymob`, then switch payments on in the admin panel.
- [ ] Firebase project for push. Server: `FCM_*`. App: add `firebase_messaging` and the platform config files (see `fitwear_app/docs/MILESTONE_6_NOTES.md`).
- [ ] The domain `fitwear.app`. Shared links use it (`https://fitwear.app/items/...`). Serve `/.well-known/assetlinks.json` with the release key's SHA-256 so Android opens them in the app; on iOS add the Associated Domains capability and `/.well-known/apple-app-site-association`. Until then links open the browser.
- [ ] Store links in the `app_settings` table (`app.store_urls`), or the "update required" screen has no button.
- [ ] Have a lawyer review the legal texts (terms, privacy, prohibited items). The seeded versions are drafts.
- [ ] Have an accountant confirm the VAT rate and how commission and protection fees are treated.

## Server
- [ ] `APP_ENV=production`, `APP_DEBUG=false`, HTTPS only, real `APP_KEY`.
- [ ] `TRUSTED_PROXIES` set to your load balancer's addresses. Without it every member shares one rate limit and sign-in stops working under load.
- [ ] An outgoing mail service (`MAIL_*`). Password codes are sent by email.
- [ ] MySQL 8.4 with daily backups, plus a tested restore.
- [ ] Redis for cache, queue and locks (`CACHE_STORE=redis`, `QUEUE_CONNECTION=redis`).
- [ ] Meilisearch for search (`SCOUT_DRIVER=meilisearch`), then `php artisan scout:sync-index-settings` and `php artisan scout:import "App\Models\Item"`.
- [ ] Laravel Reverb behind TLS on 443 (`php artisan reverb:start` under a process manager).
- [ ] A queue worker (Horizon on Linux) and a cron entry for `php artisan schedule:run` every minute.
- [ ] Deploy: `composer install --no-dev -o`, `php artisan migrate --force`, `php artisan optimize`, `php artisan filament:assets`, `php artisan storage:link`.
- [ ] Seed reference data once: `php artisan db:seed --class=DatabaseSeeder` (idempotent).
- [ ] Change the one-time password right after the first sign-in (admin panel, account menu, Profile). Consider two-factor sign-in for admins: they can move money.
- [ ] Create the first admin: `php artisan staff:create you@example.com "Name" --role=admin`.
- [ ] An independent security test before real money goes through the app.
- [ ] Error monitoring: connect Sentry or similar to Laravel's log, and set the app's `CrashReporter` adapter.
- [ ] Rate limits reviewed for your expected traffic (`AppServiceProvider::configureRateLimiting`).

## App build
- [ ] Bump `version:` in `pubspec.yaml` (name+build) for every upload.
- [ ] `flutter analyze` is clean and `flutter test` passes.
- [ ] Android: `flutter build appbundle --flavor prod -t lib/main_prod.dart --obfuscate --split-debug-info=build/symbols`. Keep `build/symbols` for crash reports.
- [ ] iOS: built in CI or on a Mac with Xcode. Archive with the prod scheme and the same obfuscation flags.
- [ ] iOS permission texts in Arabic. Add `ar.lproj/InfoPlist.strings` in Xcode (Runner > Info > Localizations) with `NSLocationWhenInUseUsageDescription`, `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription`. This is done in Xcode so the project file stays valid.
- [ ] Look through every screen: `flutter test --update-goldens --dart-define=SHOTS=true test/responsive` saves a picture of each screen on six device sizes in `test/responsive/shots`.
- [ ] Test on a small Android phone, a tablet, a large phone, an iPhone, Arabic and English, light and dark, and with large text.
- [ ] Full flow on a staging server: sign up with a phone, list an item, search, offer, chat, accept, pay with Paymob test cards, confirm receipt, review, request a payout, and approve it in the admin panel.

## Store listing (you)
- [ ] Texts in `fitwear_app/docs/STORE_LISTING.md` (English and Arabic).
- [ ] Screenshots (phone, and tablet for iPad) from the prod build, in both languages.
- [ ] Privacy policy URL, data safety form (Play) and privacy labels (App Store). The app collects phone, email (optional), approximate location, photos, chats and payment records. Card data goes to Paymob only.
- [ ] Content rating questionnaire. The app has user-generated content with reporting and blocking.
- [ ] In-app account deletion is available (Profile, Settings, Delete account). Both stores require this.
