# Milestone 5: discovery

## Assumptions
- Search runs on Laravel Scout. Development and tests use the `database` engine; production should run Meilisearch (`SCOUT_DRIVER=meilisearch`, `MEILISEARCH_HOST`, `MEILISEARCH_KEY`) for typo tolerance and Arabic text. After switching, run `php artisan scout:sync-index-settings` and `php artisan scout:import "App\Models\Item"`.
- Brand and category names match in both languages through SQL as well, so "nik" finds Nike and "سنيك" finds sneakers on either engine.
- Distance is measured from the public (fuzzed) point and rounded up to the next half kilometre, so it cannot be used to locate a seller. The map shows public points only.
- "Near me" uses the phone's position when allowed, else the home city picked in onboarding, else no distance at all.
- Home: Nearby = within 25 km, nearest first; New = newest; For you = new items in the member's saved sizes (guests: most popular).
- Popularity = views + 3 x favourites.
- Members never see their own items in discovery.
- Saved-search alerts run hourly (`saved-searches:alert`) and go to the in-app notification store. Push delivery arrives with notifications in milestone 6.
- Up to 20 saved searches per member.

## Built
API:
- `GET /items` with every filter (text, type or parent type, audience, size or "my sizes", material, brand, local brands, condition, colour, deal type, price range, radius or city, delivery) and five sorts on keyset cursors that never repeat or skip an item.
- `GET /items/count` for the live filter count, `GET /items/map?bbox=` for markers, `GET /items/{id}/similar`, `GET /search/suggestions`.
- Favourites (save, unsave, list; counted and idempotent). `is_favorite` and `distance_km` on cards.
- Saved searches CRUD and the hourly alert command.
- 121 tests.

App:
- Home with three feeds and the member's area.
- Search: recent searches, suggestions while typing, results with filter and sort chips, save search.
- Filter sheet with a live "Show N items" count.
- Map with clustered pins and a preview card.
- Saved items and saved searches, reachable from Profile.
- Hearts on every card and on the item page (optimistic, springs back on failure, asks guests to sign in).
- "Similar items nearby" under each item, and distance on cards.
- Item cards now fit any grid cell height, so large text never overflows.
- 171 tests (28 new for discovery).

## To configure
- Meilisearch in production (see above). Without it, search still works on MySQL.
- The scheduler must run (`php artisan schedule:work` locally, a cron entry for `schedule:run` in production) for saved-search alerts.
