## Sadržaj arhive

- **app-release.apk** — Android mobilna aplikacija (release)
- **smartbooking_admin_windows_release/** — Windows desktop admin aplikacija

## Pokretanje

1. Backend API: `dotnet run --project src/SmartBooking.API` (http://localhost:5017)
2. Desktop: pokrenuti `smartbooking_admin.exe` iz Release foldera
3. Mobile: instalirati APK na emulator/uređaj (API: http://10.0.2.2:5017)

## Konfiguracija

Tajne (`.env`) nisu uključene u ovaj release. Koristiti `.env.example` i `.env-tajne.zip` iz repozitorija (šifra dostavljena na DL).

## Test kredencijali

- Admin: `admin@smartbooking.local` / `Password123!`
- Customer: `customer1@smartbooking.local` / `Password123!`
- Technician: koristiti seed technican nalog iz README / seed podataka

## Novo u ovoj verziji

- Stripe: prikaz cijena u KM, naplata u EUR (konfigurabilan tečaj)
- Historija plaćanja i ponovna uplata nakon refunda
- Poslovna vremenska zona Europe/Sarajevo
- Potvrda termina zahtijeva tehničara; mobilno zakazivanje koristi stvarne slobodne termine
- Admin: tehničari, korisnici, moderacija recenzija, technician portal
- Dashboard stabilizacija; notifikacije uklonjene iz UI-a (bez pollinga)
