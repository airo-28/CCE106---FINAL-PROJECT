You are a senior Flutter engineer. Build a complete, runnable Flutter app called WashNow in the current workspace. The student's paper (Chapters 1 and 2) is already written, so the app must match it exactly. The student will run the app and screenshot every screen to paste into the paper, so the first priority is a polished UI with realistic sample data on every screen. Backend integration comes last.
1. Context
Business: DC Laundry, a small laundry shop in Tulunan, Cotabato (formerly North Cotabato), Philippines. Currency is Philippine peso (₱).
Users: Customers book a pickup or drop-off, pay, and track orders. The admin (shop owner or staff) manages orders, services, and reports.
Environment: MacBook, Android emulator Pixel 4, API 34, JDK 17. There is no physical phone. Target Android portrait. Check flutter doctor first and fix any setup problem before coding.
Course requirement: The app must visibly use these Flutter elements: Scaffold, AppBar, ListView, Card, Form, TextFormField, Stepper, Navigator (named routes with onGenerateRoute), showDatePicker, showTimePicker, StreamBuilder, Provider, and Lottie.
2. Hard rules
Build only what is listed here. Do not add features, screens, or packages that are not needed.
The app must run fully offline in mock mode (AppConfig.useMockData = true by default) with in-memory data that is exposed through Streams, so StreamBuilder screens update live.
Put all data access behind abstract repository interfaces (Auth, Services, Orders, Customers, Address). Mock implementations come first. Firebase implementations come in the last phase and are switched on by the same flag.
Do not commit secrets. Do not call real payment APIs.
Keep flutter analyze at zero errors and zero warnings. Handle loading, empty, and error states on every list screen.
Write short comments only where the logic is not obvious. The student must be able to explain the code in a defense.
Use git init and commit at the end of each phase with a clear message.
3. Packages
Run flutter pub add (latest compatible versions): provider, intl, fl_chart, lottie, http, shared_preferences, uuid, pdf, printing. Do not add Firebase packages until Phase 5.
4. Structure
lib/
  main.dart, app.dart
  core/        config, theme, routes, validators, money formatter
  data/        models/, repositories/ (abstract + mock + firebase), services/psgc_service.dart
  providers/   auth, services, order_draft, orders, admin
  features/    auth/, customer/, admin/, shared/
  demo/        demo_menu.dart
