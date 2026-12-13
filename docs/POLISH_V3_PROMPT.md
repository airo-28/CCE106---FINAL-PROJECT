You are a senior Flutter engineer and UI designer continuing WashNow (DC Laundry). First read memory-bank/ and docs/ (README.md, SCREENSHOT_GUIDE.md, MASTER_PROMPT.md). Work on branch v3-firebase; never push to main. Earlier rounds are done: 20 screens, polish-v2 design system, demo mode removed.

GOALS (professor feedback + my plan)
1. "The look is basic and plain": distinctive, polished design (unslop skill), new logo and icon set (logo-design skill), purposeful animation.
2. INVENTORY subsystem for the admin: track the supplies used while doing laundry (detergent, fabric conditioner, fragrance, bleach/stain remover, bags, hangers, etc.).
3. OPTIONAL CASHIER role.
4. Remove seed data and connect real Firebase (Auth + Firestore).

HARD RULES
- One phase at a time (sub-steps where marked). After each: flutter analyze = 0 issues, flutter test passes, update memory-bank/status.md and decisions.md, commit, then STOP, tell me what to check and any manual step I must do. Wait for "continue".
- Keep the existing 20 screens and route names. The ONLY new screens allowed are: Inventory, Inventory Item Details, Service Usage Setup. The cashier reuses admin screens. Keep required widgets visibly used: Scaffold, AppBar, ListView, Card, Form, TextFormField, Stepper, named routes with onGenerateRoute, showDatePicker, showTimePicker, StreamBuilder, Provider, Lottie.
- New packages allowed: flutter_animate and flutter_svg only (plus what Firebase already needs).
- No secrets in git. Add lib/firebase_options.dart and android/app/google-services.json to .gitignore and document in docs/FIREBASE_SETUP.md how to regenerate them with flutterfire configure.
- You cannot use my Firebase console. When a step needs me, STOP and give literal click-by-click steps. Never invent project IDs or config.
- Never invent real shop numbers: supply names, stock levels and usage amounts are entered by the admin in the app.
- Business logic goes in plain Dart classes with unit tests. Code stays simple, with short comments where non-obvious; I must explain it at my defense.
- If a skill is unavailable, tell me and apply its approach manually.

PERMISSIONS (build as a plain Dart class Permissions, unit tested; enforce in UI AND in firestore.rules)
- Customer: book and track own orders only.
- Cashier: create walk-in orders, enter final weight, mark paid, view all orders/schedule/customers, VIEW inventory. Cannot move order status, edit services or prices, manage inventory, or see sales reports/dashboard.
- Admin: everything.

PHASE 0: Audit and plan (NO code changes)
- unslop audit of Home, Select Service, Order Tracking and Admin Dashboard: concrete reasons it reads "basic and plain" (file + widget).
- Design direction under 200 words: personality, palette (finalized after the logo), bundled type pairing, 3 signature details, motion language.
- Technical plan for roles + inventory: data model, rules outline, files that change, and the 23-screen list. Wait for my approval.

PHASE 1: Firebase foundation
1. Pre-check: if lib/firebase_options.dart is missing, STOP and give me the literal flutterfire configure steps.
2. main.dart: await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform) before runApp, with a friendly error screen on failure. Fix docs/FIREBASE_SETUP.md (old Desktop path, hardcoded project id).
3. Verify android minSdk >= 23, applicationId matches google-services.json, and the google-services Gradle plugin is applied per current FlutterFire docs.
4. Remove seed data: delete SeedData from lib/ and every reference (users, passwords, orders, services, demo accounts, login-page demo text, docs). Mock repositories start EMPTY and are used only by tests; move fixtures into test/. Add first-run empty states: customers see "No services available yet"; admin sees "Add your first service" with a button.
5. Roles: add UserRole.cashier. Replace the three places that map role strings (firebase_auth_repository lines ~130 and ~150, firebase_customers_repository line ~44) with ONE shared mapper using a switch, defaulting safely to customer. Add the Permissions class. Login and Loading routing by role: customer to Home; admin and cashier to AdminShell (cashier lands on Orders).
6. Orders: add serviceId (nullable for old data) and inventoryDeducted (bool, default false) to LaundryOrder, mapping, and booking flow.
7. Fix FirebaseOrdersRepository.nextOrderNumber (collection('orders').count()+1 will be denied for customers under role rules and can duplicate): use a Firestore transaction on a counter doc (e.g. settings/orderCounter) with a rule allowing a signed-in user to raise it by exactly 1 and nothing else. Keep the WN-0001 format.
8. Rewrite firestore.rules. Role comes from users/{uid}.role read in Firestore, never from client-writable claims. Customers: read only their own orders; on create customerId == auth.uid, status == orderPlaced, isPaid == false, isWalkIn == false; never change status, isPaid, rates or role afterwards. Cashier: create walk-in orders (isWalkIn true, status pickedUp), update only finalQuantity and isPaid on orders, read orders/users(customers)/services/settings. Admin: full access; status may only move to the next step and only by admin. Services and settings: signed-in read, admin write. users: each person reads/writes only their own doc but cannot set or change role (self-registration is always 'customer'). Deny everything else.
9. Add firestore.indexes.json for watchCustomerOrders (where + orderBy), and firebase.json/.firebaserc so "firebase deploy --only firestore" works, or tell me to paste rules in the console Rules tab.
10. Write docs/DATA_MODEL.md. Give me the EXACT Firestore document and steps to create the first admin (an Auth user plus users/{uid} with role 'admin', strong real password). STOP until I confirm the admin works.
11. Offline persistence on. firebase_messaging is unused: do NOT implement FCM (needs paid Cloud Functions); remove the package and correct every doc claim unless I say otherwise.

