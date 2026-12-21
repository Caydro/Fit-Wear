# Dependencies

Versions are pinned by `pubspec.lock` (committed). Upgrade one package at a time: `flutter pub outdated`, read the changelog, upgrade, `flutter analyze`, `flutter test`, commit.

| Package | Why | Wrapped in | How to replace |
|---|---|---|---|
| material_ui | Official Material library (moved out of the Flutter SDK in 3.47) | n/a (UI toolkit) | n/a |
| flutter_bloc | ViewModels (Cubit) + BlocObserver | ViewModels | Large change; keep |
| equatable | Value equality for states and models | n/a | Hand-written `==` |
| get_it + injectable | Dependency injection | `core/di/` | Hand-wire in `register_module.dart` |
| dio | HTTP | `core/network/api_client.dart` | Rewrite ApiClient + interceptors only |
| go_router (+ go_router_builder) | Typed routing, tab shell, deep links | `core/router/` | Router files only |
| flutter_secure_storage | Tokens (Keychain / encrypted storage) | `core/storage/secure_store.dart` | One file |
| shared_preferences | Non-secret settings, config cache | `core/storage/key_value_store.dart` | One file |
| connectivity_plus | Offline detection (hint only) | `core/services/connectivity_service.dart` | One file |
| package_info_plus | Installed version for the force-update check | `core/services/app_info_service.dart` | One file |
| url_launcher | Store and legal links | `core/services/url_opener.dart` | One file |
| intl + flutter_localizations | Arabic/English, number and date formats | `core/l10n/` | n/a (SDK) |
| json_annotation / json_serializable | DTO parsing | `features/*/data/models` | Hand-written `fromJson` |

Dev only: build_runner, injectable_generator, go_router_builder, json_serializable, bloc_test, mocktail, very_good_analysis, flutter_launcher_icons, flutter_native_splash.

Not used on purpose: `freezed` (Equatable + json_serializable cover it with less generated code), shimmer / pinput / photo_view packages (small in-house widgets instead).
