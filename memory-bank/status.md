# WashNow — Project Status

## Project Overview
WashNow is a Flutter mobile app for DC Laundry (Tulunan, Cotabato, Philippines) providing customer laundry booking, live order tracking, and an admin/cashier operations console backed by Firebase Auth and Cloud Firestore.

## Tech Stack
- **Flutter / Dart**: Flutter (verified via `flutter analyze` & `flutter test`), Dart SDK `^3.13.5`, Material 3
- **State & Architecture**: `provider` (`ChangeNotifier`), abstract repositories with `Stream`-based Firebase implementations (empty mock/fake repositories for tests)
- **Backend**: `firebase_core`, `firebase_auth`, `cloud_firestore` (offline persistence enabled), `firestore.rules`, `firestore.indexes.json`
- **Fonts & Assets**: Offline `PlusJakartaSans`, `assets/branding/logo.png`, `assets/lottie/success.json`, `assets/psgc/cotabato_snapshot.json`
- **Packages**: `intl`, `fl_chart`, `lottie`, `http`, `shared_preferences`, `uuid`, `pdf`, `printing`, `cupertino_icons`, dev `flutter_launcher_icons`

## Done
- **v2 Phases 0–7**: 20 screens, `AppColors`/`PlusJakartaSans` design system, `WashNowLogo`, demo mode removed.
- **v3 Phase 0**: `unslop` audit of 4 key screens, design direction, and roles + inventory technical plan.
- **v3 Phase 1 (Firebase Foundation)**: Firebase init + offline persistence, `AppConfig.useMockData = false`, `minSdk = 23`, removed `firebase_messaging`, removed `SeedData`, added `UserRole.cashier` + `Permissions`, `LaundryOrder` fields (`serviceId`, `inventoryDeducted`), `settings/orderCounter` transaction, strict `firestore.rules` & `firestore.indexes.json`, `docs/DATA_MODEL.md`.
- **v3 Phase 2a (Inventory Data Layer)**:
  - Added `InventoryItem`, `StockMovement`, and `ServiceConsumable` on `LaundryService` (+ `FirebaseServicesRepository` mapping).
  - Added `InventoryRepository`, `FirebaseInventoryRepository` (single-transaction restock/adjust/waste), `FakeInventoryRepository`, and `InventoryProvider` (wired in `app.dart`).
  - Added plain Dart `InventoryRules` (`stockStatus`, `consumptionForOrder`, `estimatedSupplyCost`).
  - Updated `firestore.rules`, `firestore.indexes.json` (`stockMovements` index), and `docs/DATA_MODEL.md`.
- **v3 Phase 2b (Inventory Screens)**:
  - Added `InventoryPage` (`/admin/inventory`), `InventoryItemDetailsPage` (`/admin/inventory/details`), and `ServiceUsageSetupPage` (`/admin/services/usage`).
  - Wired new routes in `routes.dart`, added Inventory nav item to `AdminShell`, and linked `Supplies` button on `ServicesPage`.
- **v3 Phase 2c (Auto-Deduction & Reporting)**:
  - Implemented single-transaction Washing auto-deduction (`moveToWashingAndDeduct`), non-blocking low/negative stock warnings, and `inventoryDeducted` guard.
  - Added **Low Stock Supplies** card to `DashboardPage` and **Supplies Used** section + PDF table to `SalesReportPage`.
  - Documented known limitation (post-Washing weight edits do not re-deduct) and added `docs/FIREBASE_TEST_CHECKLIST.md`.
  - Verified `flutter analyze` (`No issues found!`) and `flutter test` (39/39 passed).
- **v3 Phase 3 (Cashier Role UI)**:
  - Filtered `AdminShell` Drawer/Rail nav items and guarded routes via `Permissions` (cashier sees Orders, Schedule, Customers, Inventory view-only).
  - Hid status-advancement controls on `OrderDetailsPage` for cashiers.
  - Verified `flutter analyze` (`No issues found!`) and `flutter test` (40/40 passed, incl. `AdminShell` cashier test).
- **v3 Phase 4 (Logo & SVG Icon Set)**:
  - Preserved original at `assets/branding/logo_original.png`.
  - Built Concept B (**DC Ripple**) SVG kit (`logo.svg`, `logo_mono.svg`, `logo_loading.svg`, `launcher_foreground.svg`), rendered `logo.png` & `launcher_foreground.png`, and regenerated Android adaptive launcher icons.
  - Added `flutter_svg`, 20 unified-stroke SVG icons in `assets/icons/`, `AppSvgIcon`, and SVG-backed `WashNowLogo`.
  - Verified `flutter analyze` (`No issues found!`) and `flutter test` (40/40 passed).
- **v3 Phase 5 (Motion System)**:
  - Added `flutter_animate` and `lib/core/motion.dart` (`AppMotion` tokens, `PressFeedback`, `StaggeredEntrance`, `CountUpNumber`, `LiveStepPulse`) with `MediaQuery.disableAnimationsOf` support.
  - Wired 1.2s Hero splash intro, 240ms `easeOutCubic` route transitions, button press scale, animated `StatusChip`, shimmer `LoadingSkeleton`, Dashboard count-ups + chart draw-in, Sales Report chart draw-in, and Tracking live step pulse.
  - Verified `flutter analyze` (`No issues found!`) and `flutter test` (40/40 passed).
- **v3 Phase 6 (Full-Screen Redesign Pass)**:
  - Replaced generic greeting copy on `HomePage`, added service SVG icons & unit-aware quantity steps (`1.0` pc / `0.5` kg) on `SelectServicePage`, removed redundant progress bar & pencil state on `OrderTrackingPage`, harmonized `DashboardPage` Total Sales & smooth line chart, synced bottom-nav SVG icons across customer tabs, and animated `EmptyState`s.
  - Verified `flutter analyze` (`No issues found!`) and `flutter test` (40/40 passed).

## Remaining (v3-firebase)
- **Phase 7**: Final check, update `docs/README.md` & `docs/SCREENSHOT_GUIDE.md`, changed/new screen list, and final report.