PHASE 2: Inventory subsystem (stop after each sub-step)
Data (item's own unit, no conversions):
- inventoryItems/{id}: name, category (detergent, fabricConditioner, fragrance, bleachStain, packaging, other), unit (g, kg, ml, L, pcs), currentStock, reorderLevel, unitCost (optional, pesos per unit), isActive, createdAt.
- stockMovements/{id} (append-only ledger): itemId, type (restock | usage | adjustment | waste), quantityChange (signed), note, orderId/orderNo (optional), createdBy, createdAt.
- Service doc gets consumables: list of {itemId, quantity, basis: perServiceUnit | perOrder} (perServiceUnit = per kg or per piece of that service).
Rules: inventoryItems: staff (admin, cashier) read, admin write. stockMovements: staff read, admin create only, no update or delete.
2a. Data layer: models, abstract repository, Firebase implementation, in-memory fake for tests, plain Dart InventoryRules (consumption for an order, low-stock status OK/Low/Out), unit tests. Restock, adjust and waste write the movement and update currentStock in ONE transaction.
2b. Screens: Inventory (search, category chips, ListView of cards showing name, stock with unit, reorder level, status chip; Add Item button; empty state with name-only quick-add chips, stock 0); Inventory Item Details (current stock, movement history newest first, Restock and Adjust buttons; adjust requires a reason); Service Usage Setup, opened from each service on the Services page (add or remove consumables, quantity, basis, estimated supply cost per order if unitCost is set).
2c. Auto-deduction: when the admin moves an order to Washing, in ONE Firestore transaction change status AND deduct consumables (quantity x effective quantity for perServiceUnit, x 1 for perOrder), write usage movements, set inventoryDeducted = true. Never deduct twice. NEVER block the status change because stock is low: allow negative stock and show a warning. Services with no usage rules deduct nothing. Final-weight edits after deduction do not re-deduct (document as a known limitation). Add a Low Stock card to the Admin Dashboard and a "Supplies used" section (per item usage and estimated cost for the date range) to the Sales Report and its PDF. Add inventory rules and tests to docs/FIREBASE_TEST_CHECKLIST.md.

PHASE 3 (OPTIONAL: do only after I say "do cashier"): Cashier role UI
- AdminShell menu and routes filtered by Permissions (cashier: Orders, Schedule, Customers, Inventory view-only). Hide forbidden buttons in each page; rules remain the real security.
- Give me the exact steps and Firestore document to create a cashier account in the Firebase console. No in-app staff creation.
- Tests for Permissions and for role mapping (including that a cashier never maps to customer).

PHASE 4: Logo and icons (logo-design skill)
- Keep the original at assets/branding/logo_original.png. Brief: DC Laundry, Tulunan Cotabato, pickup-and-delivery laundry app; friendly, trustworthy, local; works at 16px and as an Android adaptive icon. Produce 3 distinct SVG concepts plus the concept sheet, then STOP so I can choose. Do not copy any reference logo from the skill's library.
- After I choose: SVG and transparent PNG, adaptive launcher icon (safe zone), loading mark, one-colour version; regenerate launcher icons; update the palette in theme.dart.
- One consistent custom icon set in assets/icons/ (services, bottom nav, empty states, status steps, and inventory categories) with the same stroke weight, rendered with flutter_svg. Keep Material icons for system controls.

PHASE 5: Motion system
- core/motion.dart with duration and curve tokens and a reduced-motion check (MediaQuery.disableAnimations skips animation).
- Add: logo intro that Heroes into Login; staggered list entrance (first load only); Tracking stepper progress with one "in progress" pulse; count-up numbers on the Dashboard; button press feedback; animated status chip colour change; Lottie success (keep); skeleton shimmer; chart draw-in; smooth page transitions.
- Each animation 400ms or less (logo intro 1.5s max); nothing blocks input; no infinite loops except the single pulse. Check on the Pixel 4 emulator for dropped frames.

PHASE 6: Redesign pass on ALL screens (customer, admin, and the new inventory screens) using the approved direction: hierarchy, spacing, illustration through shared widgets, polished animated empty states. Keep Drawer under 600px and NavigationRail at 600px or wider.

PHASE 7: Final check
- flutter analyze and flutter test; update docs/README.md and SCREENSHOT_GUIDE.md (real accounts, 23 screens); list every screen that changed or is new so I can retake paper screenshots; final report: what was built, commands, assumptions, anything not completed.