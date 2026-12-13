# WashNow — Firebase End-to-End Test Checklist

Use this checklist to verify live Firebase Auth, Cloud Firestore rules, and Inventory auto-deduction in the Firebase Console Rules Playground and on the Pixel 4 emulator.

---

## 1. Firestore Rules Playground Test Cases

Run these in **Firebase Console → Firestore Database → Rules → Rules Playground**.
Assume `services/svc1` exists with `{ rate: 50.0 }`, and `settings/deliveryFee` either does not exist (default `30.0`) or has `{ fee: 30.0 }`.

| # | Attack / Case | Auth `uid` & Role Doc | Method & Path | Request Data | Expected |
| :-: | :--- | :--- | :--- | :--- | :--- |
| **1** | Customer self-escalates role on create | `uid: u1` (no doc yet) | `create /users/u1` | `{ role: "admin" }` | **DENY** |
| **2** | Customer self-escalates role on update | `uid: u1` (`users/u1` has `role: "customer"`) | `update /users/u1` | `{ role: "cashier" }` | **DENY** |
| **3** | Customer creates cash order with `isPaid: true` | `uid: u1` (`role: "customer"`) | `create /orders/o1` | `{ customerId: "u1", status: "orderPlaced", isWalkIn: false, inventoryDeducted: false, estimatedQuantity: 3, finalQuantity: null, paymentMethod: "cash", isPaid: true, serviceId: "svc1", serviceRate: 50, returnMethod: "delivery", deliveryFee: 30 }` | **DENY** |
| **4** | Customer creates Mock GCash order with `isPaid: true` | `uid: u1` (`role: "customer"`) | `create /orders/o1` | Same as #3 with `paymentMethod: "gcash", isPaid: true` | **ALLOW** |
| **5** | Customer creates order with fake `serviceRate` or wrong `deliveryFee` | `uid: u1` (`role: "customer"`) | `create /orders/o1` | Same as #3 with `paymentMethod: "cash", isPaid: false, serviceRate: 1` (or `deliveryFee: 0` on `delivery`) | **DENY** |
| **6** | Customer updates own order (`status`, `isPaid`, `finalQuantity`, `inventoryDeducted`) | `uid: u1` (`role: "customer"`) | `update /orders/o1` (`customerId: "u1"`) | `{ status: "completed" }` | **DENY** |
| **7** | Customer reads another user's order, user doc, `inventoryItems`, or `stockMovements` | `uid: u1` (`role: "customer"`) | `get /orders/o2` (`customerId: "u2"`), `get /users/u2`, `get /inventoryItems/i1`, `get /stockMovements/m1` | — | **DENY** |
| **8** | Signed-in user with **NO** `users/{uid}` doc tries staff/admin actions | `uid: ghost` (no `users/ghost` doc) | `get /inventoryItems/i1` or `update /orders/o1` | — | **DENY** |
| **9** | Cashier creates walk-in with `inventoryDeducted: true` or fake `serviceRate` | `uid: c1` (`users/c1` has `role: "cashier"`) | `create /orders/w1` | `{ isWalkIn: true, status: "pickedUp", inventoryDeducted: true, estimatedQuantity: 2, finalQuantity: 2, serviceId: "svc1", serviceRate: 50 }` | **DENY** |
| **10** | Cashier updates anything except `finalQuantity` / `isPaid`, or writes `inventoryItems`/`services` | `uid: c1` (`role: "cashier"`) | `update /orders/o1` (`{ status: "washing" }`) or `create /inventoryItems/i1` | `{ status: "washing" }` | **DENY** |
| **11** | Admin tries to overwrite/delete `settings/orderCounter` (`lastNumber != current + 1`) | `uid: a1` (`users/a1` has `role: "admin"`) | `update /settings/orderCounter` (`lastNumber: 5` -> `2`) or `delete` | `{ lastNumber: 2 }` | **DENY** |
| **12** | Admin flips `inventoryDeducted` from `true` to `false` or skips status step | `uid: a1` (`role: "admin"`) | `update /orders/o1` (`inventoryDeducted: true`, `status: "pickedUp"`) | `{ status: "washing", inventoryDeducted: false }` (or `status: "completed"`) | **DENY** |
| **13** | Anyone updates or deletes `stockMovements` | `uid: a1` (`role: "admin"`) | `update /stockMovements/m1` or `delete /stockMovements/m1` | `{ note: "edited" }` | **DENY** |
| **14** | Signed-out user reads/writes anything, or anyone accesses unlisted collection | `auth: null` (or `uid: a1` on `/secrets/s1`) | `get /services/svc1` or `get /secrets/s1` | — | **DENY** |

---

## 2. Emulator End-to-End & Transaction Limit Tests (Pixel 4 API 34)

- [ ] **Customer self-registration**: Registers `users/{uid}` with `role: "customer"` and lands on **Home** (`"No services available yet"` if empty).
- [ ] **Admin setup**: Admin logs in, adds a service (`rate: 50`), and adds inventory items.
- [ ] **Mid-booking price change**: Customer reaches Checkout; Admin edits service rate in Console/another session; Customer taps **Place Order** -> sees `"Prices changed, please review and try again"` and refreshed rate.
- [ ] **Washing auto-deduction & 10-consumable transaction limit test**:
  1. Create 10 inventory items and link all **10 consumables** to one service on **Service Usage Setup**.
  2. Place an order for that service and advance it to **Picked Up**, then **Washing** as Admin.
  3. Verify whether the Firestore transaction succeeds (`1 + 2*10 = 21` writes, testing whether `users/{uid}` `get()` is deduplicated across the transaction or hits the 20-call limit).
- [ ] **Low / negative stock**: Moving to **Washing** when stock is insufficient succeeds (negative stock allowed) and shows a non-blocking warning.
- [ ] **No double deduction**: `inventoryDeducted` stays `true` and cannot be reset.
- [ ] **Cashier UI**: Cashier logs in -> lands on **Orders**, can create walk-in, set final weight, mark paid, view schedule/customers/inventory (no Restock/Adjust/Add Item buttons, no Dashboard/Services/Sales Reports).
