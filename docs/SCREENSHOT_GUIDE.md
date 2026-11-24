# WashNow — Screenshot Guide for Thesis Paper

This guide details exactly how to reach and capture each of the **20 screens** required for the student's paper screenshots.

> **Tip**: You can use the purple floating **Demo Menu** pill visible on every screen (or launch with `flutter run --dart-define=DEMO_MENU=true`) to jump directly into any screen with the correct demo account and sample data pre-seeded.

---

## 20 Screens Screenshot Mapping

| # | Screen Name in Paper | Account to Use | How to Reach Manually | Expected State & Details to Capture |
| :-: | :--- | :--- | :--- | :--- |
| **1** | **Loading Page** | None (Splash) | Launch the app. Screen displays for the first 2.5 seconds. | WashNow blue circular logo, "WashNow", "DC Laundry • Tulunan, Cotabato", tagline "Fresh laundry, picked up and delivered.", and loading spinner. |
| **2** | **Login Page** | Logged out | Wait for Loading Page or tap "Log Out" from Profile / Admin sidebar. | Email and password text fields, password visibility toggle, "Log In" button, "Register" link, and expandable "Demo accounts" card showing Maria Santos, Juan Dela Cruz, and Admin credentials. |
| **3** | **Register Page** | Logged out | On Login Page, tap "Register". | Personal information fields (name, mobile, email, password, confirm password) and Default Address section featuring PSGC dropdowns (Cotabato, Tulunan, Poblacion) + street/landmark inputs. |
| **4** | **Home Page (Customer Dashboard)** | `customer@washnow.demo` | Log in as Maria Santos. | "Hello, Maria! 👋", Active Order card showing order `WN-0001` (Wash and Fold) in **Washing** status with a "Track Order" button, "Our Services" list with pricing chips, and "Book a Pickup" floating button. |
| **5** | **Select Service Page** | `customer@washnow.demo` | On Home Page, tap "Book a Pickup" or any service card. | Step 1 of 3 banner. Service radio cards (Wash & Fold, Wash & Iron, Dry Cleaning), quantity increment/decrement buttons, special instructions box, and live "Estimated Subtotal" bottom bar. |
| **6** | **Pickup and Delivery Page** | `customer@washnow.demo` | From Select Service Page, tap "Next". | Step 2 of 3 banner. Segmented buttons for Home Pickup vs Drop-off, Delivery vs Shop Pickup, Date button (`showDatePicker`), Time button (`showTimePicker`), and saved address in Tulunan. |
| **7** | **Checkout and Payment Page** | `customer@washnow.demo` | From Pickup and Delivery Page, tap "Next". | Step 3 of 3 banner. Order summary card (service, quantity, subtotal, ₱30 delivery fee, total), schedule recap, payment method radios (GCash selected), and the warning note "Final amount is confirmed after your laundry is weighed." |
| **8** | **Order Confirmation Page** | `customer@washnow.demo` | Complete Checkout with Cash, or choose Screen 8 in Demo Menu. | Green animated check / Lottie success animation, "Order Placed Successfully!", order number `WN-0002`, full summary card, "Track Order", and "Back to Home" buttons. |
| **9** | **Order Tracking Page** | `customer@washnow.demo` | Tap "Track Order" on Home Page or Confirmation Page. | Vertical Stepper with 5 stages (Order Placed, Picked Up, **Washing** highlighted in blue/aqua with timestamp, Ready for Delivery, Completed), and order details card below. |
| **10** | **Order History Page** | `customer@washnow.demo` | Tap "Orders" tab in bottom navigation bar. | "Active Orders" and "Past Orders" TabBar. Past Orders tab displays completed orders with dates, payment status, and prominent "Reorder" buttons. |
| **11** | **Empty Order History Message** | `newuser@washnow.demo` | Log in as Juan Dela Cruz (`newuser@washnow.demo`), then tap "Orders" tab. | Laundry illustration icon, "No orders yet", message "Start by booking a pickup or drop-off for DC Laundry.", and "Book a Pickup" button. |
| **12** | **Profile Page** | `customer@washnow.demo` | Tap "Profile" tab in bottom navigation bar. | Customer avatar, Maria Santos, mobile, email, saved addresses list (Poblacion & La Esperanza, Tulunan) with Add/Edit/Delete icons, shop business hours card, and "Log Out" button. |
| **13** | **Layout Sidebar (Admin)** | `admin@washnow.demo` | Log in as Admin, then tap hamburger menu on AppBar. | Drawer overlay open over Dashboard showing "Hello, Admin", "DC Laundry Tulunan", and menu items: Dashboard, Orders, Schedule, Customers, Services, Sales Reports, and Log Out. |
| **14** | **Dashboard Page (Admin)** | `admin@washnow.demo` | Log in as Admin. | Date filter chips (Today, 7 Days, 30 Days), 4 stat cards (New Orders, Pickups Today, In Progress, Ready Delivery), Total Sales card, `fl_chart` Sales Trend line graph, and Recent Orders list. |
| **15** | **Orders Page (Admin)** | `admin@washnow.demo` | From Admin Drawer, tap "Orders". | Search bar, status filter chips (All, Order Placed, Picked Up, Washing, Ready for Delivery, Completed), order cards with status chips and PAID/UNPAID badges, and "+ Add Walk-in Order" floating button. |
| **16** | **Order Details and Update Status Page (Admin)** | `admin@washnow.demo` | On Orders Page, tap any order (e.g. `WN-0001`). | Customer contact details, address, editable Final Weighed Quantity field with "Save Weight" button, PAID badge with "Mark as Paid" action, and vertical Stepper with single "Move to next status" button. |
| **17** | **Pickup and Delivery Schedule Page (Admin)** | `admin@washnow.demo` | From Admin Drawer, tap "Schedule". | Horizontal day/date selector calendar ribbon, order count badge, and schedule tasks grouped chronologically by time and barangay (e.g., "9:00 AM • Brgy. Poblacion"). |
| **18** | **Customers Page (Admin)** | `admin@washnow.demo` | From Admin Drawer, tap "Customers". | Customer directory search field, total customer count header, customer cards showing name, mobile, email, Tulunan barangay, and total order count badges (e.g., "5 orders"). |
| **19** | **Services Page (Admin)** | `admin@washnow.demo` | From Admin Drawer, tap "Services". | Editable Delivery Fee card (₱30), "Add Service" button, service cards with active switches, Edit and Archive actions, rates, and descriptions. |
| **20** | **Sales Report Page (Admin)** | `admin@washnow.demo` | From Admin Drawer, tap "Sales Reports". | Date range picker button, "Export PDF" button, GCash revenue card, Cash revenue card, Total Sales card, `fl_chart` bar chart of revenue by service, and detailed paid orders DataTable. |

---

## Student Name Tag on Proof Screenshots

If your academic evaluator requires your name to be visible in the AppBar of every screen:
1. Open `lib/core/config.dart`.
2. Set `AppConfig.showStudentTag = true;`.
3. Set `AppConfig.studentName = 'Your Full Name - Section';`.
4. Hot reload or restart the app. Your name will now appear as a subtitle in every screen's AppBar.
