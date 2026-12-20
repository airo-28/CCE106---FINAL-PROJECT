import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/features/admin/admin_shell.dart';
import 'package:washnow/features/admin/customers_page.dart';
import 'package:washnow/features/admin/order_details_page.dart';
import 'package:washnow/features/admin/sales_report_page.dart';
import 'package:washnow/features/admin/schedule_page.dart';
import 'package:washnow/features/admin/service_usage_setup_page.dart';
import 'package:washnow/features/admin/services_page.dart';
import 'package:washnow/providers/admin_provider.dart';
import 'package:washnow/providers/auth_provider.dart';
import 'package:washnow/providers/inventory_provider.dart';
import 'package:washnow/providers/orders_provider.dart';
import 'package:washnow/providers/services_provider.dart';

const _adminUser = AppUser(
  id: 'admin-1',
  firstName: 'DC',
  lastName: 'Admin',
  mobile: '09170000000',
  email: 'admin@example.com',
  role: UserRole.admin,
);

const _customerMaria = AppUser(
  id: 'cust-1',
  firstName: 'Maria',
  lastName: 'Santos',
  mobile: '09171234567',
  email: 'maria@example.com',
  role: UserRole.customer,
  savedAddresses: [
    Address(
      id: 'addr-1',
      province: 'Cotabato',
      municipality: 'Tulunan',
      barangay: 'Poblacion',
      street: 'Rizal St',
      landmark: 'Near plaza',
    ),
    Address(
      id: 'addr-2',
      province: 'Cotabato',
      municipality: 'Tulunan',
      barangay: 'New Cebu',
      street: 'Mabini St',
    ),
  ],
);

const _customerPedro = AppUser(
  id: 'cust-2',
  firstName: 'Pedro',
  lastName: 'Reyes',
  mobile: '09170000002',
  email: 'pedro@example.com',
  role: UserRole.customer,
);

LaundryOrder _order({
  required String id,
  required String orderNo,
  required DateTime createdAt,
  required OrderStatus status,
  DateTime? scheduledAt,
  bool isPaid = false,
  double rate = 50,
  double quantity = 2,
  double? finalQuantity,
  double deliveryFee = 0,
  PaymentMethod paymentMethod = PaymentMethod.cash,
  PickupMethod pickupMethod = PickupMethod.homePickup,
  ReturnMethod returnMethod = ReturnMethod.delivery,
  Address? address,
  String customerName = 'Maria Santos',
  String customerMobile = '09171234567',
  String serviceName = 'Wash & Fold',
  Map<OrderStatus, DateTime>? statusHistory,
}) {
  return LaundryOrder(
    id: id,
    orderNo: orderNo,
    customerId: 'cust-1',
    customerName: customerName,
    customerMobile: customerMobile,
    serviceId: 'svc-1',
    serviceName: serviceName,
    serviceRate: rate,
    serviceUnit: 'kg',
    estimatedQuantity: quantity,
    finalQuantity: finalQuantity,
    pickupMethod: pickupMethod,
    returnMethod: returnMethod,
    scheduledAt: scheduledAt ?? createdAt,
    address: address,
    deliveryFee: deliveryFee,
    paymentMethod: paymentMethod,
    isPaid: isPaid,
    status: status,
    statusHistory: statusHistory ?? {OrderStatus.orderPlaced: createdAt},
    createdAt: createdAt,
  );
}

void _setSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
}

Future<({AuthProvider auth, MockAuthRepository authRepo})> _staffAuth(
  WidgetTester tester, {
  List<AppUser> extraUsers = const [],
}) async {
  final authRepo = MockAuthRepository(
    initialUsers: [_adminUser, ...extraUsers],
    initialPasswords: const {'admin@example.com': 'Password123'},
  );
  final auth = AuthProvider(authRepository: authRepo);
  await tester.runAsync(() => auth.login('admin@example.com', 'Password123'));
  return (auth: auth, authRepo: authRepo);
}

