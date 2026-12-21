# Milestone 4: listing items

## Assumptions
- A new listing is kept on the device after every change; the server draft is created with the first photo (photos need a listing to attach to) and updated on each "Next".
- Publishing needs a verified phone, accepted terms, and a complete listing. Edits to a live listing must keep it complete.
- Photos are re-encoded on the server (EXIF/GPS removed) and resized to thumb/medium/large WebP. Conversions run immediately for now; move them to the queue once Horizon runs in production.
- Publishing limit: 5 per day for accounts younger than 7 days, then 30 per day.
- Public location: the exact point is stored privately; others get a point moved 300-500 m in a random direction, fixed per location.
- Offers, exchanges and payments are milestone 6/7; the item page explains this honestly when tapped.
- "Similar items nearby" needs discovery (milestone 5).

## Built
API: items with photos, materials, colours, tags, measurements, deal type, price, wanted items, location, delivery; create/edit/publish/pause/resume/delete; photo upload/reorder/delete; my listings by status; public item details with view counting; seller profile and their listings; fee preview ("you will receive"). 102 tests.

App: six-step add/edit wizard (photos with upload progress and retry, details with category picker and brand search, size with waist x length and size guide, deal with fee preview, location from saved places or map, review), my listings with four tabs, item details with gallery and zoom, seller profile, share link. 143 tests.
