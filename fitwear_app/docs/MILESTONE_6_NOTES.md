# Milestone 6: deals, chat, notifications and reviews

## Assumptions
- Every deal starts with the seller's answer, including "Buy" at the listed price: the seller confirms the item is still there before anything is reserved.
- Kinds: purchase (listed price), offer (negotiable items, up to the price), exchange (1 to 5 of the buyer's live items, optional cash top-up paid by either side), request (free items).
- Offers and counters expire after 48 hours without an answer. An exchange confirmed by one side completes automatically 72 hours later with no dispute (`deals:process`, every 15 minutes).
- Accepting reserves every item involved and declines other open offers on those items. Cancelling an agreed deal puts the items back on sale.
- A sale or gift completes when the buyer confirms receipt; an exchange when both do.
- Paying in the app is off until the money milestone switches on `payments_enabled`. Until then money changes hands as cash at a meet-up the seller allows; the app says plainly that cash is not covered by buyer protection.
- Phone numbers, emails and links in chat are masked until a deal between the two is accepted (Western and Arabic-Indic digits). Prices like "350" are not masked.
- Making offers and chatting need a verified phone. Blocked members (either direction) can't deal, chat, or see each other's items.
- Reviews: one per member per completed deal, within 30 days. Ratings are recalculated from the reviews table.
- Seller response time is a smoothed average of how long they take to answer offers.
- Push notifications go through a `PushSender` adapter: the `log` driver records them without content. FCM (HTTP v1) is ready on the server; the app side needs your Firebase project (see below). The in-app notification centre works now.
- Realtime runs on Laravel Reverb (Pusher protocol). If Reverb is down or not configured, nothing breaks: chats check for new messages every 15 seconds and lists refresh on open.

## Built
API:
- The deal state machine: open, counter, accept, decline, cancel, arrange, ship, received, review. It records a timeline, posts deal cards in the chat, and says which actions each member may take now.
- Chat: inbox, messages (newest first, paged), text and photos, read pointers and unread counts, typing, and contact masking.
- Blocks, the notification centre, device tokens, and FCM HTTP v1 with dead-token cleanup.
- Private channel auth at `/api/v1/broadcasting/auth`; realtime events for messages, deal updates, read receipts and typing.
- Rate limits: 20 offers per hour, 40 messages per minute.
- 144 tests.

App:
- A small in-house realtime client (Pusher protocol over WebSocket) that subscribes to private channels lazily, reconnects with backoff, and disconnects on sign-out.
- Inbox tab (messages and offers, buying or selling, active or finished) with unread badges.
- Chat with optimistic sending, retry, read receipts, typing, photo messages, deal cards, the open-deal banner and block.
- Deal composer for all four kinds and counters. Amounts accept Arabic digits. Retries reuse one idempotency key.
- Deal details with timeline and the server-provided buttons, plus the arrange sheet (meet-up or shipping, payment), safety tips before the first meet-up, and the review sheet.
- Notification centre, reviews on seller profiles, and "Message" on item pages.

## To configure
- Reverb: set `REVERB_APP_ID`, `REVERB_APP_KEY`, `REVERB_APP_SECRET`, `REVERB_HOST`, `REVERB_PORT` and `REVERB_SCHEME` in the API `.env`, then run `php artisan reverb:start` (in production, behind TLS on 443 with a process manager). The app reads the public key and host from `/config`.
- Scheduler: `php artisan schedule:work` locally, or a cron entry for `schedule:run` in production (offer expiry, auto-confirm, saved-search alerts).
- Push (FCM):
  1. Create a Firebase project.
  2. Server: put the service-account JSON outside the web root, then set `FITWEAR_PUSH_DRIVER=fcm`, `FCM_PROJECT_ID` and `FCM_CREDENTIALS_PATH`.
  3. App: add `firebase_core` and `firebase_messaging`, `google-services.json` (Android) and `GoogleService-Info.plist` (iOS, APNs key uploaded to Firebase).
  4. App: register the token with `POST /me/devices` after sign-in. These files are tied to your account, so they are not in the repo.
