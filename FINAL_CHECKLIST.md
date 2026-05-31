# SmartBooking — Final Submission Checklist

Use this checklist before RS2 demo, GitHub release, or project handover. Mark each item when verified.

---

## Build & static analysis

- [ ] **Backend build** — `dotnet build SmartBooking.sln -c Release` completes with no errors
- [ ] **Backend run** — `dotnet run --project src/SmartBooking.API` starts; Swagger opens at http://localhost:5017/swagger
- [ ] **Worker run** — `dotnet run --project src/SmartBooking.Worker` starts without connection errors (RabbitMQ reachable)
- [ ] **Desktop analyze** — `cd smartbooking_admin && flutter analyze` — no issues
- [ ] **Desktop build** — `flutter build windows --release --dart-define=API_BASE_URL=http://localhost:5017` succeeds
- [ ] **Mobile analyze** — `cd smartbooking_mobile && flutter analyze` — no issues
- [ ] **Mobile build** — `flutter build apk --release --dart-define=API_BASE_URL=... --dart-define=STRIPE_PUBLISHABLE_KEY=...` succeeds

---

## Environment & secrets

- [ ] `.env` created from `.env.example` (not committed)
- [ ] `JWT_SECRET_KEY` set (min 32 characters)
- [ ] `STRIPE_SECRET_KEY`, `STRIPE_PUBLISHABLE_KEY`, `STRIPE_WEBHOOK_SECRET` set (test mode)
- [ ] `STRIPE_CURRENCY=eur` configured
- [ ] Database migrations applied (`dotnet ef database update`)
- [ ] Seed users available (admin, customers, technicians)

---

## Authentication

- [ ] Admin login — `admin@smartbooking.local` / `Password123!` (desktop)
- [ ] Customer login — `customer1@smartbooking.local` / `Password123!` (mobile)
- [ ] Technician login — `tech1@smartbooking.local` / `Password123!` (if tested)
- [ ] Invalid credentials rejected with clear message
- [ ] Logout works on mobile (confirmation dialog → login screen)

---

## Core backend & desktop flows

- [ ] **Appointments** — create, list, filter, update status (desktop)
- [ ] **Services** — list, create, edit, activate/deactivate (desktop)
- [ ] **Dashboard** — loads summary metrics without errors
- [ ] **Reference data CRUD** — cities, categories, or other lookup tables (create / edit / delete)

---

## Mobile customer flows

- [ ] **Register** — new customer account; redirects to home
- [ ] **Home** — recommended or active services displayed
- [ ] **Services** — browse catalog and open service details
- [ ] **Booking** — book appointment for a service; appears in My Bookings
- [ ] **Bookings** — upcoming / completed filters work
- [ ] **Profile edit** — update name, phone, city; changes visible after save
- [ ] **Change password** — form validation works (local / pending API message acceptable)

---

## Stripe payment test

Prerequisites: Stripe CLI forwarding webhooks:

```bash
stripe listen --forward-to http://localhost:5017/api/payments/stripe/webhook
```

- [ ] Mobile app launched with `STRIPE_PUBLISHABLE_KEY` dart-define
- [ ] Customer opens **Pay Now** on unpaid confirmed appointment
- [ ] Stripe PaymentSheet opens
- [ ] Test card **4242 4242 4242 4242** completes successfully
- [ ] Payment status becomes **Paid** in mobile and/or admin
- [ ] **Pay Now** hidden for paid appointment

---

## Refund test

- [ ] Admin opens paid payment (e.g. customer2 completed maintenance)
- [ ] Stripe refund executed (`POST /api/payments/{id}/stripe/refund` or admin UI)
- [ ] Payment status updates to **Refunded**
- [ ] Refund visible in payments list / detail

---

## Chatbot test

- [ ] Open Chatbot tab on mobile (logged-in customer)
- [ ] Send a message (e.g. ask about services or booking help)
- [ ] Assistant responds without raw API/technical errors
- [ ] Conversation remains usable after multiple messages

---

## Recommendations test

- [ ] `GET /api/recommendations/services` returns services for logged-in customer (Swagger or mobile Home)
- [ ] Recommendations include **Reason** text (explainable)
- [ ] `POST /api/recommendations/generate` persists logs
- [ ] `GET /api/recommendations/logs` returns paginated history (customer own / admin all)
- [ ] Home screen shows recommendations or falls back to active services gracefully

See [recommender-dokumentacija.md](./recommender-dokumentacija.md) for algorithm details.

---

## Reports PDF test

- [ ] Admin opens **Reports & Analytics**
- [ ] Appointments report loads with filters
- [ ] Revenue report loads with filters
- [ ] **Export / Download PDF** for appointments report saves a valid PDF file
- [ ] **Export / Download PDF** for revenue report saves a valid PDF file
- [ ] PDF opens correctly and contains expected data columns

---

## Notifications (optional but recommended)

- [ ] Worker consumes RabbitMQ messages without errors
- [ ] Notification created after recommendation generate or payment event (if demo includes this)
- [ ] Mobile/admin shows notification or log entry where applicable

---

## Documentation

- [ ] [README.md](./README.md) — setup, run commands, credentials, Stripe, build commands
- [ ] [recommender-dokumentacija.md](./recommender-dokumentacija.md) — RS2 recommender documentation
- [ ] [FINAL_CHECKLIST.md](./FINAL_CHECKLIST.md) — this file completed for demo day

---

## GitHub release checklist

- [ ] Repository is public or accessible to evaluators
- [ ] No secrets committed (`.env`, Stripe keys, JWT secrets)
- [ ] `.env.example` present with placeholder values
- [ ] Solution builds from clean clone (README steps followed)
- [ ] Release tag created (e.g. `v1.0.0-final`)
- [ ] Release notes summarize: backend, desktop admin, mobile app, Stripe, recommender, chatbot
- [ ] APK and/or Windows build attached to release **or** build instructions verified in README
- [ ] Demo video / screenshots linked (if required by RS2)

---

## Quick demo script (suggested order)

1. Start API + Worker (+ Stripe CLI webhook forward)
2. Desktop admin login → dashboard → appointments → services
3. Mobile customer login → home recommendations → book service
4. Mobile Pay Now → Stripe test card → confirm Paid
5. Admin refund on paid payment
6. Mobile chatbot message
7. Admin reports → download PDF
8. Mobile profile edit + logout

---

*SmartBooking final submission — verify all critical items before RS2 presentation.*
