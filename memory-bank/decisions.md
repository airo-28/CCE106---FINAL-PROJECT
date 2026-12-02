# WashNow — Architecture & Technical Decisions

- **2026-11-24 | Repository pattern (`Mock*` & `Firebase*` implementations)** — Decouples UI/providers from data sources via `Stream`-based contracts so mock and Firestore backends swap cleanly (`lib/data/repositories/`).
- **2026-11-24 | `provider` (`ChangeNotifier` + `MultiProvider`)** — Manages auth, services, booking draft, orders, and admin state with minimal boilerplate (`lib/app.dart`).
- **2026-11-24 | Mock-first toggle (`AppConfig.useMockData = true`) + `SeedData`** — Supports offline testing and demo/defense screenshots without live Firebase credentials (`lib/core/config.dart`, `docs/FIREBASE_SETUP.md`).
- **2026-11-24 | Plain Dart `BusinessRules` service** — Isolates pricing, forward-only status transitions, and schedule checks for fast Flutter-free unit tests (`lib/data/services/business_rules.dart`).
- **2026-11-24 | PSGC API (`http`) + `shared_preferences` + JSON snapshot** — Caches Philippine geographic lookups and falls back to `assets/psgc/cotabato_snapshot.json` when offline (`lib/data/services/psgc_service.dart`).
- **2026-11-24 | Named `Routes.onGenerateRoute` + `Routes.navigatorKey`** — Centralizes screen routing and gives `DemoMenuOverlay` reliable navigation context (`lib/core/routes.dart`).
- **2026-11-24 | Mock GCash sheet + `lottie` confirmation** — Simulates e-wallet checkout and animated confirmation without integrating a live payment gateway (`lib/features/shared/mock_gcash_sheet.dart`).
- **2026-11-24 | `fl_chart`, `pdf`, and `printing` for Admin** — Powers dashboard/sales analytics charts and printable PDF sales reports (`lib/features/admin/`).
- **2026-11-24 | Floating `DemoMenuOverlay` (`DEMO_MENU` flag)** — Enables 1-tap navigation to all 20 screens for demos and screenshot capture (`lib/demo/demo_menu.dart`).
- **2026-11-24 | Firebase Auth, Firestore, `firebase_messaging`, `firestore.rules`** — Prepared as the production backend for RBAC, real-time sync, and planned notifications (`TODO: confirm with me` on why Firebase over alternatives).
- **2026-11-24 | `multiDexEnabled = true` on Android** — Supports Firebase plugin method counts in `android/app/build.gradle.kts` (`TODO: confirm with me` on keeping `minSdk = flutter.minSdkVersion`).
