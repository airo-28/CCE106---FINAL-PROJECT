import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/features/admin/dashboard_page.dart';
import 'package:washnow/features/admin/inventory_item_details_page.dart';
import 'package:washnow/features/admin/inventory_page.dart';
import 'package:washnow/features/shared/stock_level_bar.dart';
import 'package:washnow/providers/admin_provider.dart';
import 'package:washnow/providers/auth_provider.dart';
import 'package:washnow/providers/inventory_provider.dart';
import 'package:washnow/providers/services_provider.dart';

LaundryOrder _order({
  required String id,
  required String orderNo,
  required DateTime createdAt,
  required OrderStatus status,
  bool isPaid = false,
  double rate = 50,
  double quantity = 2,
}) {
  return LaundryOrder(
    id: id,
    orderNo: orderNo,
    customerId: 'cust-1',
    customerName: 'Maria Santos',
    customerMobile: '09171234567',
    serviceId: 'svc-1',
    serviceName: 'Wash & Fold',
    serviceRate: rate,
    serviceUnit: 'kg',
    estimatedQuantity: quantity,
    pickupMethod: PickupMethod.homePickup,
    returnMethod: ReturnMethod.delivery,
    scheduledAt: createdAt,
    deliveryFee: 0,
    paymentMethod: PaymentMethod.cash,
    isPaid: isPaid,
    status: status,
    statusHistory: {OrderStatus.orderPlaced: createdAt},
    createdAt: createdAt,
  );
}

Future<void> _pumpDashboard(
  WidgetTester tester, {
  required Size size,
  List<LaundryOrder> orders = const [],
  List<InventoryItem> items = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final authRepo = MockAuthRepository();
  final servicesRepo = MockServicesRepository();
  final ordersRepo = MockOrdersRepository(
    initialOrders: orders,
    servicesRepository: servicesRepo,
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
      key: ValueKey(size),
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository: authRepo),
        ),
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
      child: const MaterialApp(home: Scaffold(body: DashboardPage())),
    ),
  );
  await tester.pumpAndSettle();
}

Future<AuthProvider> _loggedInAdmin(WidgetTester tester) async {
  final authRepo = MockAuthRepository(
    initialUsers: const [
      AppUser(
        id: 'admin-1',
        firstName: 'DC',
        lastName: 'Admin',
        mobile: '09170000000',
        email: 'admin@example.com',
        role: UserRole.admin,
      ),
    ],
    initialPasswords: const {'admin@example.com': 'Password123'},
  );
  final auth = AuthProvider(authRepository: authRepo);
  await tester.runAsync(() => auth.login('admin@example.com', 'Password123'));
  return auth;
}

