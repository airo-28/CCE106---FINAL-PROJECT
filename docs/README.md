# WashNow — DC Laundry Mobile App

WashNow is a Flutter application developed for **DC Laundry**, a laundry service shop based in **Tulunan, Cotabato (North Cotabato), Philippines**.

The application fulfills all requirements outlined in Chapters 1 and 2 of the student research paper, providing customer booking and live order tracking alongside an administrative and cashier management console backed by **Firebase Authentication** and **Cloud Firestore**.

---

## 1. Quick Start & Execution

### Prerequisites
- **Flutter SDK**: 3.47.7 (Dart 3.13.5)
- **Java Development Kit**: JDK 17
- **Target Platform**: Android (Portrait mode, `minSdk = 23`)
- **Target Device**: Android Emulator — **Pixel 4 (API 34)**

### Launching on Pixel 4 (API 34)
```bash
# 1. Start the Pixel 4 API 34 emulator
emulator -avd Pixel_4_API34 &

# 2. Verify emulator is recognized
flutter devices

# 3. Run WashNow (requires generated lib/firebase_options.dart & google-services.json)
flutter run
```

To run all unit and widget tests (uses empty in-memory mock/fake repositories):
```bash
flutter test
```

To verify code quality (zero warnings, zero errors):
```bash
flutter analyze
```

---

## 2. Firebase Accounts & Roles

WashNow connects to live Firebase Auth + Cloud Firestore (`AppConfig.useMockData = false`).
See [docs/FIREBASE_SETUP.md](FIREBASE_SETUP.md) for `flutterfire configure` and rules deployment, and [docs/DATA_MODEL.md](DATA_MODEL.md) for Firestore schemas.

| Role | How Account Is Created | Landing Screen & Access |
| :--- | :--- | :--- |
| **Customer** | Self-registration on the **Register** screen (`role: "customer"`) | **Home Page** — book pickups and track own orders only |
| **Cashier** | Created in Firebase Console (`role: "cashier"`) | **Manage Orders** — walk-ins, final weight, mark paid, schedule, customers, view-only inventory |
| **Admin** | Created in Firebase Console (`role: "admin"`) | **Admin Dashboard** — full access including status transitions, services, inventory management, and sales reports |

---

## 3. Architecture & Project Structure

```
lib/
├── main.dart                  # Firebase init (with offline persistence) + error screen
├── app.dart                   # MultiProvider setup, theme, MaterialApp & route wiring
├── core/
│   ├── config.dart            # AppConfig (useMockData = false, student tag, delivery fee)
│   ├── motion.dart            # AppMotion tokens, PressFeedback, StaggeredEntrance, CountUpNumber, LiveStepPulse
│   ├── theme.dart             # Material 3 light theme (DC Laundry navy, cobalt & aqua)
│   ├── routes.dart            # Named route constants & onGenerateRoute generator (23 screens)
│   ├── validators.dart        # Regex validations for mobile (09XXXXXXXXX), email, password
│   └── formatters.dart        # Currency (₱ PHP), date, and time formatting (intl)
├── data/
│   ├── models/                # AppUser, Address, LaundryService, LaundryOrder, InventoryItem, StockMovement
│   ├── repositories/          # Abstract contracts + Firebase implementations (+ empty Mock/Fake for tests)
│   └── services/
│       ├── business_rules.dart  # Plain Dart pricing, status transition, and schedule logic
│       ├── inventory_rules.dart # Plain Dart stock status & order consumption calculations
│       ├── permissions.dart     # Plain Dart RBAC capability checks (customer, cashier, admin)
│       └── psgc_service.dart    # Philippine Standard Geographic Code API service + fallback
├── providers/                 # AuthProvider, ServicesProvider, OrderDraftProvider, OrdersProvider, AdminProvider, InventoryProvider
├── features/
│   ├── auth/                  # Loading splash (Hero), Login, Register (with PSGC)
│   ├── customer/              # Dashboard, 3-step booking, Tracking, History, Profile
│   ├── admin/                 # Role-filtered AdminShell, Dashboard, Orders, Schedule, Customers, Services, Service Usage, Inventory, Item Details, Sales Reports
│   └── shared/                # AppBar, WashNowLogo (SVG), AppSvgIcon, cards, status chips, Mock GCash checkout sheet
```

---

## 4. Required Flutter Elements Compliance

| Required Flutter Widget | Visible Implementation Locations |
| :--- | :--- |
| **`Scaffold`** | Every major page across auth, customer, admin, and inventory screens. |
| **`AppBar`** | `WashNowAppBar` on every screen; includes optional student name proof tag via `AppConfig.showStudentTag`. |
| **`ListView`** | `HomePage`, `OrderHistoryPage`, `DashboardPage`, `OrdersPage`, `SchedulePage`, `CustomersPage`, `ServicesPage`, `InventoryPage`, `InventoryItemDetailsPage`, `ServiceUsageSetupPage`, `SalesReportPage`. |
| **`Card`** | Rounded 16px `AppCard`s across service items, orders, stat cards, inventory items, and summary recaps. |
| **`Form`** | `LoginPage`, `RegisterPage`, `SelectServicePage`, `_AddressFormSheet`, Walk-in dialog, Service form, Inventory dialogs. |
| **`TextFormField`** | Mobile, email, password, address, weight, quantity, stock, instructions, and search inputs. |
| **`Stepper`** | `OrderTrackingPage` (live vertical stepper with active pulse) and `OrderDetailsPage` (admin status stepper). |
| **`Navigator`** | Named route navigation driven by `Routes.onGenerateRoute` in `lib/core/routes.dart`. |
| **`showDatePicker`** | `PickupDeliveryPage` and `showDateRangePicker` in `SalesReportPage`. |
| **`showTimePicker`** | `PickupDeliveryPage`. |
| **`StreamBuilder`** | `HomePage`, `OrderTrackingPage`, `OrderHistoryPage`, `OrderDetailsPage`, `InventoryItemDetailsPage`. |
| **`Provider`** | `MultiProvider` in `app.dart` injecting `AuthProvider`, `ServicesProvider`, `OrderDraftProvider`, `OrdersProvider`, `AdminProvider`, and `InventoryProvider`. |
| **`Lottie`** | `OrderConfirmationPage` (`Lottie.asset('assets/lottie/success.json')`). |
