# SmartBooking Admin (Flutter Desktop)

Windows desktop admin application for SmartBooking.

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) with Windows desktop enabled
- SmartBooking API running (default: `http://localhost:5017`)

Enable Windows desktop once:

```bash
flutter config --enable-windows-desktop
```

If platform folders are missing, generate them from this directory:

```bash
flutter create --platforms=windows .
```

## Install dependencies

```bash
flutter pub get
```

## Run (Windows)

```bash
flutter run -d windows --dart-define=API_BASE_URL=http://localhost:5017
```

## Build (Windows)

```bash
flutter build windows --dart-define=API_BASE_URL=http://localhost:5017
```

## Default admin login

- Email: `admin@smartbooking.local`
- Password: `Password123!`

## Project structure

- `lib/core` — API client, auth, storage, theme, routing
- `lib/features` — auth, dashboard, appointments, services, reports
- `lib/shared/widgets` — reusable admin UI components
