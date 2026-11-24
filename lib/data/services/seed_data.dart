import '../models/models.dart';

/// All demo/seed data for mock mode.
class SeedData {
  SeedData._();

  // ── Demo account credentials ──

  static const demoCustomerEmail = 'customer@washnow.demo';
  static const demoNewUserEmail = 'newuser@washnow.demo';
  static const demoAdminEmail = 'admin@washnow.demo';
  static const demoPassword = 'Demo1234';

  // ── User IDs ──

  static const customerUserId = 'user-maria';
  static const newUserId = 'user-newbie';
  static const adminUserId = 'user-admin';

  // ── Services ──

  static List<LaundryService> services() => [
        const LaundryService(
          id: 'svc-wash-fold',
          name: 'Wash and Fold',
          description: 'Regular wash with fabric softener, neatly folded.',
          rate: 50.0,
          unit: ServiceUnit.kg,
          iconKey: 'local_laundry_service',
        ),
        const LaundryService(
          id: 'svc-wash-iron',
          name: 'Wash and Iron',
          description: 'Washed and pressed for a crisp, fresh finish.',
          rate: 70.0,
          unit: ServiceUnit.kg,
          iconKey: 'iron',
        ),
        const LaundryService(
          id: 'svc-dry-clean',
          name: 'Dry Cleaning',
          description:
              'Professional dry cleaning for delicate fabrics and suits.',
          rate: 150.0,
          unit: ServiceUnit.piece,
          iconKey: 'dry_cleaning',
        ),
      ];

  // ── Addresses ──

  static List<Address> _tulunanAddresses() => const [
        Address(
          id: 'addr-1',
          province: 'Cotabato (North Cotabato)',
          municipality: 'Tulunan',
          barangay: 'Poblacion',
          street: '123 Rizal Street',
          landmark: 'Near Municipal Hall',
        ),
        Address(
          id: 'addr-2',
          province: 'Cotabato (North Cotabato)',
          municipality: 'Tulunan',
          barangay: 'La Esperanza',
          street: '45 Mabini Avenue',
          landmark: 'Beside sari-sari store',
        ),
        Address(
          id: 'addr-3',
          province: 'Cotabato (North Cotabato)',
          municipality: 'Tulunan',
          barangay: 'New Caridad',
          street: '78 Sampaguita Lane',
          landmark: 'Near barangay hall',
        ),
        Address(
          id: 'addr-4',
          province: 'Cotabato (North Cotabato)',
          municipality: 'Tulunan',
          barangay: 'Bagumbayan',
          street: '12 Mahogany Road',
          landmark: 'Across from chapel',
        ),
        Address(
          id: 'addr-5',
          province: 'Cotabato (North Cotabato)',
          municipality: 'Tulunan',
          barangay: 'Paraiso',
          street: '56 Narra Street',
          landmark: 'Near water tank',
        ),
        Address(
          id: 'addr-6',
          province: 'Cotabato (North Cotabato)',
          municipality: 'Tulunan',
          barangay: 'Banayal',
          street: '90 Acacia Drive',
          landmark: 'Near elementary school',
        ),
        Address(
          id: 'addr-7',
          province: 'Cotabato (North Cotabato)',
          municipality: 'Tulunan',
          barangay: 'New Panay',
          street: '34 Ilang-ilang Street',
          landmark: 'Near basketball court',
        ),
        Address(
          id: 'addr-8',
          province: 'Cotabato (North Cotabato)',
          municipality: 'Tulunan',
          barangay: 'Bual',
          street: '67 Daisy Lane',
          landmark: 'Near health center',
        ),
      ];

  // ── Users (customers) ──

