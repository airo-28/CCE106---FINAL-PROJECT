# WashNow — Screenshot Guide for Thesis Paper

This guide details how to capture all **23 screens** using live **Firebase Auth + Cloud Firestore** accounts (`AppConfig.useMockData = false`).

## Accounts Required
- **Customer (with orders)**: Self-registered via **Register** page (`role: "customer"`), after placing at least 1 active and 1 completed order.
- **New Customer (empty history)**: Newly registered customer account with 0 orders.
- **Admin**: Created in Firebase Console (`users/{uid}` with `role: "admin"`).
- **Cashier (optional)**: Created in Firebase Console (`users/{uid}` with `role: "cashier"`).

---

## 23 Screens Screenshot Mapping

| # | Screen Name | Account to Use | Manual Navigation (Exact Taps) | Expected State & Details to Capture |
| :-: | :--- | :--- | :--- | :--- |
| **1** | **Loading Page** | None (Splash) | Launch the app (captures during the first 1.2 seconds). | New **DC Ripple** SVG `WashNowLogo`, "WashNow", "DC Laundry • Tulunan, Cotabato", tagline, and loading spinner. |
| **2** | **Login Page** | Logged out | Wait 1.2s after launch, or tap **Log Out** from Profile / Admin sidebar. | Hero `WashNowLogo` header, Email & Password fields, **Log In** button, and **Register** link. |
| **3** | **Register Page** | Logged out | On Login Page, tap **Register**. | `WashNowLogo` header, Personal Info fields, and Default Address with PSGC dropdowns. |
| **4** | **Home Page (Customer Dashboard)** | Customer | Sign in as Customer. | `DC Laundry • Tulunan` header, Active Order card with **Track Order**, SVG service cards, and **Book a Pickup** FAB. |
| **5** | **Select Service Page** | Customer | Tap **Book a Pickup** or any service card. | Step 1 of 3 header, SVG service cards, unit-aware `-`/`+` quantity controls, instructions, and live Estimated Subtotal bar. |
| **6** | **Pickup and Delivery Page** | Customer | Tap **Next** from Select Service. | Step 2 of 3 header, Home Pickup/Shop Drop-off & Delivery/Shop Pickup toggles, Date & Time pickers, and saved address. |
| **7** | **Checkout and Payment Page** | Customer | Tap **Next** from Pickup and Delivery. | Step 3 of 3 header, Order Summary card with ticket divider, GCash/Cash radios, and Place Order button. |
| **8** | **Order Confirmation Page** | Customer | Tap **Place Order** on Checkout. | Lottie success animation, "Order Placed Successfully!", sequential `WN-XXXX` order number, and **Track Order** / **Back to Home**. |
| **9** | **Order Tracking Page** | Customer | Tap **Track Order** from Home or Confirmation. | Animated vertical `Stepper` with 5 stages, single live pulse on active step, and Order Information card. |
| **10** | **Order History Page** | Customer | Tap **Orders** tab (SVG icon) in bottom navigation. | **Active Orders** and **Past Orders** tabs with status chips and **Reorder** buttons. |
| **11** | **Empty Order History Message** | New Customer | Sign in as New Customer (0 orders) and tap **Orders** tab. | Animated `EmptyState` with custom `empty_orders` SVG illustration, "No active orders", and **Book a Pickup** button. |
| **12** | **Profile Page** | Customer | Tap **Profile** tab (SVG icon) in bottom navigation. | Customer details, Saved Addresses list with Add/Edit/Delete, DC Laundry shop hours card, and **Log Out** button. |
| **13** | **Layout Sidebar (Admin)** | Admin | Sign in as Admin and tap the top-left menu icon (phone portrait). | `Drawer` with `WashNowLogo`, `WashNow Admin`, and items: Dashboard, Orders, Schedule, Customers, Services, Inventory, Sales Reports, Log Out. |
| **14** | **Dashboard Page (Admin)** | Admin | Sign in as Admin. | Date filter chips, count-up KPI stat cards, Total Sales card, animated 7-day `LineChart`, **Low Stock Supplies** card, and Recent Orders. |
| **15** | **Orders Page (Admin)** | Admin / Cashier | Open Drawer and tap **Orders**. | Search bar, status filter chips, order cards, and **+ Walk-in Order** button. |
| **16** | **Order Details Page (Admin)** | Admin | Tap any order card on Orders Page. | Contact & address card, Final Weighed Quantity + **Save Weight**, **Mark as Paid**, and `Stepper` with **Move to next status** (auto-deducts supplies on Washing). |
| **17** | **Pickup and Delivery Schedule Page** | Admin / Cashier | Open Drawer and tap **Schedule**. | Horizontal day/date selector ribbon and schedule cards grouped by time and barangay. |
| **18** | **Customers Page (Admin)** | Admin / Cashier | Open Drawer and tap **Customers**. | Customer search field, total count, and customer cards with barangay and order count badge. |
| **19** | **Services Page (Admin)** | Admin | Open Drawer and tap **Services**. | Editable Delivery Fee card, **Add Service** button, and service cards with active switches, **Supplies** button, Edit, and Archive. |
| **20** | **Service Usage Setup Page** | Admin | On Services Page, tap **Supplies** on any service card. | Service header with estimated supply cost per order, linked consumables list, **Add Supply** dialog, and **Save Usage Setup** button. |
| **21** | **Inventory Page** | Admin / Cashier | Open Drawer and tap **Inventory**. | Search bar, category chips, supply cards with SVG category icons & `OK`/`Low`/`Out` chips, **Add Item** button (or quick-add 0-stock chips when empty). |
| **22** | **Inventory Item Details Page** | Admin / Cashier | Tap any item card on Inventory Page. | Current stock, status badge, reorder level, **Restock** & **Adjust** buttons (admin only), and newest-first movement history ledger. |
| **23** | **Sales Report Page (Admin)** | Admin | Open Drawer and tap **Sales Reports**. | Date range picker, **Export PDF**, GCash/Cash/Total cards, animated bar chart, **Supplies Used** section, and Paid Orders table. |

---

## Student Name Tag on Proof Screenshots
1. Open `lib/core/config.dart`.
2. Ensure `AppConfig.showStudentTag = true;` and `AppConfig.studentName` is set.
3. Hot restart the app.
