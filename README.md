# DriveHub Mobile

Flutter monorepo for the DriveHub customer and partner apps. Multi-vendor car hire platform for Nigeria.

## What's in here

```
drivehub-mobile/
├── apps/
│   ├── customer/        Full 10-screen customer app (complete)
│   └── partner/         Vendor app — scaffold only (pickup flow is next)
├── packages/
│   └── shared/          Models, API client, design constants (used by both apps)
└── melos.yaml           Monorepo orchestration
```

## Stack

- **Flutter 3.22+** with Dart 3.4+
- **Riverpod** for state management (typed, testable, no BuildContext dependency)
- **GoRouter** with auth-aware redirects
- **Dio** for HTTP, with interceptors for auth + error normalization
- **Freezed** + **json_serializable** for immutable models
- **Inter** via Google Fonts
- **Melos** for monorepo command orchestration

## Customer app screens (all built)

| # | Screen | Status |
|---|---|---|
| 1 | Splash | ✅ Navy + gold, logo, loading state |
| 2 | Login | ✅ Phone entry, optional email, NG country selector |
| 3 | OTP | ✅ 6-box pinput, 60s resend timer, masked destinations from API |
| 4 | Home | ✅ Matches your mockup — greeting, search, hero, categories, popular cars, trust row |
| 5 | Car detail | ✅ Hero image, specs, vendor card, sticky "Book now" CTA |
| 6 | Booking form | ✅ Date + time picker, live price breakdown, Request booking CTA |
| 7 | Booking status | ✅ Progress tracker (requested → vendor → admin → ready) |
| 8 | Pickup OTP | ✅ Large code display, countdown, vendor instructions |
| 9 | Active trip | ✅ Google Maps, trip stats, End trip button |
| 10 | End trip / Review | ✅ Rating stars, chips, submit review |

## Partner app

Placeholder screen. The pickup camera flow (three mandatory photos → OTP → start trip) is the next milestone.

## Setup

### One-time tooling

```bash
# Install Flutter 3.22+ — https://flutter.dev/install
flutter --version   # verify

# Install Melos globally
dart pub global activate melos
```

### Bootstrap the monorepo

```bash
cd drivehub-mobile
dart pub get                # installs melos itself
melos bootstrap             # pulls dependencies for all packages
```

### Generate code (freezed + json_serializable)

The shared package has `.freezed.dart` and `.g.dart` files that need to be generated before first compile:

```bash
melos gen                   # runs build_runner for any package that needs it
```

If you hit issues, run directly:

```bash
cd packages/shared
dart run build_runner build --delete-conflicting-outputs
```

### Configure the backend URL

Open `packages/shared/lib/src/constants/env.dart` and verify the dev URL:

- **Android emulator** → `http://10.0.2.2:8000/api/v1` (this is the default)
- **iOS simulator** → `http://localhost:8000/api/v1`
- **Physical device** → `http://YOUR_LAN_IP:8000/api/v1`

Your Laravel backend (from the `drivehub-backend` zip) should be running on port 8000.

### Run the customer app

```bash
cd apps/customer
flutter run
```

To target specific environment:

```bash
flutter run --dart-define=DRIVEHUB_ENV=staging
flutter run --dart-define=DRIVEHUB_ENV=prod
```

### Run the partner app

```bash
cd apps/partner
flutter run
```

## Architecture

### Feature-sliced structure

Each feature directory is self-contained:

```
features/home/
├── presentation/
│   ├── pages/home_page.dart
│   ├── widgets/car_card.dart
│   └── providers/cars_provider.dart
├── domain/          # Business logic (mostly lives in shared package)
└── data/            # Repositories (thin wrappers around shared/api)
```

### The enforcement boundary lives on the server

The mobile app's role is **UX, not security**. The backend enforces photo verification, OTP rules, state transitions, and double-booking prevention. The app renders state and collects input — if someone reverse-engineers the APK, they can't skip the photo gate because the server enforces it.

### Error handling

Every API call can throw `ApiError` with a structured code. The UI maps codes to user-friendly messages:

```dart
try {
  await ref.read(bookingApiProvider).create(...);
} on ApiError catch (e) {
  setState(() => _error = e.userFacingMessage);
  // 'kyc_required' → "Please verify your identity (NIN) before booking."
  // 'slot_taken'   → "Sorry, this car was just booked."
}
```

### Auth-aware routing

`routerProvider` watches `authControllerProvider`. When a user signs in or out, GoRouter automatically redirects:

- Unsigned user hitting `/home` → kicked to `/login`
- Signed-in user hitting `/login` → kicked to `/home`
- Unknown auth state (bootstrapping) → stays on `/splash`

No manual navigation in auth code — just update state and the router handles the rest.

## Commands (via Melos)

```bash
melos analyze   # flutter analyze across all packages
melos format    # dart format across all packages
melos test      # flutter test across packages that have tests
melos gen       # build_runner for codegen
melos clean     # flutter clean across all packages
```

## What's next

1. **Partner app pickup flow** — camera for the three mandatory photos, OTP entry, start trip transition. Biggest remaining UX work.
2. **Paystack payment flow** in booking form — currently the booking creates without payment, backend will authorize on submit once Paystack is wired.
3. **Google Maps API keys** — replace `YOUR_GOOGLE_MAPS_API_KEY` in `android/app/src/main/AndroidManifest.xml` and add to iOS AppDelegate.
4. **App icons** — replace the default mipmap placeholders with the DriveHub logo.
5. **Push notifications** via Firebase Cloud Messaging for booking status updates.
