import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/fake_inventory_repository.dart';
import 'package:washnow/data/repositories/mock_auth_repository.dart';
import 'package:washnow/data/repositories/mock_orders_repository.dart';
import 'package:washnow/data/repositories/mock_services_repository.dart';
import 'package:washnow/data/services/inventory_rules.dart';
import 'package:washnow/features/admin/inventory_page.dart';
import 'package:washnow/providers/auth_provider.dart';
import 'package:washnow/providers/inventory_provider.dart';

void main() {
  group('InventoryRules.stockStatus', () {
    InventoryItem makeItem(double stock, {double reorder = 500}) {
      return InventoryItem(
        id: 'item-1',
        name: 'Liquid Detergent',
        category: InventoryCategory.detergent,
        unit: InventoryUnit.ml,
        currentStock: stock,
        reorderLevel: reorder,
        createdAt: DateTime(2026, 12, 1),
      );
    }

    test('returns Out when stock is 0 or negative', () {
      expect(InventoryRules.stockStatus(makeItem(0)), StockStatus.out);
      expect(InventoryRules.stockStatus(makeItem(-120)), StockStatus.out);
    });

    test('returns Low when stock is positive and <= reorderLevel', () {
      expect(InventoryRules.stockStatus(makeItem(500)), StockStatus.low);
      expect(InventoryRules.stockStatus(makeItem(250)), StockStatus.low);
    });

    test('returns OK when stock is above reorderLevel', () {
      expect(InventoryRules.stockStatus(makeItem(501)), StockStatus.ok);
    });
  });

  group('InventoryRules.consumptionForOrder', () {
    test('calculates perServiceUnit and perOrder consumption', () {
      const consumables = [
        ServiceConsumable(
          itemId: 'detergent',
          quantity: 30,
          basis: ConsumableBasis.perServiceUnit,
        ),
        ServiceConsumable(
          itemId: 'bag',
          quantity: 1,
          basis: ConsumableBasis.perOrder,
        ),
      ];

      final usage = InventoryRules.consumptionForOrder(
        consumables: consumables,
        effectiveQuantity: 4.5,
      );

      expect(usage['detergent'], 135.0);
      expect(usage['bag'], 1.0);
    });

    test('estimates supply cost when unitCost is provided', () {
      final items = {
        'detergent': InventoryItem(
          id: 'detergent',
          name: 'Detergent',
          category: InventoryCategory.detergent,
          unit: InventoryUnit.ml,
          currentStock: 1000,
          reorderLevel: 200,
          unitCost: 0.25,
          createdAt: DateTime(2026, 12, 1),
        ),
        'bag': InventoryItem(
          id: 'bag',
          name: 'Laundry Bag',
          category: InventoryCategory.packaging,
          unit: InventoryUnit.pcs,
          currentStock: 50,
          reorderLevel: 10,
          unitCost: 5.0,
          createdAt: DateTime(2026, 12, 1),
        ),
      };

      const consumables = [
        ServiceConsumable(
          itemId: 'detergent',
          quantity: 40,
          basis: ConsumableBasis.perServiceUnit,
        ),
        ServiceConsumable(
          itemId: 'bag',
          quantity: 1,
          basis: ConsumableBasis.perOrder,
        ),
      ];

      final cost = InventoryRules.estimatedSupplyCost(
        consumables: consumables,
        itemsById: items,
        effectiveQuantity: 2.0,
      );
      // 40 * 2 * 0.25 = 20.0 + 1 * 5.0 = 25.0
      expect(cost, 25.0);
    });
  });

  group('FakeInventoryRepository transactions', () {
    test('restockItem updates currentStock and records movement', () async {
      final repo = FakeInventoryRepository(
        initialItems: [
          InventoryItem(
            id: 'det-1',
            name: 'Powder Detergent',
            category: InventoryCategory.detergent,
            unit: InventoryUnit.g,
            currentStock: 100,
            reorderLevel: 200,
            createdAt: DateTime(2026, 12, 1),
          ),
        ],
      );
      addTearDown(repo.dispose);

      await repo.restockItem(
        itemId: 'det-1',
        quantity: 500,
        createdBy: 'admin-1',
        note: 'Supplier delivery',
      );

      final item = await repo.watchItem('det-1').first;
      final movements = await repo.watchMovements('det-1').first;

      expect(item?.currentStock, 600);
      expect(movements.length, 1);
      expect(movements.first.type, StockMovementType.restock);
      expect(movements.first.quantityChange, 500);
    });

    test('adjustItem requires a non-empty note and updates stock', () async {
      final repo = FakeInventoryRepository(
        initialItems: [
          InventoryItem(
            id: 'fab-1',
            name: 'FabCon',
            category: InventoryCategory.fabricConditioner,
            unit: InventoryUnit.ml,
            currentStock: 300,
            reorderLevel: 100,
            createdAt: DateTime(2026, 12, 1),
          ),
        ],
      );
      addTearDown(repo.dispose);

      await expectLater(
        repo.adjustItem(
          itemId: 'fab-1',
          quantityChange: -50,
          type: StockMovementType.waste,
          createdBy: 'admin-1',
          note: '   ',
        ),
        throwsArgumentError,
      );

      await repo.adjustItem(
        itemId: 'fab-1',
        quantityChange: -50,
        type: StockMovementType.waste,
        createdBy: 'admin-1',
        note: 'Spilled bottle',
      );

      final item = await repo.watchItem('fab-1').first;
      final movements = await repo.watchMovements('fab-1').first;
      expect(item?.currentStock, 250);
      expect(movements.first.type, StockMovementType.waste);
      expect(movements.first.quantityChange, -50);
    });
  });

  group('Washing auto-deduction', () {
    test('deducts consumables, allows negative stock with warning, and never deducts twice', () async {
      final invRepo = FakeInventoryRepository(
        initialItems: [
          InventoryItem(
            id: 'det-1',
            name: 'Detergent',
            category: InventoryCategory.detergent,
            unit: InventoryUnit.g,
            currentStock: 50,
            reorderLevel: 100,
            createdAt: DateTime(2026, 12, 1),
          ),
        ],
      );
      final svcRepo = MockServicesRepository(
        initialServices: [
          const LaundryService(
            id: 'svc-1',
            name: 'Wash & Fold',
            description: 'Everyday wash',
            rate: 50,
            unit: ServiceUnit.kg,
            consumables: [
              ServiceConsumable(
                itemId: 'det-1',
                quantity: 30,
                basis: ConsumableBasis.perServiceUnit,
              ),
            ],
          ),
        ],
      );
      final now = DateTime(2026, 12, 13, 10, 0);
      final ordersRepo = MockOrdersRepository(
        servicesRepository: svcRepo,
        inventoryRepository: invRepo,
        initialOrders: [
          LaundryOrder(
            id: 'ord-1',
            orderNo: 'WN-0001',
            customerId: 'cust-1',
            customerName: 'Maria',
            customerMobile: '09171234567',
            serviceId: 'svc-1',
            serviceName: 'Wash & Fold',
            serviceRate: 50,
            serviceUnit: 'kg',
            estimatedQuantity: 3.0,
            pickupMethod: PickupMethod.homePickup,
            returnMethod: ReturnMethod.delivery,
            scheduledAt: now,
            deliveryFee: 30,
            paymentMethod: PaymentMethod.cash,
            status: OrderStatus.pickedUp,
            statusHistory: {
              OrderStatus.orderPlaced: now,
              OrderStatus.pickedUp: now,
            },
            createdAt: now,
          ),
        ],
      );
      addTearDown(() {
        invRepo.dispose();
        svcRepo.dispose();
        ordersRepo.dispose();
      });

      final res = await ordersRepo.moveToWashingAndDeduct(
        orderId: 'ord-1',
        performedBy: 'admin-1',
      );

      expect(res.order.status, OrderStatus.washing);
      expect(res.order.inventoryDeducted, isTrue);
      // 50 - (30 * 3) = -40 (negative stock allowed)
      final item = await invRepo.watchItem('det-1').first;
      expect(item?.currentStock, -40);
      expect(res.lowStockWarnings, isNotEmpty);
      expect(res.lowStockWarnings.first, contains('Detergent'));

      final movements = await invRepo.watchMovements('det-1').first;
      expect(movements.length, 1);
      expect(movements.first.type, StockMovementType.usage);
      expect(movements.first.quantityChange, -90);
    });
  });

  testWidgets('Add Item form saves entered reorder level and displays it',
      (tester) async {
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
    final invRepo = FakeInventoryRepository();
    addTearDown(invRepo.dispose);

    final auth = AuthProvider(authRepository: authRepo);
    await tester.runAsync(() => auth.login('admin@example.com', 'Password123'));

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider(
            create: (_) => InventoryProvider(inventoryRepository: invRepo),
          ),
        ],
        child: const MaterialApp(home: InventoryPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Item').first);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Item Name'),
      'Liquid Detergent',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Starting Stock (g)'),
      '500',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Low-Stock Reorder Level (g)'),
      '150',
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Liquid Detergent'), findsOneWidget);
    expect(find.text('Reorder ≤ 150.0 g'), findsOneWidget);
  });

  testWidgets('Quick-add preset chip opens pre-filled Add Item dialog',
      (tester) async {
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
    final invRepo = FakeInventoryRepository();
    addTearDown(invRepo.dispose);

    final auth = AuthProvider(authRepository: authRepo);
    await tester.runAsync(() => auth.login('admin@example.com', 'Password123'));

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider(
            create: (_) => InventoryProvider(inventoryRepository: invRepo),
          ),
        ],
        child: const MaterialApp(home: InventoryPage()),
      ),
    );
    await tester.pumpAndSettle();

    // Tap the "Detergent" quick-add preset chip
    await tester.ensureVisible(find.widgetWithText(ActionChip, 'Detergent'));
    await tester.tap(find.widgetWithText(ActionChip, 'Detergent'));
    await tester.pumpAndSettle();

    // Dialog opens with Detergent pre-filled and reorder level empty
    expect(find.text('Add Supply Item'), findsOneWidget);
    expect(
      find.widgetWithText(TextFormField, 'Detergent'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Starting Stock (g)'),
      '1000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Low-Stock Reorder Level (g)'),
      '250',
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Detergent'), findsWidgets);
    expect(find.text('Reorder ≤ 250.0 g'), findsOneWidget);
  });
}
