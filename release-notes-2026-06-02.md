## Sadržaj arhive

- **app-release.apk** — Android mobilna aplikacija (release)
- **smartbooking_admin_windows_release/** — Windows desktop admin aplikacija

## Pokretanje

1. Backend API: `dotnet run` u `src/SmartBooking.API` (http://localhost:5017)
2. Desktop: pokrenuti `smartbooking_admin.exe` iz Release foldera
3. Mobile: instalirati APK na emulator/uređaj (API: http://10.0.2.2:5017)

## Konfiguracija

Tajne (`.env`) nisu uključene u ovaj release. Koristiti `.env-tajne.zip` iz repozitorija (šifra dostavljena na DL).

## Test kredencijali

- Admin: `admin@smartbooking.local` / `Password123!`
- Customer: `customer1@smartbooking.local` / `Password123!`
