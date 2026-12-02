# WashNow — Project Status

## Project Overview
WashNow is a Flutter mobile app for DC Laundry (Tulunan, Cotabato, Philippines) providing customer laundry booking, live order tracking, and an admin management console. Mock mode (`AppConfig.useMockData = true`) remains enabled by default for offline runs and paper screenshots.

## Tech Stack
- **Flutter / Dart**: Flutter (verified via `flutter analyze` and `flutter test`), Dart SDK `^3.13.5`, Material 3
- **State & Architecture**: `provider` (`ChangeNotifier`), abstract repositories with `Stream`-based mock and Firebase implementations
- **Fonts & Assets**: Offline-bundled `PlusJakartaSans` (`assets/fonts/`), `assets/branding/logo.png`, `assets/lottie/success.json`, `assets/psgc/cotabato_snapshot.json`
- **Packages**: `intl`, `fl_chart`, `lottie`, `http`, `shared_preferences`, `uuid`, `pdf`, `printing`, `cupertino_icons`, dev `flutter_launcher_icons`
- **Backend (Prepared)**: `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging`, `firestore.rules` (disabled while `useMockData = true`)

## Done
- **Original Phases 0–5 & Polish Phases 0–4**: Design system (`theme.dart`), shared widgets, `WashNowLogo` + Android icons, customer screens 1–12, admin screens 13–20.
- **Polish Phase 5 (Efficiency & Correctness)**: Fixed `CheckoutPaymentPage` double-tap & duplicate GCash order number bug; extracted `_WalkInOrderDialog` & `_ServiceFormDialog` with proper `dispose()` and submit guards; fixed `MockOrdersRepository` late-subscriber streams; synced `ServicesProvider` delivery fee with `BusinessRules`/`PickupDeliveryPage`; wired `AdminProvider.last7DaysSales` into Dashboard `LineChart`; fixed `ProfilePage` PSGC cascading; added `Form` validation to `PickupDeliveryPage`, `OrderDetailsPage`, and `ServicesPage`; guarded `PSGCService` offline/empty cache and `SalesReportPage` PDF date range; switched `HomePage`, `OrderHistoryPage`, `ProfilePage` to `context.select`. Added `test/phase5_correctness_test.dart`.
- **Polish Phase 6 (Remove Demo Mode)**: Deleted `lib/demo/`, removed `DEMO_MENU` / `DemoMenuOverlay` from `config.dart` & `app.dart`, removed the Login page Demo accounts card (kept `AppConfig.showStudentTag`), and rewrote `docs/SCREENSHOT_GUIDE.md` & `docs/README.md` with manual navigation steps.
- **Polish Phase 7 (Final Check)**: Verified `flutter analyze` (`No issues found!`) and `flutter test` (26/26 passed) on `polish-v2`. All 20 screens visually redesigned with DC Laundry branding, offline `PlusJakartaSans`, and no demo mode.

## Remaining (Polish Round on `polish-v2`)
- None (Polish v2 Phases 0–7 complete; ready for emulator screenshot retakes and thesis defense).

## Known Issues
- `android/app/build.gradle.kts` sets `minSdk = flutter.minSdkVersion` despite commit `ea59e5f` noting `minSdk 23`
- `firestore.rules` allows authenticated users to `create`/`update` their own `users/{userId}` document without restricting `role` field edits
