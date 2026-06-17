## SmartBooking — final demo release

Final stabilization pass for RS2 demo: backend code-review fixes, expanded admin desktop app, mobile booking improvements, and UI stability.

### Backend
- Stripe: display currency (KM) vs charged currency (EUR) with configurable exchange rate
- Payment history: multiple payment rows per appointment; repay after refund without losing audit trail
- Business timezone (Europe/Sarajevo) for filters, reports, and availability
- Appointment confirm requires valid technician assignment with full revalidation
- GET /api/availability — real technician availability slots for mobile booking
- Technicians, users, reviews moderation APIs (notification backend unchanged)

### Admin desktop
- Technicians, users, reviews moderation, technician portal
- Confirm/assign technician dialogs, refund flow, payment history in appointment details
- Dashboard + Reports Smart Insights; layout freeze fixed
- Notifications UI removed from sidebar (no polling)

### Mobile
- Real availability slots from API (no hardcoded times); sends technicianId on booking
- Payment checkout shows charged EUR amount; pay-again after refund
- Notifications UI/bell removed (no polling)

### Run locally
1. Backend: `dotnet run --project src/SmartBooking.API` → http://localhost:5017
2. Admin: `flutter run -d windows --dart-define=API_BASE_URL=http://localhost:5017`
3. Mobile: `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5017`

### Test credentials
- Admin: `admin@smartbooking.local` / `Password123!`
- Customer: `customer1@smartbooking.local` / `Password123!`
- Technician: use seeded technician account from README / seed data

### Secrets
`.env` is not included. Use `.env.example` and project secrets archive if provided separately.

### Build release binaries (optional)
- Admin Windows: `flutter build windows --release --dart-define=API_BASE_URL=http://localhost:5017`
- Mobile APK: `flutter build apk --release --dart-define=API_BASE_URL=http://10.0.2.2:5017 --dart-define=STRIPE_PUBLISHABLE_KEY=pk_test_...`
