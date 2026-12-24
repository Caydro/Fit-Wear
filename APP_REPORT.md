# FitWear: final report

FitWear, Clothes Exchange: a Flutter app (Android and iOS, Arabic and English, light and dark) and a Laravel API with an admin panel. Members exchange, sell or give away clothes and shoes near them, with escrow payments, chat, ratings and moderation. Built in 9 milestones; each one was analysed, tested, committed and pushed separately.

## 1. Health

There was no "before": this is a new build. The scores below are an honest self-assessment against the standards in the build brief.

| Area | Score | Why |
|---|---|---|
| Stability | 8/10 | Every screen handles loading, empty, error and offline states. Resilient request layer, a realtime fallback to polling, and idempotent money operations. Not yet run on real devices against production services. |
| Maintainability | 9/10 | MVVM, feature-first, one ViewModel per screen, repositories behind interfaces, third-party SDKs behind adapters. Strict lints with zero warnings. Per-milestone notes plus HOW_TO_ADD_A_FEATURE and MAINTENANCE guides. |
| Performance | 7/10 | Keyset pagination everywhere, lazy lists, sized image decoding, single-query unread counts. Not profiled on a low-end device yet; search runs on MySQL until Meilisearch is switched on. |
| Security | 8/10 | Rotating refresh tokens with reuse detection, secure storage, server-side state machines, signed webhooks, an encrypted payout destination, contact masking, rate limits, an audited admin. No external penetration test yet. |
| Tests | 8/10 | 196 API feature tests (Pint clean), including attacks tried against the whole API, and 254 app tests, including every screen on six device sizes in both languages, money flows with a zero trial balance and accessibility at large text in both languages. No device integration tests yet. |

## 2. Architecture

```mermaid
flowchart LR
  subgraph App[Flutter app]
    V[Views] --> VM[ViewModels Cubit]
    VM --> R[Repositories]
    R --> S[Services]
    S --> AC[ApiClient: offline check, circuit breaker, single-flight, limiter, auth refresh, retry]
    VM --> RT[RealtimeClient Pusher protocol]
  end
  subgraph API[Laravel API]
    C[Controllers] --> SV[Services: Deals, Chat, Payments, Ledger, Payouts, Moderation]
    SV --> DB[(MySQL)]
    SV --> GW[PaymentGateway: Paymob / Fake]
    SV --> PS[PushSender: FCM / Log]
    SV --> BR[Reverb broadcasting]
    F[Filament admin] --> AA[AdminActions + audit log] --> SV
  end
  AC -->|HTTPS JSON| C
  RT -->|WSS| BR
  GW -->|signed webhook| C
```

App folders: `lib/core` (config, DI, network and resilience, realtime, router, theme, l10n, widgets, pagination) and `lib/features/<feature>/{data,domain,ui}`. The features are onboarding, auth, profile, location, catalog, listing, discovery, deals, chat, wallet and safety.

API folders: `app/Services` (Auth, Listing, Discovery, Deals, Chat, Money, Admin, Settings, Geo), `app/Http/{Controllers/Api/V1,Resources,Requests}`, `app/Support` (Payments, Push, Realtime, Http), and `app/Filament`.

## 3. What was built
| Milestone | Highlights | Notes |
|---|---|---|
| 1 Plan | Screens, ERD, API list, design direction | `fitwear_app/docs/MILESTONE_1_PLAN.md`, `DESIGN.md` |
| 2 Foundation | Flavors, theme, RTL, icons and splash, router, DI, network layer, CI, Laravel auth base, seeders | |
| 3 Auth and profile | Phone OTP, Google and Apple, email login and reset, profile, sizes, addresses with map, consents, deletion with export | `MILESTONE_3_NOTES.md` |
| 4 Listing | 6-step editor, photos (EXIF stripped), drafts, my listings, item page, seller page, fee preview | `MILESTONE_4_NOTES.md` |
| 5 Discovery | Feed, search, filters with live count, 5 sorts with keyset cursors, distance on a fuzzed point, map clusters, favourites, saved searches with alerts | `MILESTONE_5_NOTES.md` |
| 6 Deals and chat | Offers, purchases, exchanges with top-ups, requests, counter and accept with reservation, realtime chat, contact masking, notifications, FCM adapter, reviews, blocks | `MILESTONE_6_NOTES.md` |
| 7 Money | Paymob and fake gateways, escrow, double-entry ledger, wallet, payouts, refunds, disputes, invoices (PDF) | `MILESTONE_7_NOTES.md` |
| 8 Admin and safety | Filament panel with roles, audit log, reports with auto-hide, moderation on publish, reconciliation, financial reports and CSV | `MILESTONE_8_NOTES.md` |
| 9 Polish | Single-query unread counts, accessibility tests (large text, RTL, tap targets) and a header fix, release checklist, store texts, this report | `RELEASE_CHECKLIST.md` |

## 4. Dependencies (app)
| Package | Purpose | Wrapper | Risk |
|---|---|---|---|
| flutter_bloc, equatable | ViewModels and state | none (core pattern) | Low |
| get_it, injectable | DI | `core/di` | Low |
| dio | HTTP | `core/network/api_client.dart` | Low |
| go_router (+ builder) | Typed routes | `core/router` | Low |
| flutter_secure_storage | Tokens | `core/auth/token_store.dart` | Low |
| shared_preferences | Settings, drafts | `core/storage/key_value_store.dart` | Low |
| connectivity_plus | Offline hint | `core/services/connectivity_service.dart` | Low |
| cached_network_image | Photos | `core/widgets/network_photo.dart` | Low |
| google_maps_flutter, geolocator | Map, location | `features/location` services | Medium (needs keys) |
| google_sign_in, sign_in_with_apple | Social sign-in | `features/auth/data` | Medium (provider changes) |
| image_picker | Photos | `core/services/image_picker_service.dart` | Low |
| url_launcher, share_plus, package_info_plus | Links, share, version | `core/services/*` | Low |
| web_socket_channel | Realtime chat | `core/realtime/realtime_client.dart` | Low |
| material_ui, intl, crypto, json_annotation | UI kit, formatting, hashing, JSON | none | Low |

