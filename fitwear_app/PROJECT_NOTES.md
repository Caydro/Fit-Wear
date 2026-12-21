# Project notes

## Conventions
- MVVM, feature-first: `features/<name>/{data,domain,ui}`. ViewModels are Cubits named `<Screen>ViewModel`; states use Equatable (sealed classes for load flows, status enum for forms).
- Imports: `package:fit_wear/...` only. Material comes from `package:material_ui/material_ui.dart` (not `package:flutter/material.dart`, which is deprecated in Flutter 3.47+).
- Localization delegates: `AppLocalizations.delegate` + `GlobalMaterialLocalizations.delegates` from material_ui. If a third-party widget still uses `flutter/material`, wrap it in `MaterialUiCompatibilityBridge` (a temporary, deprecated migration helper).
- Constructors use the classic `ClassName(...)` form; the `unnecessary_type_name_in_constructor` lint is off on purpose.
- Line length 100 (`formatter.page_width`).
- Generated files (`*.g.dart`, `injection.config.dart`, `core/l10n/generated/`) are committed so a fresh clone runs without build_runner; CI regenerates and fails if they are stale.

## API contract
- Base `/api/v1`. Envelope: `{success, message, data, meta}` / `{success:false, message, code, errors}`.
- Auth: access token (60 min) + rotating refresh token. The client refreshes 30 s before expiry and once on 401 (single-flight). A rejected refresh clears tokens and fires `TokenStore.onSessionExpired`; a network failure during refresh keeps the session.

## Resilience settings (`core/config/app_constants.dart`)
Timeouts 10/20/20 s; retries 3 (300 ms, 600 ms, 1.2 s + up to 20% jitter, idempotent only); max 5 parallel requests; circuit opens after 5 server-side failures for 30 s; config cache valid 7 days.

## Session and routing
- `AuthRepository` is the source of truth for the signed-in member (`userChanges` stream, cached in secure storage for offline start). `SessionViewModel` mirrors it app-wide; the router's `authRedirect` protects member pages and forces "complete profile" (name + current terms) before them.
- Guests can browse; sign-in is offered from the Profile tab and, later, from member-only actions.

## Decisions
- Brand mark cut from the supplied logo JPG for development; replace `assets/brand/*` with the designer's transparent PNG/SVG before release, then rerun `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create`.
- Dark splash uses a cream silhouette of the mark on wine, because the crimson mark disappears on wine.
- Firebase (Crashlytics, Analytics, FCM) is added when the three Firebase projects exist; `CrashReporter` currently logs in debug.
- Social sign-in links to an existing email account only if that email was verified, to prevent account pre-hijacking; otherwise the API answers 409.
- Places (search, reverse geocoding) go through the API so the Google key never ships in the app; without a key the API falls back to the seeded city list.
