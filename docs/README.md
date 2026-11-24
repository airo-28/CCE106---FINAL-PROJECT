# WashNow — DC Laundry Mobile App

WashNow is a full-featured, offline-first Flutter application developed for **DC Laundry**, a laundry service shop based in **Tulunan, Cotabato (North Cotabato), Philippines**.

The application fulfills all requirements outlined in Chapters 1 and 2 of the student research paper, providing both customer booking and tracking experiences alongside an administrative management console.

---

## 1. Quick Start & Execution

### Prerequisites
- **Flutter SDK**: 3.47.7 (Dart 3.13.5)
- **Java Development Kit**: JDK 17
- **Target Platform**: Android (Portrait mode)
- **Target Device**: Android Emulator — **Pixel 4 (API 34)**

### Launching on Pixel 4 (API 34)
To start the emulator and launch the app in mock mode with the floating Demo Menu:

```bash
# 1. Start the Pixel 4 API 34 emulator
emulator -avd Pixel_4_API34 &

# 2. Verify emulator is recognized
flutter devices

# 3. Run WashNow in mock mode with Demo Menu enabled
flutter run --dart-define=DEMO_MENU=true
```

To run all unit and widget tests:
```bash
flutter test
```

To verify code quality (zero warnings, zero errors):
```bash
flutter analyze
```

---

## 2. Demo Accounts

The app seeds realistic sample data on first run. Quick-fill credentials appear directly on the Login page in the expandable **Demo accounts** tile:

| Role | Email | Password | Seeded State / Purpose |
| :--- | :--- | :--- | :--- |
| **Customer** (Maria Santos) | `customer@washnow.demo` | `Demo1234` | 5 orders: 1 active in Washing, 1 Order Placed, 3 Completed (for reorder & tracking) |
| **New Customer** (Juan Dela Cruz) | `newuser@washnow.demo` | `Demo1234` | 0 orders — used specifically to capture the **Empty Order History Message** |
| **Admin** (DC Laundry Shop) | `admin@washnow.demo` | `Demo1234` | Manages 16 orders, schedule, customers, service catalog, and sales reporting |

---

## 3. Architecture & Project Structure

The project follows a clean repository and provider architecture, adhering to separation of concerns and interface-driven programming:

```
lib/
├── main.dart                  # App entry point
├── app.dart                   # MultiProvider setup, theme, MaterialApp & route wiring
├── core/
│   ├── config.dart            # AppConfig (mock toggle, student tag, delivery fee)
│   ├── theme.dart             # Material 3 light theme (DC Laundry blue & aqua)
│   ├── routes.dart            # Named route constants & onGenerateRoute generator
│   ├── validators.dart        # Regex validations for mobile (09XXXXXXXXX), email, password
│   └── formatters.dart        # Currency (₱ PHP), date, and time formatting (intl)
├── data/
│   ├── models/                # AppUser, Address, LaundryService, LaundryOrder
│   ├── repositories/          # Abstract contracts + Mock implementations with reactive Streams
│   └── services/
│       ├── business_rules.dart # Plain Dart pricing, status transition, and schedule logic
│       ├── psgc_service.dart   # Philippine Standard Geographic Code API service + fallback
│       └── seed_data.dart      # 16 orders, 10 customers, services, and Tulunan barangays
├── providers/                 # State management (ChangeNotifier with Provider)
│   ├── auth_provider.dart     # Authentication & saved addresses
│   ├── services_provider.dart # Services catalog & delivery fee
│   ├── order_draft_provider.dart # 3-step booking wizard draft state
│   ├── orders_provider.dart   # Customer orders & live tracking stream
│   └── admin_provider.dart    # Dashboard stats, walk-in orders, weight updates, PDF reports
├── features/
│   ├── auth/                  # Loading splash, Login, Register (with PSGC)
│   ├── customer/              # Dashboard, 3-step booking, Tracking, History, Profile
│   ├── admin/                 # Shell with responsive sidebar, Dashboard, Orders, Schedule, Reports
│   └── shared/                # App bar, status chips, Mock GCash checkout sheet
└── demo/
    └── demo_menu.dart         # Floating Demo Menu with 1-tap navigation to all 20 screens
```

---

## 4. Chapter 1 Feature Mapping

