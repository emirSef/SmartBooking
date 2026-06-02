# SmartBooking

Appointment management system for a computer and device repair service business — **RS2 final submission**.

## Project overview

SmartBooking connects customers, technicians, and administrators for booking repair and maintenance services, online payments, reviews, notifications, personalized recommendations, and an in-app chatbot.

| Component | Stack | Role |
|-----------|-------|------|
| **Backend API** | ASP.NET Core 8 | REST API, JWT auth, business rules, Stripe, reports |
| **Worker** | .NET 8 + RabbitMQ | Async notifications |
| **Desktop admin** | Flutter (Windows) | Operations dashboard, CRUD, reports |
| **Mobile app** | Flutter (Android) | Customer booking, payments, profile |
| **Database** | SQL Server | Persistent data |
| **Payments** | Stripe sandbox | Card payments via PaymentIntent + webhooks |
| **Intelligence** | Rule-based recommender + chatbot | Service suggestions and customer assistance |

**Documentation**

- [recommender-dokumentacija.md](./recommender-dokumentacija.md) — recommendation engine (RS2)
- [FINAL_CHECKLIST.md](./FINAL_CHECKLIST.md) — verification checklist
- [PROJECT_HANDOFF.md](./PROJECT_HANDOFF.md) — evaluator handoff summary

---

## Architecture

```
Flutter Desktop (Admin) ──┐
                          ├──► SmartBooking.API ──► SQL Server
Flutter Mobile (Customer)─┘         │
                                    ├──► RabbitMQ ──► SmartBooking.Worker
                                    └──► Stripe (sandbox webhooks)
```

**Main API areas:** `/api/auth`, `/api/services`, `/api/appointments`, `/api/payments`, `/api/reviews`, `/api/recommendations`, `/api/chatbot`, `/api/dashboard`, `/api/reports`

Default API URL: **http://localhost:5017** · Swagger: **http://localhost:5017/swagger**

**Database name (RS2):** `200104` (student index number without IB prefix). Local development uses LocalDB; Docker uses SQL Server with the same database name via `MSSQL_DATABASE` in `.env`.

---

## Requirements

