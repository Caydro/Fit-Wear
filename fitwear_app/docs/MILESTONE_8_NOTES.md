# Milestone 8: admin panel and safety

## Assumptions
- The admin panel is Filament 5 at `/admin` on the API host. Staff sign in with email and password. Roles:
  - Moderators handle members, items and reports.
  - Admins also see money (disputes, payouts, payments), fees, settings and the audit log.
  - Members can't open the panel.
- Staff never edit rows directly. Every action goes through `AdminActions`, which checks the role and writes the audit log (who, what, when, before and after, IP). Screens are read-only lists with actions.
- Suspending or banning a member signs them out everywhere at once.
- Moderation:
  - Accounts younger than 7 days have each new listing checked for banned words (configurable, English and Arabic) and for photos already used by another member (matched by the hash of the original upload).
  - A hit holds the listing as "pending review", and the owner sees why.
  - An item reported by 3 different members is hidden until a moderator decides.
- Reports cover items, members and messages; a message can only be reported from a chat you are in. Repeat reports by the same member count once.
- Reconciliation runs daily (`ledger:reconcile`, 03:00) and can be run from the panel. It checks:
  - the trial balance
  - escrow against held payments
  - payouts in transit against open payouts
  - negative wallets
  - payments marked paid with no ledger capture

  Comparing with the gateway's settlement files needs Paymob's settlement export for your merchant account. Add it when you have access.
- Financial reports: a 30-day dashboard (GMV, revenue, VAT, held funds, payouts waiting, disputes, refunds) and a CSV export for any date range.

## Built
API:
- Roles and panel access, and the audit log.
- Reports API with auto-hide, publish-time moderation, reconciliation, financial reports, and the `staff:create` command.
- Filament resources: Users (status, role), Items (approve, hide), Reports (resolve), Disputes (refund, release or split), Payouts (approve, mark sent, reject), Payments, Audit log.
- "Fees and reports" page: change a fee (new version), payments switch, CSV export, reconcile now.
- 166 tests.

App:
- Report buttons on items, member profiles and chats, with reasons and details.
- Blocked members list with unblock.
- Owners see when a listing is under review or hidden, and why.

## To configure
- Create the first admin: `php artisan staff:create you@example.com "Your Name" --role=admin`. It prints a one-time password; change it after signing in.
- Run `php artisan filament:assets` on deploy (Composer runs it after install).
- Banned words: `FITWEAR_BANNED_WORDS` (comma-separated). Thresholds: `FITWEAR_MODERATION_NEW_ACCOUNT_DAYS`, `FITWEAR_AUTO_HIDE_REPORTS`.