void main() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  testWidgets('C4 OrderDetailsPage renders at 360x640 and 412x915', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final auth = await _staffAuth(tester);
    final order = _order(
      id: 'o1',
      orderNo: 'WN-2001',
      createdAt: now,
      status: OrderStatus.washing,
      finalQuantity: 3.5,
      deliveryFee: 30,
      address: const Address(
        id: 'addr-1',
        province: 'Cotabato',
        municipality: 'Tulunan',
        barangay: 'Poblacion',
        street: 'Rizal St',
        landmark: 'Near plaza',
      ),
      statusHistory: {
        OrderStatus.orderPlaced: now.subtract(const Duration(hours: 5)),
        OrderStatus.pickedUp: now.subtract(const Duration(hours: 4)),
        OrderStatus.washing: now.subtract(const Duration(hours: 2)),
      },
    );

    for (final size in const [Size(360, 640), Size(412, 915)]) {
      _setSize(tester, size);
      final ordersRepo = MockOrdersRepository(initialOrders: [order]);
      final servicesRepo = MockServicesRepository();
      final customersRepo = MockCustomersRepository(auth.authRepo, ordersRepo);
      addTearDown(() {
        ordersRepo.dispose();
        servicesRepo.dispose();
      });

      await tester.pumpWidget(
        MultiProvider(
          key: ValueKey('order-details-$size'),
          providers: [
            ChangeNotifierProvider.value(value: auth.auth),
            ChangeNotifierProvider(
              create: (_) => OrdersProvider(ordersRepository: ordersRepo),
            ),
            ChangeNotifierProvider(
              create: (_) => AdminProvider(
                ordersRepository: ordersRepo,
                customersRepository: customersRepo,
                servicesRepository: servicesRepo,
              ),
            ),
          ],
          child: const MaterialApp(home: OrderDetailsPage(orderId: 'o1')),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Order details'), findsOneWidget);
      expect(find.text('WN-2001'), findsOneWidget);
      expect(find.text('Maria Santos'), findsOneWidget);
      expect(find.text('Washing'), findsWidgets);
      expect(find.text('Service & Weight Adjustment'), findsOneWidget);
      expect(find.text('Save Weight'), findsOneWidget);
      expect(find.text('Mark as Paid'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -1200));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Update Order Status'), findsOneWidget);
      expect(
        find.text('Move to next status: "Ready for Delivery"'),
        findsOneWidget,
      );
    }
  });

  testWidgets('C4 SchedulePage renders tasks at 360x640 and 412x915', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final orders = [
      _order(
        id: 's1',
        orderNo: 'WN-3001',
        createdAt: now,
        scheduledAt: DateTime(today.year, today.month, today.day, 9),
        status: OrderStatus.orderPlaced,
        address: const Address(
          id: 'addr-1',
          province: 'Cotabato',
          municipality: 'Tulunan',
          barangay: 'Poblacion',
          street: 'Rizal St',
          landmark: 'Near plaza',
        ),
        deliveryFee: 30,
      ),
      _order(
        id: 's2',
        orderNo: 'WN-3002',
        createdAt: now,
        scheduledAt: DateTime(today.year, today.month, today.day, 10),
        status: OrderStatus.readyForDelivery,
        pickupMethod: PickupMethod.dropOffAtShop,
        returnMethod: ReturnMethod.shopPickup,
        address: null,
        customerName: 'Pedro Reyes',
        customerMobile: '09170000002',
        serviceName: 'Dry Cleaning',
      ),
    ];

    for (final size in const [Size(360, 640), Size(412, 915)]) {
      _setSize(tester, size);
      final authRepo = MockAuthRepository();
      final ordersRepo = MockOrdersRepository(initialOrders: orders);
      final servicesRepo = MockServicesRepository();
      final customersRepo = MockCustomersRepository(authRepo, ordersRepo);
      addTearDown(() {
        ordersRepo.dispose();
        servicesRepo.dispose();
      });

      await tester.pumpWidget(
        MultiProvider(
          key: ValueKey('schedule-$size'),
          providers: [
            ChangeNotifierProvider(
              create: (_) => AdminProvider(
                ordersRepository: ordersRepo,
                customersRepository: customersRepo,
                servicesRepository: servicesRepo,
              ),
            ),
          ],
          child: const MaterialApp(home: SchedulePage()),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Tulunan operations'), findsOneWidget);
      expect(find.text('2 scheduled tasks'), findsOneWidget);
      expect(find.text('9:00 AM • Brgy. Poblacion'), findsOneWidget);
      expect(find.text('WN-3001'), findsOneWidget);
      expect(find.text('Order Placed'), findsOneWidget);

      await tester.drag(find.byType(ListView).last, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('10:00 AM • At DC Laundry Shop'), findsOneWidget);
      expect(find.text('WN-3002'), findsOneWidget);
    }
  });

  testWidgets(
    'C4 CustomersPage renders cards and sheet at 360x640 and 412x915',
    (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final customerOrder = _order(
        id: 'c1',
        orderNo: 'WN-4001',
        createdAt: now,
        status: OrderStatus.completed,
        customerName: 'Maria Santos',
      );

      for (final size in const [Size(360, 640), Size(412, 915)]) {
        _setSize(tester, size);
        final authRepo = MockAuthRepository(
          initialUsers: const [_customerMaria, _customerPedro],
        );
        final ordersRepo = MockOrdersRepository(initialOrders: [customerOrder]);
        final servicesRepo = MockServicesRepository();
        final customersRepo = MockCustomersRepository(authRepo, ordersRepo);
        addTearDown(() {
          ordersRepo.dispose();
          servicesRepo.dispose();
        });

        await tester.pumpWidget(
          MultiProvider(
            key: ValueKey('customers-$size'),
            providers: [
              ChangeNotifierProvider(
                create: (_) => AdminProvider(
                  ordersRepository: ordersRepo,
                  customersRepository: customersRepo,
                  servicesRepository: servicesRepo,
                ),
              ),
            ],
            child: const MaterialApp(home: CustomersPage()),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Customer Directory'), findsOneWidget);
        expect(find.text('2 Registered Customers'), findsOneWidget);
        expect(find.text('Maria Santos'), findsOneWidget);
        expect(find.text('Pedro Reyes'), findsOneWidget);
        expect(find.text('Brgy. Poblacion, Tulunan'), findsOneWidget);

        await tester.tap(find.text('Maria Santos'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Saved Addresses in Tulunan'), findsOneWidget);
        expect(
          find.text(
            'Rizal St, Landmark: Near plaza, Brgy. Poblacion, Tulunan, Cotabato',
          ),
          findsOneWidget,
        );
        expect(find.text('Close'), findsOneWidget);

        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('C4 ServicesPage renders catalog at 360x640 and 412x915', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const services = [
      LaundryService(
        id: 'svc-1',
        name: 'Wash & Fold',
        description:
            'Wash, dry, and neatly fold everyday clothes priced by weight.',
        rate: 50,
        unit: ServiceUnit.kg,
        iconKey: 'local_laundry_service',
        consumables: [
          ServiceConsumable(
            itemId: 'inv-1',
            quantity: 0.05,
            basis: ConsumableBasis.perServiceUnit,
          ),
        ],
      ),
      LaundryService(
        id: 'svc-2',
        name: 'Dry Cleaning',
        description: 'Gentle cleaning for formal wear and delicate fabrics.',
        rate: 120,
        unit: ServiceUnit.piece,
        iconKey: 'dry_cleaning',
        isActive: false,
      ),
    ];

    for (final size in const [Size(360, 640), Size(412, 915)]) {
      _setSize(tester, size);
      final authRepo = MockAuthRepository();
      final ordersRepo = MockOrdersRepository();
      final servicesRepo = MockServicesRepository(initialServices: services);
      final customersRepo = MockCustomersRepository(authRepo, ordersRepo);
      addTearDown(() {
        ordersRepo.dispose();
        servicesRepo.dispose();
      });

      await tester.pumpWidget(
        MultiProvider(
          key: ValueKey('services-$size'),
          providers: [
            ChangeNotifierProvider(
              create: (_) => ServicesProvider(servicesRepository: servicesRepo),
            ),
            ChangeNotifierProvider(
              create: (_) => AdminProvider(
                ordersRepository: ordersRepo,
                customersRepository: customersRepo,
                servicesRepository: servicesRepo,
              ),
            ),
          ],
          child: const MaterialApp(home: ServicesPage()),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Service Catalog'), findsOneWidget);
      expect(find.text('Delivery Fee Configuration'), findsOneWidget);
      expect(find.text('Laundry Services Catalog'), findsOneWidget);
      expect(find.text('Wash & Fold'), findsOneWidget);
      expect(find.text('Dry Cleaning'), findsOneWidget);
      expect(find.text('Archived'), findsOneWidget);
      expect(find.text('Supplies (1)'), findsOneWidget);
      expect(find.text('Supplies'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Add Service'), findsOneWidget);
    }
  });

  testWidgets('C4 ServiceUsageSetupPage renders at 360x640 and 412x915', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final items = [
      InventoryItem(
        id: 'inv-1',
        name: 'Detergent Powder',
        category: InventoryCategory.detergent,
        unit: InventoryUnit.kg,
        currentStock: 8,
        reorderLevel: 2,
        unitCost: 120,
        createdAt: now,
      ),
      InventoryItem(
        id: 'inv-2',
        name: 'Fabric Conditioner',
        category: InventoryCategory.fabricConditioner,
        unit: InventoryUnit.ml,
        currentStock: 500,
        reorderLevel: 100,
        unitCost: 0.5,
        createdAt: now,
      ),
    ];
    const service = LaundryService(
      id: 'svc-1',
      name: 'Wash & Fold',
      description: 'Everyday laundry by weight.',
      rate: 50,
      unit: ServiceUnit.kg,
      consumables: [
        ServiceConsumable(
          itemId: 'inv-1',
          quantity: 0.05,
          basis: ConsumableBasis.perServiceUnit,
        ),
        ServiceConsumable(
          itemId: 'inv-2',
          quantity: 15,
          basis: ConsumableBasis.perServiceUnit,
        ),
      ],
    );

    for (final size in const [Size(360, 640), Size(412, 915)]) {
      _setSize(tester, size);
      final authRepo = MockAuthRepository();
      final ordersRepo = MockOrdersRepository();
      final servicesRepo = MockServicesRepository(
        initialServices: const [service],
      );
      final customersRepo = MockCustomersRepository(authRepo, ordersRepo);
      final invRepo = FakeInventoryRepository(initialItems: items);
      addTearDown(() {
        ordersRepo.dispose();
        servicesRepo.dispose();
        invRepo.dispose();
      });

      await tester.pumpWidget(
        MultiProvider(
          key: ValueKey('usage-setup-$size'),
          providers: [
            ChangeNotifierProvider(
              create: (_) => ServicesProvider(servicesRepository: servicesRepo),
            ),
            ChangeNotifierProvider(
              create: (_) => InventoryProvider(inventoryRepository: invRepo),
            ),
            ChangeNotifierProvider(
              create: (_) => AdminProvider(
                ordersRepository: ordersRepo,
                customersRepository: customersRepo,
                servicesRepository: servicesRepo,
              ),
            ),
          ],
          child: const MaterialApp(
            home: ServiceUsageSetupPage(serviceId: 'svc-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Service Usage Setup'), findsOneWidget);
      expect(find.text('Wash & Fold'), findsOneWidget);
      expect(find.text('Supply Cost Estimate'), findsOneWidget);
      expect(find.text('Est. Supply Cost (1 kg order)'), findsOneWidget);
      expect(find.text('Supplies Used'), findsOneWidget);
      expect(find.text('Detergent Powder'), findsOneWidget);
      expect(find.text('Fabric Conditioner'), findsOneWidget);
      expect(find.text('Save Usage Setup'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -1000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('C4 SalesReportPage renders data at 360x640 and 412x915', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final orders = [
      _order(
        id: 'r1',
        orderNo: 'WN-5001',
        createdAt: now,
        status: OrderStatus.completed,
        isPaid: true,
        paymentMethod: PaymentMethod.gcash,
        quantity: 4,
      ),
      _order(
        id: 'r2',
        orderNo: 'WN-5002',
        createdAt: now.subtract(const Duration(days: 1)),
        status: OrderStatus.completed,
        isPaid: true,
        paymentMethod: PaymentMethod.cash,
        quantity: 2,
        rate: 120,
        serviceName: 'Dry Cleaning',
      ),
      _order(
        id: 'r3',
        orderNo: 'WN-5003',
        createdAt: now.subtract(const Duration(days: 2)),
        status: OrderStatus.completed,
        isPaid: true,
        paymentMethod: PaymentMethod.gcash,
        quantity: 2,
      ),
    ];
    final items = [
      InventoryItem(
        id: 'inv-1',
        name: 'Detergent Powder',
        category: InventoryCategory.detergent,
        unit: InventoryUnit.kg,
        currentStock: 8,
        reorderLevel: 2,
        unitCost: 120,
        createdAt: now,
      ),
    ];
    final movements = [
      StockMovement(
        id: 'm-1',
        itemId: 'inv-1',
        type: StockMovementType.usage,
        quantityChange: -2,
        note: 'Wash & Fold order',
        orderNo: 'WN-5001',
        createdBy: 'admin-1',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
    ];

    for (final size in const [Size(360, 640), Size(412, 915)]) {
      _setSize(tester, size);
      final authRepo = MockAuthRepository();
      final ordersRepo = MockOrdersRepository(initialOrders: orders);
      final servicesRepo = MockServicesRepository();
      final customersRepo = MockCustomersRepository(authRepo, ordersRepo);
      final invRepo = FakeInventoryRepository(
        initialItems: items,
        initialMovements: movements,
      );
      addTearDown(() {
        ordersRepo.dispose();
        servicesRepo.dispose();
        invRepo.dispose();
      });

      await tester.pumpWidget(
        MultiProvider(
          key: ValueKey('sales-report-$size'),
          providers: [
            ChangeNotifierProvider(
              create: (_) => AdminProvider(
                ordersRepository: ordersRepo,
                customersRepository: customersRepo,
                servicesRepository: servicesRepo,
              ),
            ),
            ChangeNotifierProvider(
              create: (_) => InventoryProvider(inventoryRepository: invRepo),
            ),
          ],
          child: const MaterialApp(home: SalesReportPage()),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Report Period'), findsOneWidget);
      expect(find.text('Export PDF'), findsOneWidget);
      expect(find.text('GCash Revenue'), findsOneWidget);
      expect(find.text('Cash Revenue'), findsOneWidget);
      expect(find.text('Total Sales (Selected Range)'), findsOneWidget);

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Revenue by Service'),
        200,
        scrollable: scrollable,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Revenue by Service'), findsOneWidget);
      expect(find.text('No paid orders'), findsNothing);

      await tester.scrollUntilVisible(
        find.text('Paid Orders (3)'),
        200,
        scrollable: scrollable,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Paid Orders (3)'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('WN-5002'),
        100,
        scrollable: scrollable,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Dry Cleaning'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('WN-5003'),
        100,
        scrollable: scrollable,
      );

      await tester.scrollUntilVisible(
        find.text('Detergent Powder'),
        200,
        scrollable: scrollable,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Supplies Used'), findsWidgets);
      expect(find.text('Detergent Powder'), findsOneWidget);
    }
  });

  testWidgets('C4 SalesReportPage empty state fits at 412x915', (tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    _setSize(tester, const Size(412, 915));
    final authRepo = MockAuthRepository();
    final ordersRepo = MockOrdersRepository();
    final servicesRepo = MockServicesRepository();
    final customersRepo = MockCustomersRepository(authRepo, ordersRepo);
    final invRepo = FakeInventoryRepository();
    addTearDown(() {
      ordersRepo.dispose();
      servicesRepo.dispose();
      invRepo.dispose();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AdminProvider(
              ordersRepository: ordersRepo,
              customersRepository: customersRepo,
              servicesRepository: servicesRepo,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => InventoryProvider(inventoryRepository: invRepo),
          ),
        ],
        child: const MaterialApp(home: SalesReportPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('No paid orders'), findsOneWidget);
    expect(find.text('Export PDF'), findsOneWidget);
  });

  testWidgets('C4 AdminShell drawer header fits at 360x640 and 412x915', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final auth = await _staffAuth(tester);

    for (final size in const [Size(360, 640), Size(412, 915)]) {
      _setSize(tester, size);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          key: ValueKey('shell-$size'),
          value: auth.auth,
          child: const MaterialApp(
            home: AdminShell(child: Text('Orders Body')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('WashNow Admin'), findsWidgets);
      expect(find.text('Admin access'), findsOneWidget);
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Orders'), findsOneWidget);
      expect(find.text('Inventory'), findsOneWidget);
      expect(find.text('Sales Reports'), findsOneWidget);
    }
  });

  testWidgets('C4 AdminShell extended rail header renders', (tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    _setSize(tester, const Size(800, 800));
    final auth = await _staffAuth(tester);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: auth.auth,
        child: const MaterialApp(home: AdminShell(child: Text('Orders Body'))),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Expand sidebar'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Admin'), findsOneWidget);
    expect(find.text('WashNow Admin'), findsWidgets);
    expect(find.text('DC Laundry Tulunan'), findsOneWidget);
  });

  testWidgets('C4 service and usage dialogs fit at 360x640 and 412x915', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final items = [
      InventoryItem(
        id: 'inv-1',
        name: 'Detergent Powder',
        category: InventoryCategory.detergent,
        unit: InventoryUnit.kg,
        currentStock: 8,
        reorderLevel: 2,
        createdAt: now,
      ),
    ];
    const service = LaundryService(
      id: 'svc-1',
      name: 'Wash & Fold',
      description: 'Everyday laundry by weight.',
      rate: 50,
      unit: ServiceUnit.kg,
    );

    for (final size in const [Size(360, 640), Size(412, 915)]) {
      _setSize(tester, size);
      final authRepo = MockAuthRepository();
      final ordersRepo = MockOrdersRepository();
      final servicesRepo = MockServicesRepository(
        initialServices: const [service],
      );
      final customersRepo = MockCustomersRepository(authRepo, ordersRepo);
      final invRepo = FakeInventoryRepository(initialItems: items);
      addTearDown(() {
        ordersRepo.dispose();
        servicesRepo.dispose();
        invRepo.dispose();
      });

      await tester.pumpWidget(
        MultiProvider(
          key: ValueKey('service-dialog-$size'),
          providers: [
            ChangeNotifierProvider(
              create: (_) => ServicesProvider(servicesRepository: servicesRepo),
            ),
            ChangeNotifierProvider(
              create: (_) => AdminProvider(
                ordersRepository: ordersRepo,
                customersRepository: customersRepo,
                servicesRepository: servicesRepo,
              ),
            ),
          ],
          child: const MaterialApp(home: ServicesPage()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Add Service'));
      await tester.tap(find.text('Add Service'));
      await tester.pumpAndSettle();
      expect(find.text('Service Name'), findsOneWidget);
      expect(find.text('Description'), findsOneWidget);
      expect(find.text('Rate (₱)'), findsOneWidget);
      expect(find.text('Unit'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        MultiProvider(
          key: ValueKey('usage-dialog-$size'),
          providers: [
            ChangeNotifierProvider(
              create: (_) => ServicesProvider(servicesRepository: servicesRepo),
            ),
            ChangeNotifierProvider(
              create: (_) => InventoryProvider(inventoryRepository: invRepo),
            ),
            ChangeNotifierProvider(
              create: (_) => AdminProvider(
                ordersRepository: ordersRepo,
                customersRepository: customersRepo,
                servicesRepository: servicesRepo,
              ),
            ),
          ],
          child: const MaterialApp(
            home: ServiceUsageSetupPage(serviceId: 'svc-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Add Supply'));
      await tester.tap(find.text('Add Supply'));
      await tester.pumpAndSettle();
      expect(find.text('Add Supply Usage'), findsOneWidget);
      expect(find.text('Supply Item'), findsOneWidget);
      expect(find.text('Usage Basis'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    }
  });
}
