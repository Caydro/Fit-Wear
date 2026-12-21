# Milestone 3: auth and profile

## Assumptions
- Guests can browse the app; signing in is required only for member actions (profile, listing, chat, offers).
- First launch: language, three intro pages, location explainer, then the system prompt; refusing leads to a city list.
- Members must give a name and accept the current terms and privacy policy before using member pages. Acceptance is stored per document version.
- Password reset uses a 6-digit emailed code (no web link), and signs out every other device.
- "My sizes" stores size values per audience (the same M can be saved for women and men).
- Legal texts (v1, Arabic and English) are starting drafts and must be reviewed by a lawyer before launch.

## Built
API: profile, photo (re-encoded to strip EXIF/GPS), sizes, saved places (with nearest city), consents and legal documents, phone verification for existing accounts, Google/Apple ID-token sign-in (signature, audience, issuer, expiry and Apple nonce checked), password reset, account deletion (personal data erased, sessions revoked) and data export (signed link), Places proxy with circuit breaker and city fallback.

App: onboarding (S03-S06), sign-in hub, phone and code, email sign-in/up, password reset, complete profile (S07-S11), legal pages (S12), location picker (S21), profile tab for guests and members (S44), edit profile, my sizes, saved places (S45), settings (S46), verify phone (S49), delete account and data export (S50).

## Not verified here
- Not run on a phone or emulator (none installed). iOS untested (needs a Mac).
- Google sign-in, Apple sign-in, Google Maps and Google Places need real keys and were tested only with fakes.
- iOS permission texts are English only; Arabic versions need Xcode (milestone 9).
