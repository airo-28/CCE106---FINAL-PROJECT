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
- **Phase 7 (Final Check)**: `docs/README.md` and `docs/SCREENSHOT_GUIDE.md` updated earlier for the 23-screen app; `flutter analyze` and `flutter test` verified clean at that time.

## Design Passes Completed (v3-firebase, 2026-12-15 to 2026-12-20)
- **Customer screens (A1–A5, B1–B6) and cleanup**: tinted backgrounds, gradient heroes, white rounded cards with soft shadows, status-color rails, ripple motif, shared design-token pass, Tulunan-only addresses, centered Login, hero radius token.
- **Admin C1 (Manage Orders, `474033f`)**: compact status filter chips, clearer order cards with status rails, docked walk-in action.
- **Admin C2 (Dashboard, `588be0f`)**: gradient shop header, count-up stat cards, brand 7-day sales chart (reduced-motion aware), code-drawn empty illustrations, `StockStatusBadge`.
- **Admin C3 (Inventory + Item Details, `9e7cc91`)**: filter chips, status-rail stock cards, `StockLevelBar`, category icons, typed movement history, tidied Add Item / Restock / Adjust dialogs.
- **Admin C4 (remaining admin screens, `ee2a85c`)**: redesigned Order Details, Schedule, Customers, Services, Service Usage Setup, Sales Reports, and the AdminShell mobile drawer / navigation rail header (logo, role label). Hardened `StatusChip` with scale-down fitting so labels never overflow.
- **Invariants kept**: 23 screens and route names, existing packages only, no logic/data-model/business-rule changes, no edits to `firestore.rules` or generated Firebase config files.
- **Current verification (2026-12-20)**: `flutter analyze` — No issues found; `flutter test` — 85/85 passing. See `memory-bank/PROGRESS.md` for step-by-step commits and final report.

## Remaining
- Student-side: push `v3-firebase`, do manual Pixel 4 API 34 emulator verification of customer and admin screens, and retake paper screenshots (old screenshots predate the design passes).
- Student-side documentation: `docs/SCREENSHOT_GUIDE.md` and `docs/CHANGES_FOR_PAPER.md` are owned by the student; this pass intentionally did not edit them.
- Merge to `main` remains a student decision after verification.
