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

### 4. `settings/app`
| Field | Type | Notes |
| :--- | :--- | :--- |
| `deliveryFee` | `number` | Standard return delivery fee in PHP (default `30.0`) |

### 5. `settings/orderCounter`
| Field | Type | Notes |
| :--- | :--- | :--- |
| `lastNumber` | `number` | Monotonically incremented by `+1` in a transaction to generate `WN-0001` |
