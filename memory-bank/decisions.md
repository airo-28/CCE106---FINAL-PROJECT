# WashNow — Architecture & Technical Decisions

- **2026-11-24 | Repository pattern (`Mock*` & `Firebase*` implementations)** — Decouples UI/providers from data sources via `Stream`-based contracts so mock and Firestore backends swap cleanly (`lib/data/repositories/`).
- **2026-11-24 | `provider` (`ChangeNotifier` + `MultiProvider`)** — Manages auth, services, booking draft, orders, and admin state with minimal boilerplate (`lib/app.dart`).
- **2026-11-24 | Mock-first toggle (`AppConfig.useMockData = true`) + `SeedData`** — Supports offline testing and demo/defense screenshots without live Firebase credentials (`lib/core/config.dart`, `docs/FIREBASE_SETUP.md`).
- **2026-11-24 | Plain Dart `BusinessRules` service** — Isolates pricing, forward-only status transitions, and schedule checks for fast Flutter-free unit tests (`lib/data/services/business_rules.dart`).
- **2026-11-24 | PSGC API (`http`) + `shared_preferences` + JSON snapshot** — Caches Philippine geographic lookups and falls back to `assets/psgc/cotabato_snapshot.json` when offline (`lib/data/services/psgc_service.dart`).
- **2026-11-24 | Named `Routes.onGenerateRoute` + `Routes.navigatorKey`** — Centralizes screen routing (`lib/core/routes.dart`).
- **2026-11-24 | Mock GCash sheet + `lottie` confirmation** — Simulates e-wallet checkout and animated confirmation without integrating a live payment gateway (`lib/features/shared/mock_gcash_sheet.dart`).
- **2026-11-24 | `fl_chart`, `pdf`, and `printing` for Admin** — Powers dashboard/sales analytics charts and printable PDF sales reports (`lib/features/admin/`).
- **2026-11-24 | Firebase Auth, Firestore, `firebase_messaging`, `firestore.rules`** — Prepared as the production backend for RBAC, real-time sync, and planned notifications.
- **2026-11-24 | `multiDexEnabled = true` on Android** — Supports Firebase plugin method counts in `android/app/build.gradle.kts`.
- **2026-12-02 | Polish v2 Design System (`AppColors`, `PlusJakartaSans`, shared UI primitives)** — Light-only theme derived from `assets/branding/logo.png`, 4px spacing grid, nested radii (`8/12/16/20`), offline `PlusJakartaSans`, and `LaundryTicketDivider` (`lib/core/theme.dart`, `lib/features/shared/`).
- **2026-12-02 | Branding & Launcher Icon (`WashNowLogo`, `flutter_launcher_icons`)** — Renders `assets/branding/logo.png` with `errorBuilder` fallback and Hero transitions (`washnow-logo`), plus Android adaptive icons and `"WashNow"` label (`pubspec.yaml`, `AndroidManifest.xml`).
- **2026-12-02 | Customer & Admin UI Consolidation** — Extracted `BookingStepHeader`, added 220ms `PageRouteBuilder` transitions (`routes.dart`), and standardized all 20 screens on shared design-system widgets.
- **2026-12-02 | Phase 5 Hardening (`MockOrdersRepository` `async*`, dialog disposal, submit locks)** — Emitted initial snapshots on mock order streams, extracted stateful dialogs for controller disposal, synced `ServicesProvider` delivery fee with `BusinessRules`, wired real 7-day sales to Dashboard chart, and added double-tap guards + `Form` validators (`test/phase5_correctness_test.dart`).
- **2026-12-03 | Demo Mode Removal (Phase 6)** — Removed `lib/demo/`, `DEMO_MENU` flag, `DemoMenuOverlay`, and Login demo quick-fill tile so the app launches cleanly without floating overlays while keeping `AppConfig.useMockData = true` and `AppConfig.showStudentTag = true`.