| Tool | Purpose |
|------|---------|
| [.NET 8 SDK](https://dotnet.microsoft.com/download) | API + Worker |
| [Flutter SDK](https://docs.flutter.dev/get-started/install) | Desktop + mobile |
| SQL Server / LocalDB **or** Docker | Database |
| [Android Studio](https://developer.android.com/studio) | Mobile emulator |
| [Stripe CLI](https://stripe.com/docs/stripe-cli) | Local webhook forwarding |
| [Docker Desktop](https://www.docker.com/products/docker-desktop/) | Optional full stack |
| [GitHub CLI](https://cli.github.com/) | Optional — releases |

---

## Backend setup

```bash
dotnet build SmartBooking.sln
cd src/SmartBooking.API
dotnet run
```

Worker (notifications):

```bash
dotnet run --project src/SmartBooking.Worker
```

First-time database:

```bash
dotnet ef database update \
  --project src/SmartBooking.Infrastructure \
  --startup-project src/SmartBooking.API
```

Configure connection string, JWT, RabbitMQ, and Stripe via environment variables, user secrets, or `.env`. When running `dotnet run` locally, the API loads `.env` from the repository root automatically (see `DotEnvLoader.cs`). Docker Compose uses the same `.env` file. See [Secrets](#secrets--environment-variables).

---

## Desktop setup

```bash
cd smartbooking_admin
flutter pub get
flutter run -d windows --dart-define=API_BASE_URL=http://localhost:5017
```

Release build:

```bash
flutter build windows --release --dart-define=API_BASE_URL=http://localhost:5017
```

Output: `smartbooking_admin/build/windows/x64/runner/Release/`

---

## Mobile setup

Android emulator uses `10.0.2.2` to reach host `localhost:5017`.

```bash
cd smartbooking_mobile
flutter pub get
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:5017 \
  --dart-define=STRIPE_PUBLISHABLE_KEY=pk_test_your_key
```

Release APK:

```bash
flutter build apk --release \
  --dart-define=API_BASE_URL=http://10.0.2.2:5017 \
  --dart-define=STRIPE_PUBLISHABLE_KEY=pk_test_your_key
```

Output: `smartbooking_mobile/build/app/outputs/flutter-apk/app-release.apk`

---

## Docker setup

```bash
cp .env.example .env
# Edit .env — set passwords and Stripe placeholders
docker compose up --build
```

Apply migrations (after SQL Server is healthy):

**PowerShell**

```powershell
$password = (Get-Content .env | Where-Object { $_ -match '^MSSQL_SA_PASSWORD=' }) -replace 'MSSQL_SA_PASSWORD=',''
dotnet ef database update `
  --project src/SmartBooking.Infrastructure `
  --startup-project src/SmartBooking.API `
  --connection "Server=localhost,1433;Database=200104;User Id=sa;Password=$password;TrustServerCertificate=True;Encrypt=False"
```

| Service | URL |
|---------|-----|
| API / Swagger | http://localhost:5017/swagger |
| RabbitMQ Management | http://localhost:15672 |
| SQL Server | `localhost,1433` |

Stop: `docker compose down` · Remove volumes: `docker compose down -v`

---

## Stripe sandbox setup

SmartBooking uses Stripe **test mode**. Payment amounts come from `Service.Price` in the database — never from the client.

### Environment variables

| Variable | Description |
|----------|-------------|
| `STRIPE_SECRET_KEY` | `sk_test_...` |
| `STRIPE_PUBLISHABLE_KEY` | `pk_test_...` (mobile `--dart-define`) |
| `STRIPE_WEBHOOK_SECRET` | `whsec_...` |
| `STRIPE_CURRENCY` | `eur` (default) |

### Stripe CLI webhook forwarding

```bash
stripe login
stripe listen --forward-to http://localhost:5017/api/payments/stripe/webhook
```

Copy the `whsec_...` value into `STRIPE_WEBHOOK_SECRET` and restart the API.

### Test card

`4242 4242 4242 4242` · any future expiry · any CVC · any postal code

### Payment flow

1. Customer taps **Pay Now** on unpaid confirmed appointment
2. `POST /api/appointments/{id}/payment/stripe/create-intent`
3. Stripe PaymentSheet in mobile app
4. Webhook `payment_intent.succeeded` marks payment **Paid** (or `POST /api/payments/{id}/stripe/verify` fallback)

---

## Test credentials

Password for all seeded users: **`Password123!`**

| Role | Email |
|------|-------|
| Admin | admin@smartbooking.local |
| Customer | customer1@smartbooking.local |
| Customer | customer2@smartbooking.local |
| Technician | tech1@smartbooking.local |

---

## Build commands

```bash
# Backend
dotnet build SmartBooking.sln -c Release

# Desktop
cd smartbooking_admin
flutter analyze
flutter build windows --release --dart-define=API_BASE_URL=http://localhost:5017

# Mobile
cd smartbooking_mobile
flutter analyze
flutter build apk --release \
  --dart-define=API_BASE_URL=http://10.0.2.2:5017 \
  --dart-define=STRIPE_PUBLISHABLE_KEY=pk_test_your_key
```

---

## GitHub release instructions

Release tag: **`predaja-2026-05-31`**  
Release asset: **`fit-build-2026-05-31.zip`** (APK + Windows admin build)

### With GitHub CLI

```bash
gh release create predaja-2026-05-31 fit-build-2026-05-31.zip \
  --title "SmartBooking RS2 Final Submission 2026-05-31" \
  --notes "Final RS2 submission build: mobile APK + Windows admin release."
```

### Manual steps

1. Push source to GitHub (`main` or your submission branch)
2. Open repository → **Settings → General → Releases** → enable **Release immutability** (recommended)
3. **Releases → Draft a new release**
4. Tag: `predaja-2026-05-31` · Title: `SmartBooking RS2 Final Submission 2026-05-31`
5. Upload `fit-build-2026-05-31.zip`
6. Publish release and copy the release URL for DLWMS submission

### Secrets ZIP (separate — not in Git)

Create a **password-protected** archive for evaluators who need local secrets:

```powershell
# From project root — includes .env only; adjust path if needed
Compress-Archive -Path .env -DestinationPath .env-tajne.zip
# Then protect with zip password "fit" using 7-Zip or similar
```

Do **not** upload `.env-tajne.zip` to a public GitHub release. Share via secure channel only.

---

## Secrets & environment variables

- **Never commit** `.env`, real Stripe keys, JWT secrets, or production connection strings
- Use [`.env.example`](./.env.example) as template (placeholders only)
- `appsettings.json` uses LocalDB + empty Stripe keys + dev JWT placeholder for local development
- Override via Docker `.env`, environment variables, or `dotnet user-secrets`

---

## Features

### Backend

Auth · Services · Appointments · Payments (Stripe) · Reviews · Notifications · Recommendations · Chatbot · Dashboard · Reports (PDF)

### Desktop admin

Dashboard · Appointments · Services · Reports · Reference data CRUD

### Mobile

Login/register · Home · Services · Booking · Bookings · Chatbot · Payments · Stripe checkout · Profile

---

## Known notes / limitations

- **Currency:** Stripe charges **EUR** internally; UI displays **KM** (Stripe may not support KM on all accounts)
- **Recommendations:** Rule-based scoring, not machine learning — see [recommender-dokumentacija.md](./recommender-dokumentacija.md)
- **Profile API:** Edit profile / change password use local persistence where backend endpoints are not exposed
- **Mobile API URL:** Emulator `http://10.0.2.2:5017` · Desktop `http://localhost:5017`
- **Database name:** `200104` (RS2 requirement). The legacy `SmartBooking` database can be removed manually after confirming `200104` works.
- **Release ZIP** contains client binaries only; run backend from source or Docker

---

## License / academic use

SmartBooking — RS2 project submission, 2026.
