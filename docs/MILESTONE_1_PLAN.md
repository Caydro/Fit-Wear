# FitWear: Milestone 1 Plan

Date: 2026-12-21. Status: **draft, waiting for your OK**. This milestone adds no code.

---

## 0. What I found and the decisions that follow

| Item | Found | Decision |
|---|---|---|
| Flutter project | `E:\Main Things\fit_wear`, default template, Flutter 3.50.1, Dart 3.14.0, app id `com.example.fit_wear` | Build here (prompt said `fitwear_app/`; see Q1) |
| Material | `material_ui` 1.14.0 imported in `main.dart` | Keep it. It is the official Material library, now shipped as a separate package from the Flutter framework (I checked its README in the pub cache). All widgets import `package:material_ui/material_ui.dart`. **Risk:** each third-party UI package must work with Flutter 3.50 + `material_ui`; I check each one when installing in milestone 2. |
| Laravel project | `C:\laragon\www\fitWear_apix`, fresh skeleton, Laravel **13.17**, PHP 8.3.30, PHPUnit 12, Pint, SQLite in `.env`, no `APP_KEY` yet | Build here; switch to MySQL 8.4 from Laragon |
| Laravel `CLAUDE.md` | Asks to install `laravel/boost` (dev) before making changes | I recommend it (official Laravel AI guidelines + MCP). Needs your OK (Q12) |
| Laragon tools | MySQL 5.7 to 9.6 (I'll use **8.4 LTS**), PostgreSQL, Redis **5.0.14** (old Windows port), Mailpit, ngrok | MySQL 8.4 is enough for spatial search. Redis 5 is fine for cache, locks and queues in development |
| Git | Neither project is a git repository | Needed for the "commit after each milestone" rule and CI (Q2) |
| Machine | Windows 11 | **iOS can't be built or run on Windows.** iOS checks need a Mac or a macOS CI runner (Q3) |
| Attachments | Logo received (1024 px JPG, words included, cream background, no transparency). `design_reference.png` **not received** | Q4, Q5 |

### Where my skill overrides the prompt (you asked me to tell you)

1. **Folder layout inside a feature.** The prompt says `data / domain / presentation`. My skill (CaydroSkills) requires MVVM: `data/{services,models,repositories}`, `domain/{models,repositories,use_cases}`, `ui/{view_models,views,widgets}`. Same idea, different names. One ViewModel per screen, written as a Cubit. **I'll follow the skill.**
2. **Response envelope.** Prompt: JSON:API style `data / meta / errors`. Skill: `{ success, message, data, meta }` and `{ success, message, errors }` on failure. The skill's format includes everything the prompt's does. **I'll follow the skill.**
3. **Result type.** I'll use a small in-house `sealed class Result<T>` instead of adding `fpdart` (one dependency fewer).
4. **Trivial packages written in-house** (skill rule: under ~50 lines, write it ourselves): shimmer skeleton, OTP input, image zoom (Flutter's built-in `InteractiveViewer`), debouncer, single-flight, circuit breaker.
5. **Reverse geocoding goes through the backend** (`/places/reverse-geocode`) like Places autocomplete, so the `geocoding` Flutter package is dropped.
6. Everything else in the prompt matches the skill (Cubit + global BlocObserver, get_it + injectable, dio, go_router, freezed, cursor pagination, Sanctum, FormRequests, Resources, Policies).

---

## 1. Visual direction (from `/creative` and `/design`)

Design maturity: **L0 (greenfield)**. There's no DESIGN.md or design system yet, so every value below is **provisional**. In milestone 2 I'll write `docs/DESIGN.md` and the Flutter theme tokens from the options you pick.

### 1.1 Palette measured from your logo

I averaged the pixels of each colour group in the logo (about 4,000 to 43,000 pixels per group), so these are exact, not estimates:

| Role | Logo (measured) | Prompt said | Use |
|---|---|---|---|
| Crimson (brand) | `#C22A44` | `#C8283F` | Primary actions, active states |
| Wine (deep) | `#8B1B31` | `#8E1B30` | Secondary, price/badge emphasis, dark splash |
| Rose (highlight) | `#E96D7D` | (not listed) | Decorative only: illustrations, the arrow tip in the loader |
| Ink (text) | `#310D14` | `#3A0D16` | Text on light surfaces |
| Cream (background) | `#F8F7F3` | `#F8F5F0` | Light surface |

**I'll use the measured values.** Tell me if you have official brand hex codes (Q6).

Provisional Material 3 roles, contrast checked (WCAG AA = 4.5 for text, 3.0 for UI parts):

| Pair | Ratio | Result |
|---|---|---|
| White on crimson `#C22A44` (button text) | 5.66 | Pass |
| Crimson on cream (links, active tab) | 5.28 | Pass |
| Wine on cream | 8.52 | Pass |
| Ink on cream (body text) | 16.35 | Pass |
| Muted text `#6B5A5D` on cream | 6.04 | Pass |
| Rose `#E96D7D` on cream | **2.82** | **Fail**: decoration only, never text or an essential icon |
| Dark: primary `#FFB2BA` on surface `#1A1113` | 10.88 | Pass |
| Dark: text `#F1DEE0` on `#1A1113` | 14.35 | Pass |
| Dark: on-primary `#5C0F20` on `#FFB2BA` | 7.98 | Pass |
| Dark: muted `#B5A2A5` on `#1A1113` | 7.65 | Pass |

- **Dark theme:** wine-black surfaces (`#1A1113`), a light crimson primary (`#FFB2BA`), and wine (`#8B1B31`) as the primary container.
- **Error colour problem:** the standard Material red is very close to our brand crimson, so users could read a primary button as an error. **Rule:** errors always show an icon and a text label, never colour alone. Success is green and warning is amber, both checked for colour blindness.
- **Contrast test:** milestone 2 adds a unit test that fails if any theme text/background pair drops below AA.

### 1.2 Direction variants

| Variant | Theme statement | Key traits | Best for |
|---|---|---|---|
| Safe | Clean, trustworthy marketplace | Sans-serif only, flat cards, crimson used sparingly | Fastest to build; looks like a generic marketplace |
| **Balanced (recommended)** | Warm, considered wardrobe exchange | Serif display headings + clean sans body, cream surfaces, 20-24 px card radius, soft warm shadows, pill chips, 4:5 photos | Matches your brief and the "premium watch app" feel you described |
| Bold | Editorial fashion magazine | Big Didone headlines, full-bleed photos, wine colour blocks | Strong brand, but busier and weaker for long, dense filter screens |

### 1.3 Font options (all free OFL fonts, **bundled in the app**, so they work offline and aren't downloaded at runtime)

| Option | Headings (Latin / Arabic) | Body (Latin / Arabic) | Notes |
|---|---|---|---|
| **A (recommended)** | Fraunces / Amiri | Manrope / IBM Plex Sans Arabic | Soft serif that holds up in dark mode; Amiri matches classic Arabic calligraphy |
| B | Playfair Display / Noto Naskh Arabic | Inter / Cairo | More "fashion" contrast, but Playfair's hairlines break below ~20 px and in dark mode, so headings only |
| C | IBM Plex Sans / IBM Plex Sans Arabic (one family) | Same | Smallest app size, most consistent, least elegant |

The serif is used only at 20 px and up. Body text uses a 1.2 type scale from a 16 px base, with tighter letter spacing on large display text.

### 1.4 Spacing, shape, motion (provisional tokens, in a `ThemeExtension`)

- Spacing on a 4/8 grid: 4, 8, 12, 16, 24, 32, 48.
- Radius: chip 999 (pill), input 14, card 20, sheet 28.
- Shadows: two warm (wine-tinted) soft elevations. No grey Material default shadows on cream.
- Motion: 150-300 ms, standard easing. The loader turns once every 1.2 s. When the system's reduce-motion setting is on, all of this becomes a simple fade.
- Tap targets: at least 48x48 dp. Text scales to 200% without breaking (tested with widget tests at `textScaler: 2.0`).

---

## 2. Screen list

Each screen is one View + one ViewModel and handles **loading, empty, error, offline**. Paid flows also handle a **service-unavailable** state (when the circuit breaker is open). M = milestone.

| # | Screen | Feature | M |
|---|---|---|---|
| S01 | Animated intro / loading (restores session, loads `/config`) | onboarding | 2 |
| S02 | Force-update / maintenance | onboarding | 2 |
| S03 | Onboarding carousel (3 pages: list, exchange, stay safe) | onboarding | 3 |
| S04 | Language pick (first launch) | onboarding | 3 |
| S05 | Location permission explainer | onboarding | 3 |
| S06 | City picker (fallback when location is refused) | onboarding | 3 |
| S07 | Sign-in hub (phone, email, Google, Apple) | auth | 3 |
| S08 | Phone entry | auth | 3 |
| S09 | OTP verify | auth | 3 |
| S10 | Email sign-in / sign-up / forgot password | auth | 3 |
| S11 | Complete profile (name, photo, accept terms) | auth | 3 |
| S12 | Legal viewer (terms, privacy, prohibited items) | settings | 3 |
| S13 | Home feed (nearby, new, for my sizes) | home | 5 |
| S14 | Search (recent, suggestions, results) | search | 5 |
| S15 | Filters bottom sheet (live count) | search | 5 |
| S16 | Sort sheet | search | 5 |
| S17 | Map view (clusters, "search this area") | search | 5 |
| S18 | Saved searches list / create | search | 5 |
| S19 | Add/edit item wizard: Photos, Details, Size, Deal & price, Location, Review | listing | 4 |
| S20 | Size guide sheet | listing | 4 |
| S21 | Location picker (map pin, current location, Places search) | profile/core | 3 |
| S22 | Item details | item_details | 4 |
| S23 | Photo gallery (fullscreen zoom) | item_details | 4 |
| S24 | Public profile (user or local-brand shop) | profile | 4 |
| S25 | My listings (tabs by status) | listing | 4 |
| S26 | Favourites | favorites | 5 |
| S27 | Make offer / Buy sheet | deals | 6 |
| S28 | Propose exchange (pick my items, top-up, message) | deals | 6 |
| S29 | Counter-offer | deals | 6 |
| S30 | Deals hub (Offers sent, Offers received, Active, Completed) | deals | 6 |
| S31 | Deal details (timeline, actions, meet-up or shipping) | deals | 6 |
| S32 | Safe meeting points (map) | deals | 6 |
| S33 | Safety tips (before first meet-up) | deals | 6 |
| S34 | Conversations list | chat | 6 |
| S35 | Chat thread (offer cards, photos, typing, read receipts) | chat | 6 |
| S36 | Rate & review | reviews | 6 |
| S37 | Notification centre | notifications | 6 |
| S38 | Checkout handoff (hosted page) + payment result | wallet | 7 |
| S39 | Wallet (available, held, history) | wallet | 7 |
| S40 | Payout request + payout methods | wallet | 7 |
| S41 | Invoices / receipts | wallet | 7 |
| S42 | Open dispute + evidence | deals | 7 |
| S43 | Boost listing | wallet | 7 |
| S44 | Profile tab (my account hub) | profile | 3 |
| S45 | Edit profile, My sizes, Saved places | profile | 3 |
| S46 | Settings (language, theme, notifications) | settings | 3 |
| S47 | Blocked users | safety | 8 |
| S48 | Report sheet (item, user, message) | safety | 8 |
| S49 | Phone/ID verification | profile | 3 (phone) / 8 (ID) |
| S50 | Delete account + data export | profile | 3 |
| S51 | Local brand: open shop / edit shop / plan | shops | 8 |

Bottom tabs: a `StatefulShellRoute` with Home, Search & Map, **Add** (central button that opens S19), Deals, Profile.

### Main flows

```mermaid
flowchart LR
  A[S01 Intro] -->|no session| B[S03 Onboarding] --> C[S05 Location] --> D[S07 Sign-in] --> E[S09 OTP] --> F[S11 Complete profile] --> H[S13 Home]
  A -->|session| H
  H --> I[S22 Item] -->|Buy / Offer| J[S27] --> K[S31 Deal]
  I -->|Propose exchange| L[S28] --> K
  K --> M[S35 Chat]
  K -->|paid sale| N[S38 Checkout] --> K
  K -->|both confirm| O[S36 Review]
```

---

## 3. Database (MySQL 8.4)

Conventions: `bigint` ids. Public ids are ULIDs, so URLs and deep links can't be enumerated. Money is stored as `*_minor` integers (piastres) plus a `currency` char(3). Timestamps are UTC. Statuses are PHP backed enums. Every foreign key is indexed.

### 3.1 Tables (refined from your list; **[new]** = added by me)

**Identity and profile**
- `users` (ulid, name, email unique null, phone_e164 unique null, password null, phone_verified_at, id_verified_at, locale, status [active/warned/suspended/banned], last_seen_at, soft deletes)
- `social_accounts` **[new]** (user, provider google/apple, provider_user_id unique per provider)
- `refresh_tokens` **[new]** (user, device, token_hash, expires_at, revoked_at, replaced_by): Sanctum has no refresh token, so I add rotation with reuse detection. If an old token is reused, every token of that device is revoked.
- `otp_challenges` **[new]** (phone, code_hash, purpose, attempts, expires_at, ip)
- `user_profiles` (user, avatar, bio, city_id, response_time_minutes cache, rating_avg, rating_count, completed_deals_count)
- `user_sizes` (user, audience, category_group, size_system_id, size_value_id)
- `addresses` (user, label, lat, lng, city_id, area, is_default). Private: only the owner can see these.
- `devices` (user, platform, fcm_token unique, app_version, last_used_at)
- `blocks` (blocker, blocked, unique pair)
- `legal_documents` **[new]** (slug, locale, version, body, published_at) and `user_consents` **[new]** (user, document version, accepted_at, ip)
- `cities` **[new]** (name_en, name_ar, governorate, lat, lng): for the "pick your city" fallback and the "same city" filter

**Catalog (all editable in admin)**
- `categories` (parent_id, slug, name_en, name_ar, audiences json, is_active, sort)
- `category_size_system` (pivot: which size systems apply to a category)
- `size_systems` (code letter/eu_numeric/waist_length/shoe_eu/kids_age), `size_values` (system, value, sort, conversions json for UK/US)
- `materials`, `colors` (hex, names), `brands` (name, is_local, shop_id null, is_approved)
- `tags` **[new]** (season/style tags: summer, winter, modest wear, etc.)
- `shops` (owner user, name, logo, bio, plan, is_verified)

**Items**
- `items` (ulid, user, shop null, category, brand null, brand_other, title, description, audience, condition, deal_type, price_minor null, currency, negotiable, allow_cash_meetup, status, **exact_lat/exact_lng (private)**, **public_point POINT SRID 4326 with SPATIAL INDEX** (exact point moved ~300-500 m at random, once), city_id, area, delivery_meetup, delivery_shipping, shipping_paid_by, size_system_id, size_value_id, views_count, favorites_count, popularity_score, boosted_until, published_at, moderation_state, soft deletes)
  - Indexes: (status, category_id), (status, price_minor), (status, published_at), (status, popularity_score), city_id, user_id
- `item_materials`, `item_colors`, `item_tags`, `item_measurements` (chest/waist/length/sleeve/inseam/foot in mm)
- `item_wanted` (item, free text) + `item_wanted_categories`, `item_wanted_sizes`
- `media` (Spatie Media Library; photos and evidence, with EXIF removed)
- `favorites` (user, item, unique), `saved_searches` (user, name, filters json, alert_enabled, last_notified_at), `item_views` (item, user or device hash, day; unique, so one view per person per day)

**Deals**
- `offers` (ulid, type purchase/exchange, item (target), buyer, seller, amount_minor, top_up_minor, top_up_payer, message, status, parent_offer_id (counter chain), expires_at)
- `offer_items` (offer, item): the items offered in an exchange
- `deals` (ulid, offer, type, buyer, seller, status, fulfilment meetup/shipping, **fee snapshot json** (rates applied at acceptance, so later fee changes never rewrite old deals), totals in minor units, auto_confirm_at)
- `deal_status_history` (deal, from, to, actor, reason, at)
- `deal_confirmations` **[new]** (deal, user, confirmed_at)
- `shipments` (deal, carrier, tracking, shipped_at, delivered_at), `meetups` **[new]** (deal, meeting_point_id or custom area, scheduled_at)
- `meeting_points` **[new]** (name, city, lat, lng, type mall/station, active): curated by admins, used for "safe public meeting points"

**Chat, notifications, trust**
- `conversations` (item, buyer, seller, last_message_at, buyer_last_read_id, seller_last_read_id; unique (item, buyer))
- `messages` (conversation, sender, type text/photo/offer/system, body, offer_id null, masked bool)
- `notifications` (Laravel's database notifications table)
- `reviews` (deal, reviewer, reviewee, stars 1-5, body; unique (deal, reviewer))
- `reports` (reporter, reportable polymorphic item/user/message, reason, details, status, handled_by)
- `disputes` (deal, opened_by, reason, status, resolution, resolved_by) + evidence through `media`
- `user_sanctions` **[new]** (user, type warn/suspend/ban, until, reason, admin)
- `moderation_reviews` **[new]** (item, rule hits json, decision, admin)

**Money (double-entry)**
- `accounts` (owner polymorphic null, type, currency). Types: `user_wallet`, `escrow`, `gateway_clearing`, `revenue_commission`, `revenue_protection_fee`, `revenue_boost`, `revenue_subscription`, `revenue_exchange_fee`, `vat_payable`, `payouts_in_transit`, `gateway_fee_expense`
- `ledger_transactions` (ulid, type, **idempotency_key unique**, reference polymorphic, description, occurred_at)
- `ledger_entries` (transaction, account, direction debit/credit, amount_minor > 0, currency). The service rejects any transaction whose debits and credits don't balance, and a test checks this.
- `account_balances` **[new]** (account, available_minor, held_minor): a cache updated in the same database transaction. It can always be rebuilt from `ledger_entries`; a nightly job checks they match.
- `payments` (deal/boost/subscription, gateway, gateway_txn_id unique, amount_minor, status), `webhook_events` **[new]** (gateway, event_id unique, payload, signature_valid, processed_at)
- `payout_methods` **[new]** (user, type bank/mobile_wallet, masked details, details encrypted), `payouts` (user, method, amount_minor, fee_minor, status, approved_by)
- `refunds` (payment, amount_minor, reason, gateway_ref, status)
- `invoices` (number **sequential per series, no gaps**, type, user, lines json, subtotal/vat/total minor, pdf path) + `invoice_sequences` **[new]** (series, next_number, row-locked when issuing)
- `fee_settings` (key, value, **effective_from**, created_by): versioned rather than edited in place
- `boosts` (item, days, starts_at, ends_at, payment), `subscriptions` (shop, plan, period, status, payment)
- `reconciliation_runs` + `reconciliation_differences` **[new]**
- `audit_logs` (actor, action, subject, before json, after json, ip, at)

**Platform**
- `app_settings` / `feature_flags` **[new]**, `banners` **[new]**, `idempotency_keys` **[new]** (key, user, request hash, response, locked_until)

### 3.2 ERD (core relations)

```mermaid
erDiagram
  USERS ||--o| USER_PROFILES : has
  USERS ||--o{ ADDRESSES : saves
  USERS ||--o{ ITEMS : lists
  USERS ||--o| SHOPS : owns
  SHOPS ||--o{ ITEMS : sells
  CATEGORIES ||--o{ CATEGORIES : parent
  CATEGORIES ||--o{ ITEMS : classifies
  BRANDS ||--o{ ITEMS : brands
  SIZE_SYSTEMS ||--o{ SIZE_VALUES : defines
  ITEMS }o--|| SIZE_VALUES : sized
  ITEMS ||--o{ FAVORITES : liked
  ITEMS ||--o{ OFFERS : receives
  OFFERS ||--o{ OFFER_ITEMS : includes
  OFFERS ||--o{ OFFERS : counters
  OFFERS ||--o| DEALS : becomes
  DEALS ||--o{ DEAL_STATUS_HISTORY : logs
  DEALS ||--o{ REVIEWS : rated
  DEALS ||--o| DISPUTES : may_have
  DEALS ||--o{ PAYMENTS : paid_by
  ITEMS ||--o{ CONVERSATIONS : about
  CONVERSATIONS ||--o{ MESSAGES : contains
  ACCOUNTS ||--o{ LEDGER_ENTRIES : posts
  LEDGER_TRANSACTIONS ||--|{ LEDGER_ENTRIES : balances
  PAYMENTS ||--o{ REFUNDS : reversed_by
  USERS ||--o{ PAYOUTS : withdraws
```

### 3.3 State machines (server only; the app only displays them)

```mermaid
stateDiagram-v2
  [*] --> draft
  draft --> active : publish (or held for review)
  draft --> pending_review
  pending_review --> active
  active --> paused
  paused --> active
  active --> reserved : deal accepted
  reserved --> active : deal cancelled
  reserved --> sold
  reserved --> exchanged
  reserved --> given_away
  active --> hidden : moderator
  hidden --> active
```

```mermaid
stateDiagram-v2
  [*] --> pending
  pending --> countered
  countered --> pending : new counter
  pending --> accepted
  countered --> accepted
  pending --> declined
  pending --> expired : 48 h
  pending --> cancelled
  accepted --> paid : sale, webhook
  accepted --> meetup_scheduled : exchange or cash
  paid --> shipped
  paid --> meetup_scheduled
  shipped --> delivered
  meetup_scheduled --> delivered
  delivered --> completed : both confirm / 72 h auto
  accepted --> cancelled
  paid --> disputed
  delivered --> disputed
  disputed --> resolved
```

Each transition is a single Action class that checks the current state and permissions, locks the row (`lockForUpdate`), writes the history row, writes any ledger entries, and fires events, all inside one database transaction.

### 3.4 Worked accounting example (to check the ledger design; the rates are examples only)

A sale at 500.00 EGP. Buyer protection 5% + 5.00, commission 10% (minimum 10.00), VAT 14% on platform fees.

1. **Webhook confirms the payment of 534.20:** Dr `gateway_clearing` 534.20 / Cr `escrow` 534.20
2. **Buyer confirms receipt (release):** Dr `escrow` 534.20 / Cr seller `user_wallet` 443.00, Cr `revenue_commission` 50.00, Cr `vat_payable` 7.00 (14% of the commission), Cr `revenue_protection_fee` 30.00, Cr `vat_payable` 4.20 (14% of the protection fee)
3. **Gateway settlement, net of its fee:** Dr `cash/bank` (via reconciliation) + Dr `gateway_fee_expense` / Cr `gateway_clearing`
4. **Refund before release:** the reverse of entry 1 for the refunded amount, plus a `refunds` row.

Fees stay in escrow until release, so a cancelled deal refunds everything without "un-earning" revenue. **Who pays VAT and how it's split must be confirmed by your accountant (Q10).**

---

## 4. API (`/api/v1`, Sanctum bearer, `Accept-Language: ar|en`)

**[new]** marks endpoints I added to make the prompt's flows work.

| Area | Endpoints |
|---|---|
| Auth | `POST /auth/otp/send`, `POST /auth/otp/verify`, `POST /auth/register` [new], `POST /auth/login` [new], `POST /auth/password/forgot` [new], `POST /auth/password/reset` [new], `POST /auth/social` (Google/Apple ID token, checked on the server against the provider's public keys), `POST /auth/refresh` [new], `POST /auth/logout`, `POST /auth/logout-all` [new], `POST /me/phone` + `POST /me/phone/verify` [new] (add a phone to an email/social account) |
| Me | `GET/PUT /me`, `DELETE /me`, `POST /me/export` [new], `GET/PUT /me/sizes`, `GET/POST/PUT/DELETE /me/addresses`, `POST /me/consents` [new], `POST/DELETE /me/devices` [new], `GET /me/blocks` [new] |
| Lookups | `GET /config`, `GET /categories`, `GET /materials`, `GET /colors` [new], `GET /tags` [new], `GET /brands?search=`, `GET /size-systems`, `GET /cities` [new], `GET /legal/{slug}` [new] |
| Items | `GET /items` (filters, `lat`, `lng`, `radius_km`, `city_id`, `sort`, `cursor`), `GET /items/count` [new] (live count for the filter sheet), `GET /items/map?bbox=`, `GET /items/{id}`, `GET /items/{id}/similar`, `POST /items` (creates a draft), `PUT /items/{id}`, `POST /items/{id}/media`, `DELETE /items/{id}/media/{media}` [new], `PUT /items/{id}/media/order` [new], `PATCH /items/{id}/status`, `DELETE /items/{id}`, `GET /me/items?status=` [new], `GET /fees/preview?price=` [new] (the "you will receive X" figure, calculated on the server) |
| Search | `GET /search/suggestions?q=` [new], `GET/POST/DELETE /me/saved-searches` |
| Favourites | `POST/DELETE /items/{id}/favorite`, `GET /me/favorites` |
| Users and shops | `GET /users/{id}`, `GET /users/{id}/items` [new], `GET /users/{id}/reviews`, `POST/DELETE /users/{id}/block`, `GET /shops/{id}` [new], `POST/PUT /me/shop` [new] |
| Offers and deals | `POST /offers`, `GET /offers/{id}` [new], `POST /offers/{id}/accept\|decline\|counter\|cancel`, `GET /me/deals?role=&state=`, `GET /deals/{id}`, `POST /deals/{id}/meetup` [new], `POST /deals/{id}/ship` [new], `POST /deals/{id}/confirm-received`, `POST /deals/{id}/cancel` [new], `POST /deals/{id}/dispute`, `POST /disputes/{id}/evidence` [new], `GET /deals/{id}/meeting-points` [new], `POST /deals/{id}/review` |
| Chat | `GET /conversations`, `POST /conversations` [new] (start or get one for an item), `GET /conversations/{id}/messages`, `POST /conversations/{id}/messages`, `POST /conversations/{id}/read` [new], `POST /broadcasting/auth` (Reverb private channels) |
| Notifications | `GET /me/notifications` [new], `POST /me/notifications/read` [new] |
| Money | `POST /deals/{id}/checkout`, `POST /items/{id}/boost` [new], `POST /webhooks/{gateway}` (signature-verified, idempotent), `GET /me/wallet`, `GET /me/wallet/transactions`, `GET/POST/DELETE /me/payout-methods` [new], `POST /me/payouts`, `GET /me/invoices` [new], `GET /invoices/{id}/pdf` [new] (signed URL that expires) |
| Safety | `POST /reports` |
| Places | `GET /places/autocomplete`, `GET /places/reverse-geocode` |

**Rate limits** (per user; per IP for guests), each returning `429` with `Retry-After`:
- OTP send: 3 per 10 min per phone, 10 per hour per IP
- Login: 5 per min
- Offers: 20 per hour
- Messages: 30 per min
- Search and count: 60 per min
- Listings: new accounts (under 7 days old) 5 per day, then 30
- `Idempotency-Key` required on `POST /offers`, `/checkout`, `/payouts`, `/boost` and `/items`

### Search and "nearby": how it actually works

- **No text query:** MySQL. A bounding box prefilter uses the spatial index, then `ST_Distance_Sphere` on `public_point`. Keyset (cursor) pagination on (sort value, id), 20 per page.
- **With a text query:** Meilisearch (typo tolerance, Arabic + English) with its built-in geo filters. The same filters run there, and the response has the same envelope with an opaque `next_cursor`.
- **Privacy, which matters more than it looks:** distance is calculated from the *offset* point, never the exact one, and rounded (shown as "< 1 km", "1.5 km", and so on). If we returned exact distances, anyone could work out a seller's home by searching from three places (trilateration). The exact point is only used for meeting-point suggestions after a deal is accepted, and is never returned.

---

## 5. Folder structures

### Flutter (`E:\Main Things\fit_wear`): MVVM, feature-first

```
lib/
  main_dev.dart  main_staging.dart  main_prod.dart
  app.dart  bootstrap.dart
  core/
    config/      (flavors, env, constants, AppConfig from /config)
    di/          (get_it + injectable)
    network/     (api_client.dart, interceptors/, resilience/)
    error/       (Failure sealed classes, Result<T>, error mapper)
    observers/   (app_bloc_observer.dart)
    pagination/  (CursorPage<T>, paginated ViewModel base)
    router/      (go_router, typed routes, guards, deep links)
    theme/       (color schemes, text theme, FitWearTokens ThemeExtension)
    l10n/        (arb/app_en.arb, arb/app_ar.arb)
    storage/     (secure storage, prefs, Drift database)
    realtime/    (Pusher-protocol client adapter for Reverb)
    services/    (adapters: crash, analytics, push, location, image compressor)
    widgets/     (AppButton, AppTextField, FwLoader, Skeleton, EmptyView, ErrorView, OfflineBanner, ItemCard, ...)
  features/
    onboarding auth profile catalog home search listing item_details favorites
    deals chat reviews notifications wallet safety settings shops
      each: data/{services,models,repositories}  domain/{models,repositories,use_cases}  ui/{view_models,views,widgets}
assets/ (fonts/, brand/, illustrations/)
test/ integration_test/
```

### Laravel (`C:\laragon\www\fitWear_apix`)

```
app/
  Http/Controllers/Api/V1/   Requests/   Resources/   Middleware/ (Idempotency, SecurityHeaders, SetLocale)
  Models/  Enums/  Policies/  Services/  Actions/ (deal and item transitions, one per verb)
  Ledger/ (LedgerService, AccountType, FeeCalculator)
  Support/
    Payments/ (PaymentGateway interface, PaymobGateway, FawryGateway, FakeGateway)
    Sms/      (SmsProvider interface, LogSms for dev, the real provider later)
    Places/   (GooglePlacesClient with timeouts and a circuit breaker)
    Push/     (FcmSender adapter)
  Events/ Listeners/ Jobs/ Notifications/ Exceptions/
  Filament/ (admin panel, milestone 8)
routes/api.php (v1 group)  routes/channels.php
database/migrations, factories, seeders (categories, sizes, materials, colors, brands, cities, legal, fee defaults)
tests/Feature/Api/V1/..., tests/Unit/Ledger/..., tests/Unit/StateMachines/...
```

---

## 6. Packages (I install nothing without your OK; versions checked on pub.dev / Packagist when installing, one at a time)

**Flutter, runtime:** `flutter_bloc`, `freezed_annotation`, `json_annotation`, `get_it`, `injectable`, `dio`, `go_router`, `flutter_secure_storage`, `shared_preferences`, `drift` (+ `sqlite3_flutter_libs`), `cached_network_image`, `image_picker`, `flutter_image_compress`, `google_maps_flutter`, `geolocator`, `connectivity_plus`, `firebase_core`, `firebase_messaging`, `firebase_crashlytics`, `firebase_analytics`, `flutter_local_notifications`, `google_sign_in`, `sign_in_with_apple`, `share_plus`, `url_launcher`, `uuid`, `intl` + `flutter_localizations` (SDK), and a Pusher-protocol client for Reverb (candidate chosen in milestone 6 after testing against Reverb).

**Flutter, dev:** `build_runner`, `freezed`, `json_serializable`, `injectable_generator`, `go_router_builder`, `drift_dev`, `bloc_test`, `mocktail`, `very_good_analysis` (stricter than the current `flutter_lints`), `flutter_launcher_icons`, `flutter_native_splash`, `integration_test` (SDK).

**Laravel:** `laravel/sanctum` (via `install:api`), `laravel/scout` + `meilisearch/meilisearch-php`, `laravel/reverb`, `laravel/horizon` (production only; see below), `spatie/laravel-medialibrary`, `spatie/laravel-permission`, `filament/filament`, `firebase/php-jwt` (checks Google/Apple ID tokens), `kreait/laravel-firebase` (FCM), `barryvdh/laravel-dompdf` (invoices, with Arabic font support to test), dev: `laravel/boost`, `larastan/larastan`. Each package must support **Laravel 13**; I check that before installing.

**Windows note:** Horizon needs the `pcntl` PHP extension, which doesn't exist on Windows. Locally we run `php artisan queue:work`; Horizon runs on the Linux server.

---

## 7. Build order

Same as your prompt (milestones 2 to 9). Two adjustments:
- **Milestone 2** also writes `docs/DESIGN.md`, `DEPENDENCIES.md`, `HOW_TO_ADD_A_FEATURE.md`, `PROJECT_NOTES.md` (my skill requires them) and the theme contrast test.
- **The 15 s video** (optional in your prompt) needs server-side transcoding (ffmpeg). I suggest moving it after milestone 9 (Q11).

Milestone 2 order: git init, then Flutter flavors, theme + tokens, l10n/RTL, icons + splash, intro animation + loader, DI, ApiClient + resilience layer, router shell, CI. Then Laravel: MySQL switch, Sanctum, envelope + exception handler, rate limiters, idempotency, security headers, `/config`, lookups + seeders, feature tests.

---

## 8. Skills found (`/find-skills`)

- Flutter: the official `flutter/agent-plugins` skills (about 50K installs each) are **already installed** here (dart-flutter plugin).
- Laravel: **Laravel Boost** (official) is the best source. Third-party options like `jeffallan/claude-skills@laravel-specialist` (24.9K installs) add little beyond your own skill.
- Filament: `marcelorodrigo/agent-skills@filament-pro` (1.3K installs, third party). Worth considering only at milestone 8.
- Meilisearch: nothing with enough installs to trust.

---

## 9. Open questions

**Blocking milestone 2**
1. **Folders:** keep `E:\Main Things\fit_wear` (Flutter) and `C:\laragon\www\fitWear_apix` (Laravel) instead of `fitwear_app/` and `fitwear_api/`? Is the `x` in `fitWear_apix` intended?
2. **Git:** may I `git init` both projects? One GitHub repo with two folders (simpler CI) or two repos?
3. **iOS:** do you have a Mac, or should CI build iOS on a GitHub macOS runner? Until then, iOS is "written but not run".
4. **Logo files:** you sent the full logo as a JPG. For the launcher icon, splash and loader I need the **FW mark alone** as a transparent PNG (ideally SVG), plus a one-colour version for Android themed icons. Can you export these, or should I cut the mark out of this image for now (good enough for development, not for the store)?
5. **`design_reference.png`** wasn't attached. Please send it.
6. Official brand hex codes, or use the measured ones (`#C22A44`, `#8B1B31`, `#E96D7D`, `#310D14`, `#F8F7F3`)?
7. Fonts: option **A**, B or C? Direction: **Balanced**?
8. App ids: `app.fitwear` + `.dev` / `.staging` suffixes? Do you own `fitwear.app`? Android App Links and iOS Universal Links need files hosted on that domain.

**Needed later (answer when you can)**
9. Market: Egypt only at launch (EGP, Egyptian cities seeded in Arabic and English)?
10. Starting fees (commission %, minimum fee, protection fee, VAT handling, payout minimum and fee). I'll seed them as admin-editable defaults; your accountant should confirm VAT.
11. Move the 15 s video after milestone 9?
12. Install `laravel/boost` (dev only) as the project's `CLAUDE.md` asks?
13. Service accounts you'll need to create (only you can): Google Cloud (Maps SDK key restricted to the app, Places key for the server), Firebase (3 projects for the 3 flavors), Apple Developer (Sign in with Apple), an SMS provider for OTP (which one?), Paymob and Fawry sandbox accounts, Meilisearch (local install or Docker?).
14. ID verification: manual review by admins at first, or a provider?