void main() {
  final now = DateTime.now();

  testWidgets('Dashboard populated renders at 360x640 and 412x915', (
    tester,
  ) async {
    final orders = [
      _order(
        id: 'o1',
        orderNo: 'WN-1001',
        createdAt: now,
        status: OrderStatus.orderPlaced,
      ),
      _order(
        id: 'o2',
        orderNo: 'WN-1002',
        createdAt: now.subtract(const Duration(days: 1)),
        status: OrderStatus.washing,
        isPaid: true,
      ),
      _order(
        id: 'o3',
        orderNo: 'WN-1003',
        createdAt: now.subtract(const Duration(days: 3)),
        status: OrderStatus.completed,
        isPaid: true,
        rate: 80,
      ),
    ];
    final items = [
      InventoryItem(
        id: 'inv-1',
        name: 'Detergent Powder',
        category: InventoryCategory.detergent,
        unit: InventoryUnit.kg,
        currentStock: 2,
        reorderLevel: 5,
        createdAt: now,
      ),
      InventoryItem(
        id: 'inv-2',
        name: 'Fabric Conditioner',
        category: InventoryCategory.fabricConditioner,
        unit: InventoryUnit.liters,
        currentStock: 0,
        reorderLevel: 2,
        createdAt: now,
      ),
    ];

    for (final size in const [Size(360, 640), Size(412, 915)]) {
      await _pumpDashboard(tester, size: size, orders: orders, items: items);
      expect(tester.takeException(), isNull);
      expect(find.text('DC Laundry'), findsOneWidget);
      expect(find.text("Today's Orders"), findsOneWidget);
      expect(find.text('Revenue'), findsOneWidget);
      expect(find.text('Pending Orders'), findsOneWidget);
      expect(find.text('Low-Stock Items'), findsOneWidget);
      expect(find.text('Sales Trend'), findsOneWidget);
      expect(find.text('Detergent Powder'), findsOneWidget);
      // Scroll to the bottom without overflow.
      await tester.drag(find.byType(ListView), const Offset(0, -1600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Inventory list and details render at 360x640 and 412x915', (
    tester,
  ) async {
    final auth = await _loggedInAdmin(tester);
    final items = [
      InventoryItem(
        id: 'inv-1',
        name: 'Detergent Powder',
        category: InventoryCategory.detergent,
        unit: InventoryUnit.kg,
        currentStock: 2,
        reorderLevel: 5,
        unitCost: 120,
        createdAt: now,
      ),
      InventoryItem(
        id: 'inv-2',
        name: 'Fabric Conditioner',
        category: InventoryCategory.fabricConditioner,
        unit: InventoryUnit.liters,
        currentStock: 12,
        reorderLevel: 2,
        createdAt: now,
      ),
      InventoryItem(
        id: 'inv-3',
        name: 'Fragrance',
        category: InventoryCategory.fragrance,
        unit: InventoryUnit.ml,
        currentStock: 0,
        reorderLevel: 200,
        createdAt: now,
      ),
    ];
    final movements = [
      StockMovement(
        id: 'm-1',
        itemId: 'inv-1',
        type: StockMovementType.restock,
        quantityChange: 500,
        note: 'Supplier delivery',
        createdBy: 'admin-1',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      StockMovement(
        id: 'm-2',
        itemId: 'inv-1',
        type: StockMovementType.usage,
        quantityChange: -30,
        note: 'Wash & Fold order',
        orderNo: 'WN-1001',
        createdBy: 'admin-1',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      StockMovement(
        id: 'm-3',
        itemId: 'inv-1',
        type: StockMovementType.waste,
        quantityChange: -10,
        note: 'Spilled while refilling',
        createdBy: 'admin-1',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    ];

    for (final size in const [Size(360, 640), Size(412, 915)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final invRepo = FakeInventoryRepository(
        initialItems: items,
        initialMovements: movements,
      );
      addTearDown(invRepo.dispose);

      await tester.pumpWidget(
        MultiProvider(
          key: ValueKey('inventory-$size'),
          providers: [
            ChangeNotifierProvider.value(value: auth),
            ChangeNotifierProvider(
              create: (_) => InventoryProvider(inventoryRepository: invRepo),
            ),
          ],
          child: const MaterialApp(home: Scaffold(body: InventoryPage())),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Detergent Powder'), findsOneWidget);
      expect(find.text('Fabric Conditioner'), findsWidgets);
      expect(find.text('Fragrance'), findsWidgets);
      expect(find.text('Low'), findsOneWidget);
      expect(find.text('Out'), findsOneWidget);
      expect(find.byType(StockLevelBar), findsNWidgets(3));
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MultiProvider(
          key: ValueKey('details-$size'),
          providers: [
            ChangeNotifierProvider.value(value: auth),
            ChangeNotifierProvider(
              create: (_) => InventoryProvider(inventoryRepository: invRepo),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(body: InventoryItemDetailsPage(itemId: 'inv-1')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Detergent Powder'), findsOneWidget);
      expect(find.text('Movement History'), findsOneWidget);
      expect(find.text('Supplier delivery'), findsOneWidget);
      expect(find.text('Wash & Fold order'), findsOneWidget);
      expect(find.text('Order WN-1001'), findsOneWidget);
      expect(find.text('Restock'), findsWidgets);
      expect(find.text('Adjust'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Add Item and Restock dialogs fit at 360x640', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final auth = await _loggedInAdmin(tester);
    final invRepo = FakeInventoryRepository(
      initialItems: [
        InventoryItem(
          id: 'inv-1',
          name: 'Detergent Powder',
          category: InventoryCategory.detergent,
          unit: InventoryUnit.kg,
          currentStock: 2,
          reorderLevel: 5,
          createdAt: now,
        ),
      ],
    );
    addTearDown(invRepo.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider(
            create: (_) => InventoryProvider(inventoryRepository: invRepo),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: InventoryPage())),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Item'));
    await tester.pumpAndSettle();
    expect(find.text('Add Supply Item'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      MultiProvider(
        key: const ValueKey('details-dialog'),
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider(
            create: (_) => InventoryProvider(inventoryRepository: invRepo),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: InventoryItemDetailsPage(itemId: 'inv-1')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restock').first);
    await tester.pumpAndSettle();
    expect(find.text('Restock Detergent Powder'), findsOneWidget);
    expect(find.text('Current stock: 2.0 kg'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