  static List<AppUser> users() {
    final addrs = _tulunanAddresses();
    return [
      AppUser(
        id: customerUserId,
        firstName: 'Maria',
        lastName: 'Santos',
        mobile: '09171234567',
        email: demoCustomerEmail,
        role: UserRole.customer,
        savedAddresses: [addrs[0], addrs[1]],
      ),
      AppUser(
        id: newUserId,
        firstName: 'Juan',
        lastName: 'Dela Cruz',
        mobile: '09181234568',
        email: demoNewUserEmail,
        role: UserRole.customer,
        savedAddresses: [addrs[2]],
      ),
      AppUser(
        id: adminUserId,
        firstName: 'Admin',
        lastName: 'DC Laundry',
        mobile: '09191234569',
        email: demoAdminEmail,
        role: UserRole.admin,
        savedAddresses: [],
      ),
      AppUser(
        id: 'user-rosa',
        firstName: 'Rosa',
        lastName: 'Garcia',
        mobile: '09201234570',
        email: 'rosa@example.com',
        role: UserRole.customer,
        savedAddresses: [addrs[3]],
      ),
      AppUser(
        id: 'user-jose',
        firstName: 'Jose',
        lastName: 'Reyes',
        mobile: '09211234571',
        email: 'jose@example.com',
        role: UserRole.customer,
        savedAddresses: [addrs[4]],
      ),
      AppUser(
        id: 'user-ana',
        firstName: 'Ana',
        lastName: 'Cruz',
        mobile: '09221234572',
        email: 'ana@example.com',
        role: UserRole.customer,
        savedAddresses: [addrs[5]],
      ),
      AppUser(
        id: 'user-pedro',
        firstName: 'Pedro',
        lastName: 'Ramos',
        mobile: '09231234573',
        email: 'pedro@example.com',
        role: UserRole.customer,
        savedAddresses: [addrs[6]],
      ),
      AppUser(
        id: 'user-lucia',
        firstName: 'Lucia',
        lastName: 'Mendoza',
        mobile: '09241234574',
        email: 'lucia@example.com',
        role: UserRole.customer,
        savedAddresses: [addrs[7]],
      ),
      AppUser(
        id: 'user-carlos',
        firstName: 'Carlos',
        lastName: 'Torres',
        mobile: '09251234575',
        email: 'carlos@example.com',
        role: UserRole.customer,
        savedAddresses: [addrs[0]],
      ),
      AppUser(
        id: 'user-elena',
        firstName: 'Elena',
        lastName: 'Villanueva',
        mobile: '09261234576',
        email: 'elena@example.com',
        role: UserRole.customer,
        savedAddresses: [addrs[2]],
      ),
    ];
  }

  // ── Passwords map (email -> password) ──

  static Map<String, String> passwords() => {
        demoCustomerEmail: demoPassword,
        demoNewUserEmail: demoPassword,
        demoAdminEmail: demoPassword,
        'rosa@example.com': demoPassword,
        'jose@example.com': demoPassword,
        'ana@example.com': demoPassword,
        'pedro@example.com': demoPassword,
        'lucia@example.com': demoPassword,
        'carlos@example.com': demoPassword,
        'elena@example.com': demoPassword,
      };

  // ── Orders ──

