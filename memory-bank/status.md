# WashNow — Project Status

## Project Overview
WashNow is a Flutter mobile app for DC Laundry (Tulunan, Cotabato, Philippines) providing customer laundry booking, live order tracking, and an admin/cashier operations console backed by Firebase Auth and Cloud Firestore.

## Tech Stack
- **Flutter / Dart**: Flutter (verified via `flutter analyze` & `flutter test`), Dart SDK `^3.13.5`, Material 3
- **State & Architecture**: `provider` (`ChangeNotifier`), abstract repositories with `Stream`-based Firebase implementations (empty mock/fake repositories for tests)
- **Backend**: `firebase_core`, `firebase_auth`, `cloud_firestore` (offline persistence enabled), `firestore.rules`, `firestore.indexes.json`
- **UI & Branding**: `flutter_svg` (**DC Ripple** logo kit + 20 unified 24px SVG icons), `flutter_animate`, offline `PlusJakartaSans`, `assets/lottie/success.json`, `assets/psgc/cotabato_snapshot.json`
- **Packages**: `intl`, `fl_chart`, `lottie`, `http`, `shared_preferences`, `uuid`, `pdf`, `printing`, `cupertino_icons`, dev `flutter_launcher_icons`

## Done (v3-firebase Phases 0–7 Complete)
- **Phase 0**: `unslop` audit of 4 screens, design direction, and roles + inventory technical plan.
- **Phase 1 (Firebase Foundation)**: Firebase init + offline persistence, `AppConfig.useMockData = false`, `minSdk = 23`, removed `firebase_messaging` & `SeedData`, added `UserRole.cashier` + `Permissions`, `settings/orderCounter` transaction, strict `firestore.rules` & `firestore.indexes.json`, `docs/DATA_MODEL.md`.
- **Phase 2 (Inventory Subsystem)**: `InventoryItem`, `StockMovement`, `ServiceConsumable`, `InventoryRules`, `FirebaseInventoryRepository` + `FakeInventoryRepository`, `InventoryProvider`, 3 screens (`Inventory`, `InventoryItemDetails`, `ServiceUsageSetup`), atomic Washing auto-deduction, Dashboard Low Stock card, Sales Report Supplies Used & PDF, `docs/FIREBASE_TEST_CHECKLIST.md`.
- **Phase 3 (Cashier Role UI)**: Role-filtered `AdminShell` Drawer/Rail & route guards, hidden status-advance controls on `OrderDetailsPage`.
- **Phase 4 (Logo & SVG Icons)**: Preserved `logo_original.png`, built **DC Ripple** SVG/PNG kit & adaptive launcher icons, added 20 unified-stroke SVG icons in `assets/icons/`.
- **Phase 5–6 (Motion & Redesign)**: Added `lib/core/motion.dart` (reduced-motion aware), Hero splash, press feedback, shimmer, count-ups, chart draw-in, tracking live pulse, and unslop pass across screens.
- **Phase 7 (Final Check)**: Updated `docs/README.md` & `docs/SCREENSHOT_GUIDE.md` (23 screens, real accounts); verified `flutter analyze` (`No issues found!`) and `flutter test` (40/40 passed).

## Remaining
- None on `v3-firebase` (ready for manual Pixel 4 emulator verification & paper screenshot retakes).
