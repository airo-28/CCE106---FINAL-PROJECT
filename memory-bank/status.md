# WashNow — Project Status

## Project Overview
WashNow is a Flutter mobile app for DC Laundry (Tulunan, Cotabato, Philippines) providing customer laundry booking, live order tracking, and an admin/cashier operations console backed by Firebase Auth and Cloud Firestore.

## Tech Stack
- **Flutter / Dart**: Flutter (verified via `flutter analyze` & `flutter test`), Dart SDK `^3.13.5`, Material 3
- **State & Architecture**: `provider` (`ChangeNotifier`), abstract repositories with `Stream`-based Firebase implementations (empty mock repositories for tests)
- **Backend**: `firebase_core`, `firebase_auth`, `cloud_firestore` (offline persistence enabled), `firestore.rules`, `firestore.indexes.json`
- **Fonts & Assets**: Offline `PlusJakartaSans`, `assets/branding/logo.png`, `assets/lottie/success.json`, `assets/psgc/cotabato_snapshot.json`
- **Packages**: `intl`, `fl_chart`, `lottie`, `http`, `shared_preferences`, `uuid`, `pdf`, `printing`, `cupertino_icons`, dev `flutter_launcher_icons`

## Done
- **v2 Phases 0–7**: 20 screens, `AppColors`/`PlusJakartaSans` design system, `WashNowLogo`, demo mode removed.
- **v3 Phase 0**: `unslop` audit of 4 key screens, design direction, and roles + inventory technical plan.
- **v3 Phase 1 (Firebase Foundation)**:
  - Enabled Firebase init + Firestore offline persistence in `main.dart` with friendly error screen; set `AppConfig.useMockData = false`; `minSdk = 23`; removed unused `firebase_messaging`.
  - Gitignored `lib/firebase_options.dart` & `android/app/google-services.json`; updated `docs/FIREBASE_SETUP.md` & wrote `docs/DATA_MODEL.md`.
  - Deleted `SeedData`; emptied mock repositories for tests; added first-run empty states on Customer Home & Admin Services.
  - Added `UserRole.cashier`, shared `UserRole.fromString` mapper, plain Dart `Permissions`, and role-based login/loading routing.
  - Added `serviceId` & `inventoryDeducted` to `LaundryOrder`; replaced `orders.count()` with atomic `settings/orderCounter` transaction.
  - Rewrote `firestore.rules` (strict RBAC + single-step transitions) and added `firestore.indexes.json` & `.firebaserc`.
  - Verified `flutter analyze` (`No issues found!`) and `flutter test` (31/31 passed).

## Remaining (v3-firebase)
- **Phase 2**: Inventory subsystem (models, repository, `InventoryRules`, 3 screens, Washing auto-deduction, Dashboard Low Stock, Sales Report Supplies Used).
- **Phase 3 (Optional)**: Cashier role UI filtering.
- **Phase 4–7**: New SVG logo + icon set, motion system, full-screen redesign pass, final docs & verification.
