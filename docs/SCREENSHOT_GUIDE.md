# WashNow — Screenshot Guide for Thesis Paper

This guide details how to reach and capture each of the **20 screens** required for the student's paper screenshots manually in mock mode (`AppConfig.useMockData = true`).

## Seeded Accounts

| Role | Email | Password |
| :--- | :--- | :--- |
| **Customer (Active & Past Orders)** | `customer@washnow.demo` | `Demo1234` |
| **New Customer (Empty History)** | `newuser@washnow.demo` | `Demo1234` |
| **Admin (Shop Owner / Staff)** | `admin@washnow.demo` | `Demo1234` |

---

## 20 Screens Screenshot Mapping

| # | Screen Name in Paper | Account to Use | Manual Navigation (Exact Taps) | Expected State & Details to Capture |
| :-: | :--- | :--- | :--- | :--- |
| **1** | **Loading Page** | None (Splash) | Launch the app (captures during the first 2.5 seconds). | `WashNowLogo`, "WashNow", "DC Laundry • Tulunan, Cotabato", tagline, and loading spinner. |
| **2** | **Login Page** | Logged out | Wait 2.5s after app launch, or tap **Log Out** from Profile / Admin sidebar. | `WashNowLogo` header, Email and Password fields, password visibility toggle, **Log In** button, and **Register** link. |
| **3** | **Register Page** | Logged out | On Login Page, tap **Register**. | `WashNowLogo` header, Personal Information fields (name, mobile, email, password, confirm password), and Default Address section with PSGC dropdowns + street/landmark inputs. |
| **4** | **Home Page (Customer Dashboard)** | `customer@washnow.demo` | Enter `customer@washnow.demo` / `Demo1234` and tap **Log In**. | Header with `WashNowLogo` and "Hello, Maria!", Active Order card (`WN-0001` in **Washing** status with **Track Order** button), "Our Services" list, and **Book a Pickup** button. |
| **5** | **Select Service Page** | `customer@washnow.demo` | On Home Page, tap **Book a Pickup** (or tap any service card). | Step 1 of 3 header, service radio cards (`Wash & Fold`, `Wash & Iron`, `Dry Cleaning`), quantity `-`/`+` controls, special instructions input, and live "Estimated Subtotal" bottom bar. |
| **6** | **Pickup and Delivery Page** | `customer@washnow.demo` | From Select Service Page, select a service/quantity and tap **Next**. | Step 2 of 3 header, Home Pickup vs Shop Drop-off and Delivery vs Shop Pickup toggles, Date (`showDatePicker`) & Time (`showTimePicker`) selectors, and saved Tulunan address cards. |
| **7** | **Checkout and Payment Page** | `customer@washnow.demo` | From Pickup and Delivery Page, pick a future schedule/address and tap **Next**. | Step 3 of 3 header, Order Summary card with ticket divider (service, quantity, subtotal, delivery fee, total), schedule recap, GCash/Cash payment radios, and "Final amount is confirmed after your laundry is weighed." note. |
| **8** | **Order Confirmation Page** | `customer@washnow.demo` | On Checkout & Payment Page, select **Cash** (or complete **GCash** mock sheet) and tap **Place Order**. | Lottie success animation, "Order Placed Successfully!", order number (`WN-0017`), summary card, **Track Order** button, and **Back to Home** button. |
| **9** | **Order Tracking Page** | `customer@washnow.demo` | On Home Page (or Confirmation Page), tap **Track Order**. | Vertical `Stepper` with 5 stages (Order Placed, Picked Up, **Washing** active with timestamp, Ready for Delivery, Completed) and order details card below. |
| **10** | **Order History Page** | `customer@washnow.demo` | On Home Page, tap the **Orders** tab in the bottom navigation bar. | **Active Orders** and **Past Orders** tabs. Tap **Past Orders** to show completed orders with dates, payment status, and **Reorder** buttons. |
| **11** | **Empty Order History Message** | `newuser@washnow.demo` | Log out, log in as `newuser@washnow.demo` / `Demo1234`, then tap the **Orders** tab. | `EmptyState` showing laundry icon, "No active orders" / "No orders yet", guidance text, and **Book a Pickup** button. |
| **12** | **Profile Page** | `customer@washnow.demo` | Log in as `customer@washnow.demo`, then tap the **Profile** tab in the bottom navigation bar. | Customer avatar & details (Maria Santos, mobile, email), Saved Addresses list with Add/Edit/Delete actions, DC Laundry shop hours card, and **Log Out** button. |
| **13** | **Layout Sidebar (Admin)** | `admin@washnow.demo` | Log in as `admin@washnow.demo` / `Demo1234`, then tap the hamburger menu icon on the top-left of the AppBar (phone portrait). | Open `Drawer` showing `WashNowLogo`, "DC Laundry Admin", and navigation items: Dashboard, Orders, Schedule, Customers, Services, Sales Reports, and Log Out. |
| **14** | **Dashboard Page (Admin)** | `admin@washnow.demo` | Log in as `admin@washnow.demo` / `Demo1234`. | Date filter chips (Today, 7 Days, 30 Days), 4 KPI stat cards, Total Sales card, `fl_chart` 7-day Sales Trend line chart, and Recent Orders list. |
| **15** | **Orders Page (Admin)** | `admin@washnow.demo` | Open Admin Drawer and tap **Orders**. | Search bar, status filter chips (All, Order Placed, Picked Up, Washing, Ready for Delivery, Completed), order cards with status/payment chips, and **+ Walk-in Order** button. |
| **16** | **Order Details and Update Status Page (Admin)** | `admin@washnow.demo` | On Admin Orders Page, tap any order card (e.g., `WN-0001`). | Customer contact & address card, editable Final Weighed Quantity field with **Save Weight** button, Payment status with **Mark as Paid** action, and vertical `Stepper` with **Move to next status** button. |
| **17** | **Pickup and Delivery Schedule Page (Admin)** | `admin@washnow.demo` | Open Admin Drawer and tap **Schedule**. | Horizontal day/date selector ribbon, order count badge, and schedule cards grouped chronologically by time and barangay. |
| **18** | **Customers Page (Admin)** | `admin@washnow.demo` | Open Admin Drawer and tap **Customers**. | Customer search field, total customer count header, and customer cards showing name, mobile, email, Tulunan barangay, and order count badge. |
| **19** | **Services Page (Admin)** | `admin@washnow.demo` | Open Admin Drawer and tap **Services**. | Editable Delivery Fee card (`₱30`), **Add Service** button, and service cards with active switches, Edit, and Archive actions. |
| **20** | **Sales Report Page (Admin)** | `admin@washnow.demo` | Open Admin Drawer and tap **Sales Reports**. | Date range picker button, **Export PDF** button, GCash & Cash revenue cards, Total Sales card, `fl_chart` bar chart by service, and paid orders `DataTable`. |

---

## Student Name Tag on Proof Screenshots

To display your name in the AppBar subtitle of every screen:
1. Open `lib/core/config.dart`.
2. Ensure `AppConfig.showStudentTag = true;`.
3. Set `AppConfig.studentName = 'Your Full Name';`.
4. Hot restart the app.
