# WashNow — Architecture & Technical Decisions

- **2026-11-24 | Repository pattern (`Mock*` & `Firebase*` implementations)** — Decouples UI/providers from data sources via `Stream`-based contracts (`lib/data/repositories/`).
- **2026-11-24 | `provider` (`ChangeNotifier` + `MultiProvider`)** — Manages auth, services, booking draft, orders, and admin state (`lib/app.dart`).
- **2026-11-24 | Plain Dart `BusinessRules` & `Permissions`** — Isolates pricing, status transitions, schedule checks, and RBAC capabilities for fast unit tests (`lib/data/services/`).
- **2026-11-24 | PSGC API (`http`) + `shared_preferences` + JSON snapshot** — Caches Philippine geographic lookups with offline Cotabato fallback (`lib/data/services/psgc_service.dart`).
- **2026-11-24 | Named `Routes.onGenerateRoute` + `Routes.navigatorKey`** — Centralizes screen routing (`lib/core/routes.dart`).
- **2026-11-24 | Mock GCash sheet + `lottie` + `fl_chart`/`pdf`/`printing`** — Simulates e-wallet checkout, animated confirmation, analytics charts, and PDF sales reports.
- **2026-12-02 | Polish v2 Design System & Branding** — `AppColors`, `PlusJakartaSans`, `WashNowLogo`, `LaundryTicketDivider`, and 220ms route transitions (`lib/core/theme.dart`).
- **2026-12-03 | Demo Mode Removal** — Removed `lib/demo/`, `DemoMenuOverlay`, and demo login quick-fill (`polish-v2`).
- **2026-12-13 | Live Firebase Default & Seed Data Removal (v3 Phase 1)** — Removed `SeedData` from `lib/`, set `AppConfig.useMockData = false`, emptied mock repositories for tests only, removed unused `firebase_messaging`, enabled Firestore offline persistence, and gitignored generated Firebase config files.
- **2026-12-13 | Role-Based Access & Atomic Order Counter (v3 Phase 1)** — Added `UserRole.cashier` with shared `UserRole.fromString`, `Permissions` class, strict `firestore.rules` reading `users/{uid}.role`, `settings/orderCounter` transaction for `WN-0001` IDs, and `serviceId`/`inventoryDeducted` on `LaundryOrder`.
- **2026-12-13 | Inventory Data Layer & Append-Only Ledger (v3 Phase 2a)** — Added `InventoryItem` (item's own unit, no conversions), append-only `StockMovement` ledger, `ServiceConsumable` on `LaundryService`, plain Dart `InventoryRules`, and `FirebaseInventoryRepository` transactions updating `currentStock` + writing movements atomically.
- **2026-12-13 | Inventory UI Screens (v3 Phase 2b)** — Added `InventoryPage` (with quick-add 0-stock chips), `InventoryItemDetailsPage` (Restock & Adjust with required reason), and `ServiceUsageSetupPage` (opened from `ServicesPage`), routed through `AdminShell`.
- **2026-12-13 | Washing Auto-Deduction & Reporting (v3 Phase 2c)** — Moving an order to `Washing` atomically updates status, deducts service consumables (`inventoryDeducted = true`), records `usage` movements, and surfaces non-blocking low/negative stock warnings; post-Washing weight edits do not re-deduct.
- **2026-12-13 | Cashier Role UI Filtering (v3 Phase 3)** — `AdminShell` filters navigation and guards restricted routes via `Permissions`, and `OrderDetailsPage` hides status-advancement controls for `UserRole.cashier` (backed by `firestore.rules`).
