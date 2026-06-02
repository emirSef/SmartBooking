# SmartBooking — Project Handoff (RS2 Final)

This document summarizes the delivered system for evaluators, maintainers, and future developers.

## Deliverables

| Deliverable | Location / access |
|-------------|-------------------|
| Source code | GitHub repository (main branch) |
| Backend API | `src/SmartBooking.API` |
| Background worker | `src/SmartBooking.Worker` |
| Desktop admin app | `smartbooking_admin` |
| Mobile customer app | `smartbooking_mobile` |
| Release binaries | GitHub Release asset `fit-build-2026-05-31.zip` |
| Recommender documentation | [recommender-dokumentacija.md](./recommender-dokumentacija.md) |
| Submission checklist | [FINAL_CHECKLIST.md](./FINAL_CHECKLIST.md) |

## Architecture

```
┌─────────────────┐     ┌─────────────────┐
│ Flutter Desktop │     │ Flutter Mobile  │
│  (Admin UI)     │     │ (Customer UI)   │
└────────┬────────┘     └────────┬────────┘
         │  HTTPS / REST (JWT)    │
         └──────────┬─────────────┘
                    ▼
         ┌──────────────────────┐
         │  SmartBooking.API    │
         │  ASP.NET Core 8      │
         └──────────┬───────────┘
                    │
      ┌─────────────┼─────────────┐
      ▼             ▼             ▼
┌──────────┐  ┌──────────┐  ┌──────────┐
│ SQL      │  │ RabbitMQ │  │ Stripe   │
│ Server   │  │          │  │ Sandbox  │
└──────────┘  └────┬─────┘  └──────────┘
                   ▼
         ┌──────────────────────┐
         │ SmartBooking.Worker  │
         │ (notifications)      │
         └──────────────────────┘
```

## Functional scope (completed)

- **Backend:** Auth, services, appointments, payments (Stripe), reviews, notifications, recommendations, chatbot, dashboard, reports (PDF)
- **Desktop:** Dashboard, appointments, services, reports, reference data CRUD (categories + cities)
- **Mobile:** Auth, home, services, booking, bookings, chatbot, payments, Stripe checkout, profile (avatar, search history)

## Database

**Database name (RS2):** `200104` (student index number without IB prefix).

- Local development: `(localdb)\mssqllocaldb` with database `200104`
- Docker: SQL Server on port `1433`, database `200104` (override with `MSSQL_DATABASE` in `.env`)

The previous `SmartBooking` database is not removed automatically; delete it manually after verifying the new database works.

## Secrets handling

Secrets are **not** in Git. Configure locally:

1. Copy `.env.example` → `.env` (Docker / local overrides)
2. Or use `dotnet user-secrets` for API development
3. Mobile Stripe publishable key via `--dart-define=STRIPE_PUBLISHABLE_KEY=...`

For RS2 submission, provide secrets separately in a **password-protected** archive (see README → Secrets ZIP).

## Evaluator quick start

1. Clone repository
2. Create `.env` from `.env.example` and add your Stripe test keys
3. `docker compose up --build` **or** run `dotnet run` in `src/SmartBooking.API` (loads `.env` automatically)
4. Apply migrations if needed
5. Run desktop: `flutter run -d windows --dart-define=API_BASE_URL=http://localhost:5017`
6. Run mobile emulator with `API_BASE_URL=http://10.0.2.2:5017`
7. Login: `admin@smartbooking.local` / `Password123!` (desktop), `customer1@smartbooking.local` / `Password123!` (mobile)

## Release package contents

`fit-build-2026-05-31.zip` contains:

- `app-release.apk` — Android customer app (release)
- `smartbooking_admin_windows_release/` — Windows desktop admin executable folder

Backend is run from source or Docker; it is not bundled in the ZIP.

## Known limitations

- Recommendation engine is **rule-based**, not ML ([recommender-dokumentacija.md](./recommender-dokumentacija.md))
- Stripe charges in **EUR** internally; UI displays **KM**
- Profile edit / change password persist locally where no backend profile API exists
- Chatbot uses configured assistant logic (not a custom-trained model)

## Support contacts

- Repository: see GitHub remote URL after push
- Release tag: `predaja-2026-05-31`
- Documentation index: [README.md](./README.md)
