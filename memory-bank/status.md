# WashNow — Project Status

## Project Overview
WashNow is a Flutter mobile app for DC Laundry (Tulunan, Cotabato, Philippines) providing customer laundry booking, live order tracking, and an admin management console. Mock mode (`AppConfig.useMockData = true`) remains enabled by default for offline runs and paper screenshots.

## Tech Stack
- **Flutter / Dart**: Flutter (verified via `flutter analyze` and `flutter test`), Dart SDK `^3.13.5`, Material 3
- **State & Architecture**: `provider` (`ChangeNotifier`), abstract repositories with `Stream`-based mock and Firebase implementations
- **Packages**: `intl`, `fl_chart`, `lottie`, `http`, `shared_preferences`, `uuid`, `pdf`, `printing`, `cupertino_icons`
- **Backend (Prepared)**: `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging`, `firestore.rules` (disabled while `useMockData = true`)

## Done (Phases 0–5)
- **Phase 0**: Project scaffold, packages, Material 3 theme, named routes (`lib/core/routes.dart` with null-safe string argument guards), folder structure
- **Phase 1**: Domain models, `BusinessRules`, `Validators`, `Formatters`, `SeedData`, abstract + `Stream`-based mock repositories, `PSGCService` with cache + `cotabato_snapshot.json`, providers
- **Phase 2**: Customer screens 1–12 (loading, login, register with PSGC, home, 3-step booking, mock GCash, Lottie confirmation, live tracking, history/empty state, profile)
- **Phase 3**: Admin screens 13–20 (`AdminShell`, dashboard charts, orders + walk-ins, order details/weight update, schedule, customers, services CRUD, PDF sales report)
- **Phase 4**: Floating `DemoMenuOverlay` (`DEMO_MENU`), white-box unit & widget tests (18/18 passing, `flutter analyze` clean), `docs/README.md`, `docs/SCREENSHOT_GUIDE.md`
- **Phase 5**: Firebase repository implementations (`Auth`, `Orders`, `Services`, `Customers`), `firestore.rules`, `docs/FIREBASE_SETUP.md`

## Remaining
- Capture the 20 paper screenshots on Pixel 4 API 34 emulator using `--dart-define=DEMO_MENU=true` and `docs/SCREENSHOT_GUIDE.md`
- Decide whether to wire FCM push notifications (`firebase_messaging` currently unused in Dart) and clean up `.flutter-plugins-dependencies 2`

## Known Issues
- `android/app/build.gradle.kts` sets `minSdk = flutter.minSdkVersion` despite commit `ea59e5f` noting `minSdk 23`
- `firestore.rules` allows authenticated users to `create`/`update` their own `users/{userId}` document without restricting `role` field edits