| Chapter 1 Feature Description | Implementation Files |
| :--- | :--- |
| **User Authentication & Authorization** | `lib/features/auth/login_page.dart`, `lib/features/auth/register_page.dart`, `lib/providers/auth_provider.dart`, `lib/data/repositories/mock_auth_repository.dart` |
| **Philippine Geographic Address Selection (PSGC)** | `lib/data/services/psgc_service.dart`, `assets/psgc/cotabato_snapshot.json`, `lib/features/auth/register_page.dart`, `lib/features/customer/profile_page.dart` |
| **Service Catalog & Dynamic Rates** | `lib/data/models/laundry_service.dart`, `lib/features/customer/home_page.dart`, `lib/features/admin/services_page.dart`, `lib/providers/services_provider.dart` |
| **Multi-Step Order Booking Wizard (3 Steps)** | `lib/features/customer/select_service_page.dart` (Step 1), `lib/features/customer/pickup_delivery_page.dart` (Step 2), `lib/features/customer/checkout_payment_page.dart` (Step 3), `lib/providers/order_draft_provider.dart` |
| **Scheduling & Time Restriction Rules** | `lib/data/services/business_rules.dart`, `lib/features/customer/pickup_delivery_page.dart` |
| **Mock GCash & Cash Payment Handling** | `lib/features/shared/mock_gcash_sheet.dart`, `lib/features/customer/checkout_payment_page.dart` |
| **Lottie Order Confirmation** | `lib/features/customer/order_confirmation_page.dart`, `assets/lottie/success.json` |
| **Live Order Tracking with Sequential Steps** | `lib/features/customer/order_tracking_page.dart`, `lib/features/admin/order_details_page.dart`, `lib/data/repositories/mock_orders_repository.dart` |
| **Order History & One-Tap Reordering** | `lib/features/customer/order_history_page.dart`, `lib/providers/order_draft_provider.dart` |
| **Customer Profile & Address Management** | `lib/features/customer/profile_page.dart`, `lib/providers/auth_provider.dart` |
| **Responsive Admin Shell (Drawer & Rail)** | `lib/features/admin/admin_shell.dart` |
| **Admin Analytics Dashboard with Charts** | `lib/features/admin/dashboard_page.dart`, `lib/providers/admin_provider.dart` |
| **Admin Order Management & Walk-in Orders** | `lib/features/admin/orders_page.dart`, `lib/features/admin/order_details_page.dart` |
| **Order Weighed Weight & Price Recalculation** | `lib/features/admin/order_details_page.dart`, `lib/data/services/business_rules.dart` |
| **Schedule Board (Grouped by Barangay & Time)** | `lib/features/admin/schedule_page.dart` |
| **Customer Directory & History Count** | `lib/features/admin/customers_page.dart`, `lib/data/repositories/mock_customers_repository.dart` |
| **Sales Analytics & PDF Report Generation** | `lib/features/admin/sales_report_page.dart` (using `pdf` and `printing`) |

---

## 5. Required Flutter Elements Compliance

Every mandatory Flutter widget is visibly integrated into the application:

| Required Flutter Widget | Visible Implementation Locations |
| :--- | :--- |
| **`Scaffold`** | Found on every major page: `LoginPage`, `RegisterPage`, `HomePage`, `SelectServicePage`, `PickupDeliveryPage`, `CheckoutPaymentPage`, `OrderConfirmationPage`, `OrderTrackingPage`, `OrderHistoryPage`, `ProfilePage`, `AdminShell`, `OrdersPage`, `OrderDetailsPage`, `SchedulePage`, `CustomersPage`, `ServicesPage`, `SalesReportPage`. |
| **`AppBar`** | `WashNowAppBar` on every screen; includes optional student name proof tag via `AppConfig.showStudentTag`. |
| **`ListView`** | `HomePage` ("Our Services"), `OrderHistoryPage`, `DashboardPage` (Recent Orders), `OrdersPage`, `SchedulePage`, `CustomersPage`, `ServicesPage`, `SalesReportPage`. |
| **`Card`** | Rounded 16px cards across service items, orders, stat cards, address lists, and summary recaps. |
| **`Form`** | `LoginPage`, `RegisterPage`, `SelectServicePage`, `_AddressFormSheet`, Walk-in dialog in `OrdersPage`, and Add/Edit Service in `ServicesPage`. |
| **`TextFormField`** | Mobile, email, password, address, weight, instructions, and search inputs throughout the application. |
| **`Stepper`** | `OrderTrackingPage` (vertical stepper tracking 5 status stages) and `OrderDetailsPage` (admin status stepper). |
| **`Navigator`** | Named route navigation driven by `Routes.onGenerateRoute` in `lib/core/routes.dart`. |
| **`showDatePicker`** | `PickupDeliveryPage` (scheduling pickup/delivery dates) and `showDateRangePicker` in `SalesReportPage`. |
| **`showTimePicker`** | `PickupDeliveryPage` (scheduling pickup/delivery times). |
| **`StreamBuilder`** | `HomePage` (active order listener), `OrderTrackingPage` (real-time live order updates), `OrderHistoryPage`, and `OrderDetailsPage`. |
| **`Provider`** | `MultiProvider` in `app.dart` injecting `AuthProvider`, `ServicesProvider`, `OrderDraftProvider`, `OrdersProvider`, and `AdminProvider`. |
| **`Lottie`** | `OrderConfirmationPage` (`Lottie.asset('assets/lottie/success.json')` with graceful icon fallback). |
