# WashNow — Firestore Data Model

## Collections

### 1. `users/{uid}`
Stores user profile, role, and saved delivery addresses. Document ID matches the Firebase Auth `uid`.

| Field | Type | Notes |
| :--- | :--- | :--- |
| `firstName` | `string` | User's first name |
| `lastName` | `string` | User's last name |
| `mobile` | `string` | `09XXXXXXXXX` |
| `email` | `string` | Lowercase email matching Firebase Auth |
| `role` | `string` | `'customer' \| 'cashier' \| 'admin'` (self-registration is always `'customer'`) |
| `savedAddresses` | `array<map>` | Each item: `{ id, province, municipality, barangay, street, landmark }` |

### 2. `services/{serviceId}`
Laundry services offered by DC Laundry.

| Field | Type | Notes |
| :--- | :--- | :--- |
| `name` | `string` | e.g. `Wash & Fold` |
| `description` | `string` | Short service description |
| `rate` | `number` | Price per unit in PHP (`₱`) |
| `unit` | `string` | `'kg' \| 'piece'` |
| `iconKey` | `string` | Icon key identifier |
| `isActive` | `boolean` | Archived services have `isActive: false` |
| `consumables` | `array<map>` | Each item: `{ itemId, quantity, basis ('perServiceUnit' \| 'perOrder') }` |

### 3. `orders/{orderId}`
Customer and walk-in laundry orders.

| Field | Type | Notes |
| :--- | :--- | :--- |
| `orderNo` | `string` | Sequential `WN-0001` format |
| `customerId` | `string` | Auth `uid` for registered customers, or `walkin-...` for walk-ins |
| `customerName` | `string` | Customer full name |
| `customerMobile` | `string` | Customer mobile number |
| `serviceId` | `string?` | Nullable for legacy orders |
| `serviceName` | `string` | Snapshot of service name at booking |
| `serviceRate` | `number` | Snapshot of service rate at booking |
| `serviceUnit` | `string` | `'kg'` or `'piece'` |
| `estimatedQuantity` | `number` | Customer-estimated quantity |
| `finalQuantity` | `number?` | Weighed quantity entered by staff |
| `specialInstructions` | `string` | Optional care notes |
| `pickupMethod` | `string` | `'homePickup' \| 'dropOffAtShop'` |
| `returnMethod` | `string` | `'delivery' \| 'shopPickup'` |
| `scheduledAt` | `timestamp` | Scheduled pickup/drop-off date and time |
| `address` | `map?` | Snapshot `{ id, province, municipality, barangay, street, landmark }` or `null` |
| `deliveryFee` | `number` | Snapshot of delivery fee (`0` if `shopPickup`) |
| `paymentMethod` | `string` | `'gcash' \| 'cash'` |
| `isPaid` | `boolean` | Payment status |
| `status` | `string` | `'orderPlaced' \| 'pickedUp' \| 'washing' \| 'readyForDelivery' \| 'completed'` |
| `statusHistory` | `map<string, timestamp>` | Maps status name to timestamp |
| `createdAt` | `timestamp` | Order creation timestamp |
| `isWalkIn` | `boolean` | `true` for shop walk-in orders |
| `inventoryDeducted` | `boolean` | `false` by default; `true` once washing consumables are deducted |

> **Known Limitation**: Final-weight edits performed *after* an order has already moved to `washing` (`inventoryDeducted: true`) do not re-deduct or adjust inventory movements.

### 4. `settings/app`
| Field | Type | Notes |
| :--- | :--- | :--- |
| `deliveryFee` | `number` | Standard return delivery fee in PHP (default `30.0`) |

### 5. `settings/orderCounter`
| Field | Type | Notes |
| :--- | :--- | :--- |
| `lastNumber` | `number` | Monotonically incremented by `+1` in a transaction to generate `WN-0001` |

### 6. `inventoryItems/{itemId}`
| Field | Type | Notes |
| :--- | :--- | :--- |
| `name` | `string` | Supply item name |
| `category` | `string` | `'detergent' \| 'fabricConditioner' \| 'fragrance' \| 'bleachStain' \| 'packaging' \| 'other'` |
| `unit` | `string` | `'g' \| 'kg' \| 'ml' \| 'L' \| 'pcs'` |
| `currentStock` | `number` | Current stock in item's own unit (may go negative on usage) |
| `reorderLevel` | `number` | Low-stock threshold |
| `unitCost` | `number?` | Optional cost per unit in PHP (`₱`) |
| `isActive` | `boolean` | Active flag |
| `createdAt` | `timestamp` | Creation timestamp |

### 7. `stockMovements/{movementId}` (append-only ledger)
| Field | Type | Notes |
| :--- | :--- | :--- |
| `itemId` | `string` | Target `inventoryItems` document ID |
| `type` | `string` | `'restock' \| 'usage' \| 'adjustment' \| 'waste'` |
| `quantityChange` | `number` | Signed change (`+` restock, `-` usage/waste) |
| `note` | `string` | Reason or description |
| `orderId` | `string?` | Optional linked order ID |
| `orderNo` | `string?` | Optional linked order number |
| `createdBy` | `string` | Staff `uid` |
| `createdAt` | `timestamp` | Movement timestamp |
