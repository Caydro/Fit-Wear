# Maintaining FitWear

## Every month (about an hour)
1. App: `cd fitwear_app`, then `flutter pub outdated`. Read the changelog of each package with a new version.
2. API: `cd fitwear_api`, then `composer outdated --direct` and `composer audit`.
3. Upgrade **one package at a time**. After each one, run the checks below and commit (`chore(deps): bump <package> to x.y.z`).
4. Look at the admin panel:
   - the last reconciliation (Fees and reports)
   - open disputes, waiting payouts, open reports
5. Check server disk, database backups (restore one to a test database every quarter), and the error log.

## Checks before every commit
App:
```
dart format lib test
flutter analyze
flutter test
```
API:
```
vendor/bin/pint
php artisan test
composer audit
```

## Upgrading Flutter
1. Read the release notes for breaking changes.
2. `flutter upgrade`, then `flutter pub get`.
3. Run the app checks, then build the dev flavor and click through sign-in, listing, chat and paying.
4. If code generation changed: `dart run build_runner build --delete-conflicting-outputs`.

## Upgrading Laravel
1. Read the upgrade guide for the new major version.
2. Bump `laravel/framework` alone, run `composer update laravel/framework -W`, then the API checks.
3. Filament, Scout, Reverb, Sanctum and media library each have their own upgrade notes. Upgrade them one by one.

## Where things live
- Fees, VAT and payout rules: the `fee_settings` table, changed from the admin panel (versioned, audited).
- App switches: the `app_settings` table. In-app payments are switched from the admin panel; the minimum app version, store links and maintenance flag are edited in the table (`app.minimum_version`, `app.store_urls`, `app.maintenance`).
- Timeouts, pagination, deal timings, moderation thresholds: `fitwear_api/config/fitwear.php` and `.env`.
- App network settings (timeouts, retries, circuit breaker): `fitwear_app/lib/core/config/app_constants.dart`.
- Phone, tablet and landscape layouts: `fitwear_app/lib/core/widgets/adaptive.dart`. `test/responsive` opens every screen on six device sizes using recorded API answers (`test/fixtures/api.json`); add a new screen to `screen_checks.dart`.
- How to add a feature in the app: `fitwear_app/HOW_TO_ADD_A_FEATURE.md`.
- Why each package exists and how to replace it: `fitwear_app/DEPENDENCIES.md`.

## If something breaks
- Payments look wrong: run `php artisan ledger:reconcile`. Every difference is listed with the record it comes from. Never edit ledger rows; post a correcting transaction instead.
- A member is stuck in a deal: find it through its payment or dispute in the admin panel, or the `deal_events` table. Every transition is recorded with who did it and when.
- Chat not live: check that `php artisan reverb:start` is running. The app keeps working and refreshes every 15 seconds meanwhile.