  static List<LaundryOrder> orders() {
    final now = DateTime.now();
    final svcs = services();
    final addrs = _tulunanAddresses();

    // Helper to create a date relative to now
    DateTime daysAgo(int days, [int hour = 10, int minute = 0]) =>
        DateTime(now.year, now.month, now.day - days, hour, minute);

    DateTime daysFromNow(int days, [int hour = 10, int minute = 0]) =>
        DateTime(now.year, now.month, now.day + days, hour, minute);

    int orderCounter = 0;
    String nextNo() {
      orderCounter++;
      return 'WN-${orderCounter.toString().padLeft(4, '0')}';
    }

    // --- Maria's 5 orders ---

    // 1. Active: Washing (shown on Home + Tracking)
    final mariaWashing = LaundryOrder(
      id: 'order-maria-washing',
      orderNo: nextNo(), // WN-0001
      customerId: customerUserId,
      customerName: 'Maria Santos',
      customerMobile: '09171234567',
      serviceName: svcs[0].name,
      serviceRate: svcs[0].rate,
      serviceUnit: svcs[0].unitLabel,
      estimatedQuantity: 5.0,
      finalQuantity: 5.5,
      pickupMethod: PickupMethod.homePickup,
      returnMethod: ReturnMethod.delivery,
      scheduledAt: daysAgo(1, 9, 0),
      address: addrs[0],
      deliveryFee: 30.0,
      paymentMethod: PaymentMethod.gcash,
      isPaid: true,
      status: OrderStatus.washing,
      statusHistory: {
        OrderStatus.orderPlaced: daysAgo(1, 9, 0),
        OrderStatus.pickedUp: daysAgo(1, 10, 30),
        OrderStatus.washing: daysAgo(0, 8, 0),
      },
      createdAt: daysAgo(1, 9, 0),
    );

    // 2. Order Placed
    final mariaPlaced = LaundryOrder(
      id: 'order-maria-placed',
      orderNo: nextNo(), // WN-0002
      customerId: customerUserId,
      customerName: 'Maria Santos',
      customerMobile: '09171234567',
      serviceName: svcs[1].name,
      serviceRate: svcs[1].rate,
      serviceUnit: svcs[1].unitLabel,
      estimatedQuantity: 3.0,
      pickupMethod: PickupMethod.homePickup,
      returnMethod: ReturnMethod.delivery,
      scheduledAt: daysFromNow(1, 14, 0),
      address: addrs[1],
      deliveryFee: 30.0,
      paymentMethod: PaymentMethod.cash,
      isPaid: false,
      status: OrderStatus.orderPlaced,
      statusHistory: {
        OrderStatus.orderPlaced: daysAgo(0, 7, 0),
      },
      createdAt: daysAgo(0, 7, 0),
    );

    // 3-5. Three Completed orders
    final mariaCompleted1 = LaundryOrder(
      id: 'order-maria-comp1',
      orderNo: nextNo(), // WN-0003
      customerId: customerUserId,
      customerName: 'Maria Santos',
      customerMobile: '09171234567',
      serviceName: svcs[0].name,
      serviceRate: svcs[0].rate,
      serviceUnit: svcs[0].unitLabel,
      estimatedQuantity: 4.0,
      finalQuantity: 4.0,
      pickupMethod: PickupMethod.homePickup,
      returnMethod: ReturnMethod.delivery,
      scheduledAt: daysAgo(5, 10, 0),
      address: addrs[0],
      deliveryFee: 30.0,
      paymentMethod: PaymentMethod.gcash,
      isPaid: true,
      status: OrderStatus.completed,
      statusHistory: {
        OrderStatus.orderPlaced: daysAgo(5, 10, 0),
        OrderStatus.pickedUp: daysAgo(5, 11, 0),
        OrderStatus.washing: daysAgo(4, 8, 0),
        OrderStatus.readyForDelivery: daysAgo(4, 16, 0),
        OrderStatus.completed: daysAgo(3, 10, 0),
      },
      createdAt: daysAgo(5, 10, 0),
    );

    final mariaCompleted2 = LaundryOrder(
      id: 'order-maria-comp2',
      orderNo: nextNo(), // WN-0004
      customerId: customerUserId,
      customerName: 'Maria Santos',
      customerMobile: '09171234567',
      serviceName: svcs[1].name,
      serviceRate: svcs[1].rate,
      serviceUnit: svcs[1].unitLabel,
      estimatedQuantity: 2.5,
      finalQuantity: 2.5,
      pickupMethod: PickupMethod.dropOffAtShop,
      returnMethod: ReturnMethod.shopPickup,
      scheduledAt: daysAgo(8, 14, 0),
      deliveryFee: 0.0,
      paymentMethod: PaymentMethod.cash,
      isPaid: true,
      status: OrderStatus.completed,
      statusHistory: {
        OrderStatus.orderPlaced: daysAgo(8, 14, 0),
        OrderStatus.pickedUp: daysAgo(8, 14, 30),
        OrderStatus.washing: daysAgo(7, 8, 0),
        OrderStatus.readyForDelivery: daysAgo(7, 15, 0),
        OrderStatus.completed: daysAgo(6, 11, 0),
      },
      createdAt: daysAgo(8, 14, 0),
    );

    final mariaCompleted3 = LaundryOrder(
      id: 'order-maria-comp3',
      orderNo: nextNo(), // WN-0005
      customerId: customerUserId,
      customerName: 'Maria Santos',
      customerMobile: '09171234567',
      serviceName: svcs[2].name,
      serviceRate: svcs[2].rate,
      serviceUnit: svcs[2].unitLabel,
      estimatedQuantity: 3.0,
      finalQuantity: 3.0,
      pickupMethod: PickupMethod.homePickup,
      returnMethod: ReturnMethod.delivery,
      scheduledAt: daysAgo(12, 9, 0),
      address: addrs[0],
      deliveryFee: 30.0,
      paymentMethod: PaymentMethod.gcash,
      isPaid: true,
      status: OrderStatus.completed,
      statusHistory: {
        OrderStatus.orderPlaced: daysAgo(12, 9, 0),
        OrderStatus.pickedUp: daysAgo(12, 10, 0),
        OrderStatus.washing: daysAgo(11, 8, 0),
        OrderStatus.readyForDelivery: daysAgo(11, 16, 0),
        OrderStatus.completed: daysAgo(10, 10, 0),
      },
      createdAt: daysAgo(12, 9, 0),
    );

    // --- Other customers' orders (11 more = 16 total) ---

    // Rosa – Order Placed (admin needs 2 at Order Placed)
    final rosaPlaced = LaundryOrder(
      id: 'order-rosa-placed',
      orderNo: nextNo(), // WN-0006
      customerId: 'user-rosa',
      customerName: 'Rosa Garcia',
      customerMobile: '09201234570',
      serviceName: svcs[0].name,
      serviceRate: svcs[0].rate,
      serviceUnit: svcs[0].unitLabel,
      estimatedQuantity: 6.0,
      pickupMethod: PickupMethod.homePickup,
      returnMethod: ReturnMethod.delivery,
      scheduledAt: daysFromNow(1, 9, 0),
      address: addrs[3],
      deliveryFee: 30.0,
      paymentMethod: PaymentMethod.gcash,
      isPaid: true,
      status: OrderStatus.orderPlaced,
      statusHistory: {
        OrderStatus.orderPlaced: daysAgo(0, 6, 0),
      },
      createdAt: daysAgo(0, 6, 0),
    );

    // Jose – Picked Up
    final josePickedUp = LaundryOrder(
      id: 'order-jose-pickedup',
      orderNo: nextNo(), // WN-0007
      customerId: 'user-jose',
      customerName: 'Jose Reyes',
      customerMobile: '09211234571',
      serviceName: svcs[1].name,
      serviceRate: svcs[1].rate,
      serviceUnit: svcs[1].unitLabel,
      estimatedQuantity: 4.0,
      pickupMethod: PickupMethod.homePickup,
      returnMethod: ReturnMethod.delivery,
      scheduledAt: daysAgo(0, 8, 0),
      address: addrs[4],
      deliveryFee: 30.0,
      paymentMethod: PaymentMethod.cash,
      isPaid: false,
      status: OrderStatus.pickedUp,
      statusHistory: {
        OrderStatus.orderPlaced: daysAgo(1, 15, 0),
        OrderStatus.pickedUp: daysAgo(0, 9, 0),
      },
      createdAt: daysAgo(1, 15, 0),
    );

    // Ana – Washing
    final anaWashing = LaundryOrder(
      id: 'order-ana-washing',
      orderNo: nextNo(), // WN-0008
      customerId: 'user-ana',
      customerName: 'Ana Cruz',
      customerMobile: '09221234572',
      serviceName: svcs[0].name,
      serviceRate: svcs[0].rate,
      serviceUnit: svcs[0].unitLabel,
      estimatedQuantity: 7.0,
      finalQuantity: 7.5,
      pickupMethod: PickupMethod.homePickup,
      returnMethod: ReturnMethod.shopPickup,
      scheduledAt: daysAgo(1, 11, 0),
      address: addrs[5],
      deliveryFee: 0.0,
      paymentMethod: PaymentMethod.gcash,
      isPaid: true,
      status: OrderStatus.washing,
      statusHistory: {
        OrderStatus.orderPlaced: daysAgo(2, 10, 0),
        OrderStatus.pickedUp: daysAgo(1, 11, 0),
        OrderStatus.washing: daysAgo(0, 8, 0),
      },
      createdAt: daysAgo(2, 10, 0),
    );

    // Pedro – Ready for Delivery (admin needs 1 at Ready)
    final pedroReady = LaundryOrder(
      id: 'order-pedro-ready',
      orderNo: nextNo(), // WN-0009
      customerId: 'user-pedro',
      customerName: 'Pedro Ramos',
      customerMobile: '09231234573',
      serviceName: svcs[0].name,
      serviceRate: svcs[0].rate,
      serviceUnit: svcs[0].unitLabel,
      estimatedQuantity: 3.0,
      finalQuantity: 3.5,
      pickupMethod: PickupMethod.homePickup,
      returnMethod: ReturnMethod.delivery,
      scheduledAt: daysAgo(2, 10, 0),
      address: addrs[6],
      deliveryFee: 30.0,
      paymentMethod: PaymentMethod.cash,
      isPaid: false,
      status: OrderStatus.readyForDelivery,
      statusHistory: {
        OrderStatus.orderPlaced: daysAgo(3, 9, 0),
        OrderStatus.pickedUp: daysAgo(2, 10, 0),
        OrderStatus.washing: daysAgo(2, 14, 0),
        OrderStatus.readyForDelivery: daysAgo(1, 16, 0),
      },
      createdAt: daysAgo(3, 9, 0),
    );

    // Lucia – Completed
    final luciaCompleted = LaundryOrder(
      id: 'order-lucia-comp',
      orderNo: nextNo(), // WN-0010
      customerId: 'user-lucia',
      customerName: 'Lucia Mendoza',
      customerMobile: '09241234574',
      serviceName: svcs[1].name,
      serviceRate: svcs[1].rate,
      serviceUnit: svcs[1].unitLabel,
      estimatedQuantity: 5.0,
      finalQuantity: 5.0,
      pickupMethod: PickupMethod.dropOffAtShop,
      returnMethod: ReturnMethod.shopPickup,
      scheduledAt: daysAgo(6, 13, 0),
      deliveryFee: 0.0,
      paymentMethod: PaymentMethod.gcash,
      isPaid: true,
      status: OrderStatus.completed,
      statusHistory: {
        OrderStatus.orderPlaced: daysAgo(6, 13, 0),
        OrderStatus.pickedUp: daysAgo(6, 13, 30),
        OrderStatus.washing: daysAgo(5, 8, 0),
        OrderStatus.readyForDelivery: daysAgo(5, 15, 0),
        OrderStatus.completed: daysAgo(4, 10, 0),
      },
      createdAt: daysAgo(6, 13, 0),
    );

    // Carlos – Completed
    final carlosCompleted = LaundryOrder(
      id: 'order-carlos-comp',
      orderNo: nextNo(), // WN-0011
      customerId: 'user-carlos',
      customerName: 'Carlos Torres',
      customerMobile: '09251234575',
      serviceName: svcs[0].name,
      serviceRate: svcs[0].rate,
      serviceUnit: svcs[0].unitLabel,
      estimatedQuantity: 8.0,
      finalQuantity: 8.0,
      pickupMethod: PickupMethod.homePickup,
      returnMethod: ReturnMethod.delivery,
      scheduledAt: daysAgo(10, 10, 0),
      address: addrs[0],
      deliveryFee: 30.0,
      paymentMethod: PaymentMethod.cash,
      isPaid: true,
      status: OrderStatus.completed,
      statusHistory: {
        OrderStatus.orderPlaced: daysAgo(10, 10, 0),
        OrderStatus.pickedUp: daysAgo(10, 11, 0),
        OrderStatus.washing: daysAgo(9, 8, 0),
        OrderStatus.readyForDelivery: daysAgo(9, 16, 0),
        OrderStatus.completed: daysAgo(8, 10, 0),
      },
      createdAt: daysAgo(10, 10, 0),
    );

    // Elena – Order Placed (admin needs 2nd Order Placed)
    final elenaPlaced = LaundryOrder(
      id: 'order-elena-placed',
      orderNo: nextNo(), // WN-0012
      customerId: 'user-elena',
      customerName: 'Elena Villanueva',
      customerMobile: '09261234576',
      serviceName: svcs[2].name,
      serviceRate: svcs[2].rate,
      serviceUnit: svcs[2].unitLabel,
      estimatedQuantity: 2.0,
      pickupMethod: PickupMethod.dropOffAtShop,
      returnMethod: ReturnMethod.shopPickup,
      scheduledAt: daysFromNow(1, 11, 0),
      deliveryFee: 0.0,
      paymentMethod: PaymentMethod.cash,
      isPaid: false,
      status: OrderStatus.orderPlaced,
      statusHistory: {
        OrderStatus.orderPlaced: daysAgo(0, 8, 0),
      },
      createdAt: daysAgo(0, 8, 0),
    );

    // Rosa – Completed (another order)
    final rosaCompleted = LaundryOrder(
      id: 'order-rosa-comp',
      orderNo: nextNo(), // WN-0013
      customerId: 'user-rosa',
      customerName: 'Rosa Garcia',
      customerMobile: '09201234570',
      serviceName: svcs[0].name,
      serviceRate: svcs[0].rate,
      serviceUnit: svcs[0].unitLabel,
      estimatedQuantity: 3.0,
      finalQuantity: 3.0,
      pickupMethod: PickupMethod.homePickup,
      returnMethod: ReturnMethod.delivery,
      scheduledAt: daysAgo(7, 9, 0),
      address: addrs[3],
      deliveryFee: 30.0,
      paymentMethod: PaymentMethod.gcash,
      isPaid: true,
      status: OrderStatus.completed,
      statusHistory: {
        OrderStatus.orderPlaced: daysAgo(7, 9, 0),
        OrderStatus.pickedUp: daysAgo(7, 10, 0),
        OrderStatus.washing: daysAgo(6, 8, 0),
        OrderStatus.readyForDelivery: daysAgo(6, 16, 0),
        OrderStatus.completed: daysAgo(5, 10, 0),
      },
      createdAt: daysAgo(7, 9, 0),
    );

    // Walk-in 1: Pedro walk-in
    final walkIn1 = LaundryOrder(
      id: 'order-walkin-1',
      orderNo: nextNo(), // WN-0014
      customerId: 'user-pedro',
      customerName: 'Pedro Ramos',
      customerMobile: '09231234573',
      serviceName: svcs[0].name,
      serviceRate: svcs[0].rate,
      serviceUnit: svcs[0].unitLabel,
      estimatedQuantity: 4.0,
      finalQuantity: 4.0,
      pickupMethod: PickupMethod.dropOffAtShop,
      returnMethod: ReturnMethod.shopPickup,
      scheduledAt: daysAgo(3, 10, 0),
      deliveryFee: 0.0,
      paymentMethod: PaymentMethod.cash,
      isPaid: true,
      status: OrderStatus.completed,
      statusHistory: {
        OrderStatus.orderPlaced: daysAgo(3, 10, 0),
        OrderStatus.pickedUp: daysAgo(3, 10, 5),
        OrderStatus.washing: daysAgo(3, 10, 30),
        OrderStatus.readyForDelivery: daysAgo(3, 15, 0),
        OrderStatus.completed: daysAgo(3, 16, 0),
      },
      createdAt: daysAgo(3, 10, 0),
      isWalkIn: true,
    );

    // Walk-in 2: Ana walk-in
    final walkIn2 = LaundryOrder(
      id: 'order-walkin-2',
      orderNo: nextNo(), // WN-0015
      customerId: 'user-ana',
      customerName: 'Ana Cruz',
      customerMobile: '09221234572',
      serviceName: svcs[1].name,
      serviceRate: svcs[1].rate,
      serviceUnit: svcs[1].unitLabel,
      estimatedQuantity: 2.0,
      finalQuantity: 2.0,
      pickupMethod: PickupMethod.dropOffAtShop,
      returnMethod: ReturnMethod.shopPickup,
      scheduledAt: daysAgo(1, 14, 0),
      deliveryFee: 0.0,
      paymentMethod: PaymentMethod.cash,
      isPaid: true,
      status: OrderStatus.completed,
      statusHistory: {
        OrderStatus.orderPlaced: daysAgo(1, 14, 0),
        OrderStatus.pickedUp: daysAgo(1, 14, 5),
        OrderStatus.washing: daysAgo(1, 14, 30),
        OrderStatus.readyForDelivery: daysAgo(0, 10, 0),
        OrderStatus.completed: daysAgo(0, 11, 0),
      },
      createdAt: daysAgo(1, 14, 0),
      isWalkIn: true,
    );

    // Jose – Picked Up (another, admin needs 2 at Picked Up)
    final josePickedUp2 = LaundryOrder(
      id: 'order-jose-pickedup2',
      orderNo: nextNo(), // WN-0016
      customerId: 'user-jose',
      customerName: 'Jose Reyes',
      customerMobile: '09211234571',
      serviceName: svcs[0].name,
      serviceRate: svcs[0].rate,
      serviceUnit: svcs[0].unitLabel,
      estimatedQuantity: 5.0,
      pickupMethod: PickupMethod.homePickup,
      returnMethod: ReturnMethod.delivery,
      scheduledAt: daysAgo(0, 10, 0),
      address: addrs[4],
      deliveryFee: 30.0,
      paymentMethod: PaymentMethod.gcash,
      isPaid: true,
      status: OrderStatus.pickedUp,
      statusHistory: {
        OrderStatus.orderPlaced: daysAgo(1, 8, 0),
        OrderStatus.pickedUp: daysAgo(0, 10, 0),
      },
      createdAt: daysAgo(1, 8, 0),
    );

    return [
      mariaWashing,
      mariaPlaced,
      mariaCompleted1,
      mariaCompleted2,
      mariaCompleted3,
      rosaPlaced,
      josePickedUp,
      anaWashing,
      pedroReady,
      luciaCompleted,
      carlosCompleted,
      elenaPlaced,
      rosaCompleted,
      walkIn1,
      walkIn2,
      josePickedUp2,
    ];
  }
}
