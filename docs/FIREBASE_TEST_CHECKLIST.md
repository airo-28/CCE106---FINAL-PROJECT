# WashNow — Firebase End-to-End Test Checklist

Use this checklist to verify live Firebase Auth, Cloud Firestore rules, and Inventory auto-deduction on the Pixel 4 emulator.

---

## 1. Authentication & Role Routing
- [ ] **Customer self-registration** creates Auth user + `users/{uid}` with `role: "customer"` and lands on **Home**.
- [ ] **Admin login** lands on **Admin Dashboard**.
- [ ] **Cashier login** *(if enabled)* lands on **Manage Orders**.

## 2. Customer Booking & Security Rules
- [ ] Customer sees `"No services available yet"` before admin adds services.
- [ ] Customer books an order: `orderNo` increments atomically via `settings/orderCounter` (`WN-0001`, `WN-0002`, ...).
- [ ] Customer can read **only** their own orders (`watchCustomerOrders`).
- [ ] Customer cannot modify `status`, `isPaid`, `serviceRate`, or `role` in Firestore.

## 3. Inventory Rules & Management
- [ ] **Admin** can create `inventoryItems` (or use quick-add 0-stock chips).
- [ ] **Admin** can **Restock** an item: `currentStock` increases and a `restock` `stockMovements` doc is created in one transaction.
- [ ] **Admin** can **Adjust / Waste** an item with a required reason: `currentStock` updates and an `adjustment`/`waste` movement is created.
- [ ] **Staff** (`admin`, `cashier`) can read `inventoryItems` and `stockMovements`; **cashier** cannot create/update/delete them (enforced by `firestore.rules`).
- [ ] `stockMovements` cannot be updated or deleted by anyone (append-only ledger).

## 4. Service Usage Setup & Washing Auto-Deduction
- [ ] **Admin** opens **Services → Supplies** and links consumables (`perServiceUnit` or `perOrder`) to a service.
- [ ] Moving an order to **Washing** atomically sets `status = 'washing'`, `inventoryDeducted = true`, deducts linked consumables, and writes `usage` `stockMovements` with `orderId` and `orderNo`.
- [ ] **Low / Negative Stock**: Moving to **Washing** when stock is low or insufficient **still succeeds** (stock may go negative) and displays a non-blocking low-stock warning.
- [ ] **No Double Deduction**: An order with `inventoryDeducted == true` never deducts a second time.
- [ ] **No Usage Rules**: A service with no consumables deducts nothing.
- [ ] **Dashboard & Sales Report**: Low-stock items appear on the Dashboard **Low Stock Supplies** card; `usage` movements appear under **Supplies Used** on the Sales Report screen and exported PDF.
