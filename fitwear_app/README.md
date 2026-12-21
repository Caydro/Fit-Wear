# FitWear (Flutter app)

FitWear, Clothes Exchange: list, exchange and sell clothes and shoes nearby. Android and iOS, Arabic and English.
The Laravel API is in `../fitwear_api`.

## Run it (under 10 steps)

1. Install Flutter 3.50+ (`flutter --version`).
2. `flutter pub get`
3. Start the API (see the API README): `php artisan serve --host=0.0.0.0 --port=8000`
4. Run the dev flavor on an Android emulator:
   `flutter run --flavor dev -t lib/main_dev.dart`
5. On a real phone, point at your PC's LAN IP:
   `flutter run --flavor dev -t lib/main_dev.dart --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1`
6. Staging / prod: `--flavor staging -t lib/main_staging.dart`, `--flavor prod -t lib/main_prod.dart`.
7. After changing annotated code or ARB files: `dart run build_runner build` and `flutter gen-l10n`.
8. Before every commit: `dart format lib test`, `flutter analyze`, `flutter test`.
9. Release builds: `flutter build appbundle --flavor prod -t lib/main_prod.dart --obfuscate --split-debug-info=build/symbols` (keep the symbols for crash reports).

## Flavors

| Flavor | Android app id | App name | Default API |
|---|---|---|---|
| dev | `app.fitwear.dev` | FitWear Dev | `http://10.0.2.2:8000/api/v1` (emulator to host) |
| staging | `app.fitwear.staging` | FitWear Staging | `https://staging-api.fitwear.app/api/v1` |
| prod | `app.fitwear` | FitWear | `https://api.fitwear.app/api/v1` |

Only the dev flavor allows plain HTTP. iOS flavors (Xcode schemes) are set up when a Mac or macOS CI is available; until then iOS builds use one scheme with bundle id `app.fitwear`.

## Build-time variables

| `--dart-define` | Purpose |
|---|---|
| `API_BASE_URL` | Override the flavor's API base URL |
| `GOOGLE_SERVER_CLIENT_ID` | Google "web" OAuth client ID. Without it the Google button is hidden |

## Keys that stay on your machine

- Android Maps key: add `MAPS_API_KEY=...` to `android/local.properties` (never committed).
- iOS Maps key: create `ios/Flutter/Secrets.xcconfig` with `MAPS_API_KEY=...` (git-ignored).
- Without a Maps key the location picker shows a blank map; search and "use my location" still work.
- Sign in with Apple is shown on iOS only and needs the capability enabled in Xcode.

No secrets go into the app. Release signing reads `android/key.properties` (not committed).

## Docs

- `docs/DESIGN.md`: colours, type, spacing, motion
- `HOW_TO_ADD_A_FEATURE.md`: the MVVM recipe
- `DEPENDENCIES.md`: every package, why, and how to replace it
- `PROJECT_NOTES.md`: conventions and decisions
