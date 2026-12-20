import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/features/admin/dashboard_page.dart';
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
}
