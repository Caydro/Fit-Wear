# FitWear, Clothes Exchange

Marketplace app where people exchange, sell or give away clothes and shoes they no longer wear.

| Folder | What | Stack |
|---|---|---|
| `fitwear_app/` | Mobile app (Android, iOS) | Flutter, MVVM with Cubit ViewModels |
| `fitwear_api/` | REST API and admin panel | Laravel 13, MySQL 8.4, Redis |

What it does: list clothes in a minute; find your size nearby with filters and a map; offer, buy, swap (with cash top-ups) or ask for free items; chat in real time with contact details hidden until a deal is agreed; pay with escrow protection; rate each other; report and block. Staff run moderation, disputes, payouts and fees from the Filament admin panel.

Setup: see `fitwear_app/README.md` and `fitwear_api/README.md`.

- Final report (architecture, security, risks, roadmap): `APP_REPORT.md`
- Release steps and what needs your accounts: `RELEASE_CHECKLIST.md`
- Monthly upkeep: `MAINTENANCE.md`

Planning and design: `fitwear_app/docs/MILESTONE_1_PLAN.md`, `fitwear_app/docs/DESIGN.md`. Per-milestone assumptions and setup: `fitwear_app/docs/MILESTONE_*_NOTES.md`.

CI (`.github/workflows/`): each project's checks run only when its folder changes.