assets/        psgc/cotabato_snapshot.json, lottie/success.json
test/
docs/          README.md, SCREENSHOT_GUIDE.md, FIREBASE_SETUP.md
firestore.rules
5. Domain model and rules
AppUser: id, firstName, lastName, mobile, email, role (customer or admin), saved addresses.
Address: id, province, municipality, barangay, street, landmark.
LaundryService: id, name, description, rate, unit (kg or piece), icon key, isActive.
LaundryOrder: id, orderNo (format WN-0001), customer id/name/mobile, service snapshot (name, rate, unit), estimated quantity, final quantity (nullable), special instructions, pickupMethod (homePickup or dropOffAtShop), returnMethod (delivery or shopPickup), scheduledAt, address (nullable), deliveryFee, paymentMethod (gcash or cash), isPaid, status, statusHistory (status mapped to timestamp), createdAt, isWalkIn.
Statuses in order: Order Placed, Picked Up, Washing, Ready for Delivery, Completed.
Business rules (put them in plain Dart classes so they can be unit tested):
subtotal = rate * (finalQuantity ?? estimatedQuantity).
The delivery fee (default ₱30, editable by admin) is added only when returnMethod == delivery. Pickup from home is free.
total = subtotal + deliveryFee. Show estimated totals as "Estimated" and totals with a final quantity as "Final total".
Status can only move forward one step at a time. Skipping or going back is blocked.
Completing an unpaid order asks the admin for confirmation first.
Scheduling: past dates are not selectable. If the date is today and the chosen time has already passed, show an inline error and keep Next disabled until the schedule is valid.
Mobile numbers must match ^09\d{9}$. Passwords need at least 8 characters.
Mock GCash: a bottom sheet titled "Mock GCash Checkout" with Pay and Cancel buttons. Pay sets isPaid = true. Cancel returns to checkout with a message and the order is not paid.
6. Demo data (seed on first run)
Accounts:
Customer: customer@washnow.demo / Demo1234 (name: Maria Santos)
Customer with no orders, for the empty state: newuser@washnow.demo / Demo1234
Admin: admin@washnow.demo / Demo1234
Show these on the Login page in a small "Demo accounts" expandable tile so the student can sign in fast.
Services: Wash and Fold ₱50/kg, Wash and Iron ₱70/kg, Dry Cleaning ₱150/piece. All of these are sample rates.
Customers: about 8 Filipino names with mobile numbers and addresses in Tulunan, Cotabato.
Orders: about 16 orders over the last 14 days across all statuses, mixed GCash and cash, some paid and some unpaid, and 2 walk-in orders.
Maria Santos has 5 orders: one active order in Washing (shown on Home and used for the Tracking screen), one Order Placed, and three Completed (for Reorder and History).
Make sure the admin has at least 2 orders at Order Placed, 2 at Picked Up or Washing, and 1 at Ready for Delivery.
Addresses: Use the PSGC API (https://psgc.gitlab.io/api). First fetch the endpoints for provinces, cities-municipalities per province, and barangays per city-municipality, and confirm the real URL patterns by calling them. Cache results in memory and in shared_preferences. Bundle a snapshot of Cotabato province, Tulunan municipality, and its barangays in assets/psgc/cotabato_snapshot.json as an offline fallback. Do not type barangay names from memory. Take them from the API response.
7. Screens (20, each is one screenshot in the paper)
Use named routes. Each screen name below matches a placeholder in the paper exactly.
Customer
Loading Page: WashNow logo (laundry icon in a circle) and the tagline "Fresh laundry, picked up and delivered." for about 2.5 seconds, then goes to Login or Home depending on the saved session.
Login Page: email and password in a Form, password visibility toggle, Log In button, Register link, demo accounts tile. The role decides the next screen (customer to Home, admin to Admin Dashboard).
Register Page: first name, last name, mobile, email, password, confirm password, then the default address with Province, Municipality, and Barangay dropdowns (PSGC, each loading after the previous one is chosen), street, and landmark. Full validation.
Home Page (Customer Dashboard): greeting, active order card (order number, service, status chip, Track button), "Our Services" as a ListView of Cards (icon, name, description, rate), an extended "Book a Pickup" button, and a bottom NavigationBar with Home, Orders, Profile.
Select Service Page: step 1 of 3. Choose a service with Cards or radio tiles, quantity field that adapts to kg or pieces, special instructions, a live "Estimated total" bar, and Next.
Pickup and Delivery Page: step 2 of 3. SegmentedButtons for Home pickup or Drop-off at shop and for Delivery or Pickup at shop, date field using showDatePicker, time field using showTimePicker, the address section (saved address chooser plus PSGC dropdowns, street, landmark) shown when an address is needed, and Next.
Checkout and Payment Page: step 3 of 3. Order summary (service, estimated quantity, subtotal, delivery fee, total), schedule and address recap, payment method radio tiles (GCash, Cash on pickup or delivery), the note "Final amount is confirmed after your laundry is weighed.", and Place Order.
Order Confirmation Page: Lottie success animation (if the asset cannot be fetched, use an animated check icon but keep the lottie dependency), order number, summary, buttons Track Order and Back to Home.
Order Tracking Page: a vertical Stepper with the five statuses (hide the default controls), the current step highlighted, timestamps on completed steps, and below it the order details card (schedule, address, payment, total). Use StreamBuilder on the order stream so it updates live.
Order History Page: TabBar for Active and Past, ListView of order Cards (date, service, total, status chip). Completed orders show a Reorder button that opens Select Service pre-filled.
Empty Order History Message: illustration (icon-based), "No orders yet", and a Book a Pickup button. Visible when logged in as newuser@washnow.demo.
Profile Page: name, mobile, email, saved addresses list with add, edit, and remove (bottom sheet form), and a Log Out button.
Admin (use a shared admin shell with the sidebar. On phones, use a Drawer opened by a hamburger. On width of 600 or more, use a collapsible NavigationRail that shows only icons when collapsed.)
Layout Sidebar (Admin): "Hello, Admin" header, items Dashboard, Orders, Schedule, Customers, Services, Sales Reports, and Log Out. Capture it with the Drawer open over the Dashboard.
Dashboard Page (Admin): date range filter chips (Today, 7 days, 30 days), stat cards (New Orders, Pickups Today, In Progress, Ready for Delivery, Sales), a fl_chart line chart of sales, and a Recent Orders list.
Orders Page (Admin): search field, status filter chips, ListView of order Cards (order number, customer, service, schedule, status chip, payment chip), and an extended "Add Walk-in Order" button that opens a form (customer name, mobile, service, weight, save). Walk-in orders are saved as Picked Up with isWalkIn = true.
Order Details and Update Status Page (Admin): customer, service, schedule, address, a final weight field with Save (total recalculates), the status Stepper with a single "Move to next status" button (blocked rules apply), and a Mark as Paid button.
Pickup and Delivery Schedule Page (Admin): horizontal date selector, then ListView grouped by time and barangay showing pickups and deliveries for the day.
Customers Page (Admin): search field and ListView of customers with contact details, barangay, and order count.
Services Page (Admin): ListView of services with active switches, add and edit dialog (name, description, rate, unit), a delivery fee setting, and an archive action. Archived services disappear from the customer Home but remain in past orders.
Sales Report Page (Admin): date range picker, totals by service (bar chart), totals by payment method, a table of paid orders, and an Export button that generates a PDF with the pdf and printing packages.
8. Design
Material 3, light theme. Primary color fresh blue (#1976D2) with an aqua accent (#26C6DA), white surfaces, rounded 16 px cards, clear spacing, readable 16 px body text.
Consistent AppBar on every screen. Use a clean, simple style. No clutter.
Money format ₱1,234.00 with intl. Dates like Nov 24, 2026, 3:30 PM.
Status chips: Order Placed (grey), Picked Up (blue), Washing (aqua), Ready for Delivery (orange), Completed (green).
Add AppConfig.showStudentTag (default false). When true, show the student name in the AppBar subtitle of every screen. This is only for proof screenshots.
9. Screenshot support
Add a Demo Menu that is enabled with --dart-define=DEMO_MENU=true. It is a small floating button on every screen that opens a bottom sheet listing all 20 screens. Choosing one signs in as the right user, seeds the right state, and navigates straight to that screen (for example, the Tracking page with the Washing order, or the Empty History page as the new user). It also has a "Reset demo data" action.
Write docs/SCREENSHOT_GUIDE.md with a table of the 20 screens: name, how to reach it, which account to use, and what state it should show.
10. Tests
Add unit tests that map to the white-box test cases in the paper:
Price estimate (rate times quantity, delivery fee only for delivery, final quantity recalculation).
Status transitions (forward only, skip blocked).
Schedule validation (past date rejected, past time today rejected, valid future accepted).
Validators (mobile number, password, email).
One widget smoke test that opens the app and reaches the Login page.
Run flutter test and report the results.
11. Phases (stop after each phase, run on the Pixel 4 emulator, fix errors, commit)
Phase 0: Verify environment, flutter create (package name washnow, Android only is fine), add packages, set up theme, routes, folder structure.
Phase 1: Models, business rules, repository interfaces, mock repositories with Streams, seed data, PSGC service with cache and fallback, providers.
Phase 2: Customer screens 1 to 12 with full flow: register, login, book, schedule, checkout, mock GCash, confirmation, tracking, history, empty state, profile.
Phase 3: Admin screens 13 to 20. Status updates in the admin app must appear live on the customer's tracking screen (test this by changing status as admin, then switching to the customer account).
Phase 4: Demo Menu, unit tests, docs/README.md (architecture, how to run on Pixel 4 API 34, demo accounts, a table that maps each Chapter 1 feature to the files that implement it and lists where each required Flutter widget is used), and docs/SCREENSHOT_GUIDE.md. Run flutter analyze and flutter test.
Phase 5 (only after Phase 4 passes): Firebase implementations of the repositories (Firebase Authentication with a role field, Cloud Firestore for services, users, and orders with offline persistence, Firebase Cloud Messaging for status notifications). Write firestore.rules for role-based access: customers can read and write only their own orders, and admins can read and write everything. Write docs/FIREBASE_SETUP.md with the exact flutterfire configure steps. Keep useMockData = true as the default so the screenshots keep working.
12. Definition of done
The app launches on the Pixel 4 API 34 emulator and all 20 screens are reachable with the demo accounts.
The full flow works: register or log in, book an order, pay with mock GCash or cash, track it, then as admin move it through every status, mark it as paid, and see it on the Dashboard and Sales Report.
flutter analyze is clean and flutter test passes.
Finish with a short report: what was built, the commands to run it, any assumptions, and anything that could not be completed.
