# Milestone 7: money

## Assumptions
- Paying in the app uses escrow. The buyer (or, in an exchange, the side adding the top-up) pays on the provider's hosted checkout, and FitWear holds the money. It is released to the other member's wallet when the buyer confirms receipt, or when the auto-confirm period passes with no dispute. The app never sees card numbers.
- A payment counts as paid only when the provider's signed webhook says so, never from the app's redirect. Webhooks are idempotent (one record per event key), and an amount or currency mismatch is refused and logged.
- Fees come from the versioned fee settings, never from code. Defaults: 10% commission (minimum 10 EGP) on sales, buyer protection of 5% plus 5 EGP on in-app payments, 14% VAT on FitWear's fees, and payouts from 100 EGP with no fee. Exchange top-ups pay no commission. Confirm the VAT treatment with an accountant before launch.
- Double-entry ledger. Each movement (capture, release, refund, payout requested, paid or reversed) is one balanced transaction with an idempotency key. Wallet balances are summed from entries, never edited, and the books' trial balance is zero in every money test.
- Cancelling a paid deal refunds everything (including the protection fee) through the gateway before anything else changes. If the gateway refuses, the deal stays as it was.
- Disputes can be opened on a paid deal before it completes. They freeze cancelling, confirming and auto-confirm until an admin refunds, releases, or splits the money (admin screens come in milestone 8; the decision logic and its tests are here).
- A paid meet-up sale the buyer never confirms completes 7 days after payment; a shipped one 72 hours after shipping.
- A member's first 3 payouts wait for an admin. Later ones are approved at once. The money is sent outside the app (bank transfer or wallet), and an admin marks it paid. The wallet is debited when the payout is requested, so the same balance can't be withdrawn twice; a rejected payout returns it.
- Payout bank and wallet details are encrypted at rest. Only the last 4 digits are ever returned.
- Invoices and receipts are numbered without gaps per year (FW-2026-000001) and served as PDF through short-lived signed links. The PDF is in English because dompdf can't shape Arabic text.
- Paymob is integrated from its official documentation and Postman collections: Intention API, Unified Checkout, SHA-512 HMAC transaction callbacks, and the refund API. Fawry (cash payment codes) can be added as another `PaymentGateway` implementation when you have a Fawry merchant account.

## Built
API:
- `PaymentGateway` interface with Paymob and a fake gateway: a local checkout page for development and tests, refused in production.
- Payments, the webhook endpoint, escrow release, and full or partial refunds.
- Ledger, wallet summary and history.
- Payouts (request, approve, mark paid, reject or fail) and invoices with PDFs.
- Disputes: open, withdraw, and admin resolution (refund, release or split).
- Auto-confirm for paid sales.
- 157 tests.

App:
- "Pay securely" opens the provider checkout in an in-app browser tab and refreshes when you come back. A payment breakdown appears on each deal.
- "Report a problem" (dispute) with reasons, plus withdraw.
- Wallet: available and held balances, history, payouts. Withdraw to a mobile wallet or bank account (IBAN check, one idempotency key per request).
- Receipts and invoices list, opening the PDFs.

## To configure
- Paymob:
  1. Create a merchant account.
  2. Set `PAYMENTS_GATEWAY=paymob`, `PAYMOB_SECRET_KEY`, `PAYMOB_PUBLIC_KEY`, `PAYMOB_HMAC_SECRET` and `PAYMOB_INTEGRATION_IDS` (comma-separated card and wallet integration IDs).
  3. Set the Transaction Processed callback to `https://<api-host>/api/v1/payments/webhooks/paymob`.
- Switch payments on for members: set the `payments_enabled` app setting to `true` (the admin panel in milestone 8 adds a switch).
- Fees and VAT live in the `fee_settings` table (versioned).