API: Laravel 13, Sanctum, Scout + Meilisearch client, Reverb, Filament 5, Spatie media library, dompdf, firebase/php-jwt. Full list: `fitwear_api/composer.json`. Every outside service sits behind an interface: `SmsProvider`, `PaymentGateway`, `PushSender`, Places, and the Scout engine.

## 5. Network resilience (app)
Order per request: offline check, circuit breaker, single-flight (identical GETs share one request), concurrency limiter, then Dio (locale, auth with one shared refresh on 401, retry, redacted debug log).

| Setting | Value | Where |
|---|---|---|
| Timeouts | connect 10 s, send 20 s, receive 20 s | `NetworkConfig` |
| Retries | 3, backoff 300 ms to 600 ms to 1.2 s (+ jitter, max 5 s), idempotent requests only, honours Retry-After up to 10 s | `NetworkConfig` |
| Parallel requests | 5 | `NetworkConfig.maxConcurrentRequests` |
| Circuit breaker | opens after 5 server failures, 30 s cooldown | `NetworkConfig` |
| Debounce | search 300 ms, filter count 350 ms, map 400 ms | ViewModel constructors |
| Realtime | lazy subscribe, reconnect 1 s to 30 s, chat polls every 15 s while offline | `realtime_client.dart`, `ChatViewModel` |
| Idempotency keys | create listing, register, open deal, payout, address | repositories and ViewModels |

## 6. Pagination
Every list uses cursor pagination with `PagedListViewModel<T>`, which provides double-fetch guards, stale-page protection after a refresh, de-duplication by id, an inline load-more retry and a quiet live reload. To add a paged screen:
```dart
class MyThingsViewModel extends PagedListViewModel<Thing> {
  MyThingsViewModel(this._repo);
  final ThingsRepository _repo;

  @override
  Future<Result<CursorPage<Thing>>> fetchPage(String? cursor, CancelToken token) =>
      _repo.list(cursor, cancelToken: token);

  @override
  Object idOf(Thing item) => item.id;
}
// View: BlocBuilder<MyThingsViewModel, PagedState<Thing>> + PagedItemGrid or a ListView.builder
```
On the server, discovery uses keyset cursors over any sort (base64 `{v,id}`); other lists use `cursorPaginate()` capped at 50 per page.

## 7. Security summary
- **Accounts and sessions:** Sanctum access tokens (60 min) plus rotating refresh tokens with reuse detection. OTPs stored as an HMAC and throttled. Suspending or banning a member revokes every session.
- **App storage:** tokens live in secure storage only. Logs redact tokens and personal data. Release builds are obfuscated.
- **Server-side rules:** deal, payment and payout states are enforced by locked transactions on the server; the app only asks for transitions. Every list is scoped to its owner (no IDOR).
- **Money:** gateway webhooks are signature-verified and idempotent, with amount checks. The ledger is balanced and idempotent and reconciled daily. Payout destinations are encrypted and only the last 4 digits are shown.
- **Privacy:** the public location is offset 300 to 500 m and distances are rounded to 0.5 km. Phone numbers and links in chat stay hidden until a deal is accepted. Photo EXIF data is stripped.
- **Abuse and safety:** rate limits on auth, search, offers, messages, reports and payouts. Reports, blocks, moderation holds, and an audited admin with role separation.

## 8. Remaining risks and limits
- **Not yet run end to end against real providers.** Paymob (built from its documentation and Postman collections), FCM, SMS, Google sign-in and Maps all need your accounts and a staging run.
- **Push notifications on the device** need the Firebase packages and config files. The server side and the in-app notification centre work now.
- **Fawry** (cash payment codes) isn't implemented. Add it as another `PaymentGateway` when you have a merchant account.
- **iOS Arabic permission strings** must be added in Xcode (see the release checklist).
- **Invoice PDFs are in English**, because dompdf can't shape Arabic text.
- **Gateway settlement reconciliation** needs Paymob's settlement export. The internal ledger checks run daily.
- **Legal texts and VAT treatment** are drafts until a lawyer and an accountant review them.
- **Search** runs on MySQL until Meilisearch is switched on, which is fine for a launch-sized catalogue.

## 9. Roadmap
- **1 month:** staging run with all real providers, Firebase push on the device, Arabic iOS permission strings, store submission, crash reporting (Sentry) through the existing adapter.
- **3 months:** Fawry gateway, boosts (featured listings) on the existing ledger, safe meeting-point suggestions, device integration tests in CI.
- **6 months:** local brand shop plans (subscriptions), price-drop alerts on favourites, image similarity for duplicate detection.
- **12 months:** shipping partner integration with labels and tracking, ID verification, more cities and currencies.

## 10. Maintaining it yourself
- [ ] Monthly routine in `MAINTENANCE.md` (outdated packages one at a time, audit, backups, reconciliation).
- [ ] Before every commit: format, analyze and test both projects (CI checks them too).
- [ ] New feature: follow `fitwear_app/HOW_TO_ADD_A_FEATURE.md`.
- [ ] Before every release: `RELEASE_CHECKLIST.md`.
- [ ] Never edit ledger rows or deal states by hand. Use the admin panel actions, which are audited.
