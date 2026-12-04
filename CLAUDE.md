# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

VeloToulouse: a Flutter redesign of the VélôToulouse bike-sharing app, built for an Advanced Mobile Development course. Uses MVVM with Provider. The Dart package name is `velo_toulose` (spelled that way), so imports look like `package:velo_toulose/...`.

## Commands

```bash
flutter pub get
flutter run -t lib/main_prod.dart       # backend mode (needs `cd backend && npm run dev`)
flutter run -t lib/main_dev.dart        # offline mode (mock repositories + Hive)
flutter analyze                          # lint (flutter_lints; platform dirs excluded)
flutter test                             # all tests
flutter test test/widget_test.dart       # a single test file
flutter test --plain-name "<test name>"  # a single test by name
```

`test/widget_test.dart` is the default Flutter counter test. It doesn't compile (`MyApp` is no longer built the way it expects) and is the only test.

## Architecture

### Entry points and dependency wiring
- `lib/main_prod.dart` is **backend mode**: it builds an `ApiClient` (`lib/core/network/`) and the `lib/repositories/api/` repositories, which call the Node backend in `backend/`. The base URL is in `ApiConfig`: `localhost:3000` by default, `10.0.2.2` on the Android emulator, or override it with `--dart-define=API_BASE_URL=...`. The login token is stored by `PreferencesRepository`.
- `lib/main_dev.dart` is **offline mode**: it opens the Hive boxes and builds the mock repositories, which imitate the server (they create payments and notifications themselves).
- Both pass their repositories to `buildProviders()` in `lib/app_providers.dart`, so the provider list exists only once. `lib/main_common.dart` runs `MaterialApp` → `SplashScreen` and defines `MyApp` (Map/Profile `IndexedStack`, custom `Navbar`, station `DraggableScrollableSheet`).
- The Firebase repositories in `lib/repositories/firesbase/` (folder name misspelled) are unused leftovers.

### Layers
`models/` (domain objects with derived getters, e.g. `Ride.cost` and `Ride.duration`) ↔ `dtos/` (JSON ⇄ model; mock repositories also use these to store data as maps in Hive) ↔ `repositories/{abstract,api,mock,local,firesbase}`. ViewModels depend only on the abstract interfaces. The station interface is spelled `StationRepostiory`.

### Server owns data and calculations
Repository interfaces are shaped for a server: the app asks it to `startRide`, `endRide` or `purchasePass`, and the server (or the mock) decides prices, moves bikes and creates payments and notifications. Payment and notification repositories are read-only for the app. After an action, the ViewModels or screens just reload (e.g. `NotificationViewModel.loadNotifications`). Don't add pricing logic to the app. `Ride.calculateCost` only exists for the offline mock and the live timer, and `Ride.totalCost` prefers the server's `serverCost`.

### ViewModel dependency graph
ViewModels are global `ChangeNotifierProvider`s that call each other directly, so the **order in `buildProviders` matters**: `UserPassViewModel` and `NotificationViewModel` → `AuthViewModel` → `MapViewModel` → `RideViewModel`. For example, `AuthViewModel.login` loads the user's pass through `UserPassViewModel`, and `RideViewModel` refreshes stations through `MapViewModel`.

### Mock data behavior
- Everything is stored in **Hive**, including stations (`stations_box`, seeded with hardcoded Phnom Penh coordinates that match `backend/src/seed/stations.js`).
- `RideRepositoryMock` and `PassRepositoryMock` depend on the concrete payment, notification and station mocks (`savePayment`, `saveNotification`, `removeBikeFromStation` and `addBikeToStation` are mock-only methods), mirroring `backend/src/services/`.
- `IdGenerator` (`lib/core/utils/id_generator.dart`) builds IDs from the last hex characters of the millisecond timestamp, so they aren't guaranteed unique.

### App flow
Splash → onboarding (only on first launch; the flag is stored by `PreferencesRepository` in SharedPreferences) → `MyApp`. Guests can browse the map, and login is only required when booking. Booking (`features/booking`): pick a bike → choose a pass or pay-as-you-go → payment method → success screen. `features/ride` shows the active ride timer (`RideViewModel` sends a notification every second) and return stations. Pricing is decided by the server (`backend/src/config/pricing.js`): €2.50 unlock fee (waived with a valid pass) plus €0.05/min after the first 30 free minutes, with or without a pass. Passes: daily (24h), monthly (30 days), annual (365 days).

### Backend (`backend/`)
Node.js + Express + MongoDB (Mongoose) REST API in the same repo; see `backend/README.md` for endpoints. It owns all data and calculations (pricing in `backend/src/config/pricing.js` + `services/pricing.service.js`, atomic bike booking in `services/station.service.js`) with Flutter as UI only. `lib/main_prod.dart` calls it through `lib/repositories/api/`. Run with `cd backend && npm install && npm run dev` (needs `backend/.env`, copied from `.env.example`). `backend/**` is excluded from `flutter analyze`.

### Feature layout
Each `lib/features/<name>/` has `view/`, `viewmodel/` and `widgets/`. Shared UI and design tokens are in `lib/core/` (`AppColor`, `AppTextStyle`, `PlusJakartaSans` font).
