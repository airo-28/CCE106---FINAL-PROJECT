import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/features/admin/orders_page.dart';
import 'package:washnow/providers/admin_provider.dart';
import 'package:washnow/providers/auth_provider.dart';
import 'package:washnow/providers/services_provider.dart';

void main() {
  testWidgets(
    'Admin orders have compact filters, clear cards, and a docked walk-in action',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final authRepo = MockAuthRepository();
      final ordersRepo = MockOrdersRepository(
        initialOrders: [
          _order(
            id: 'order-1',
            orderNo: 'WN-0001',
            status: OrderStatus.washing,
            isPaid: false,
            walkIn: false,
          ),
          _order(
            id: 'order-2',
            orderNo: 'WN-0002',
            status: OrderStatus.orderPlaced,
            isPaid: true,
            walkIn: true,
          ),
          _order(
            id: 'order-3',
            orderNo: 'WN-0003',
            status: OrderStatus.completed,
            isPaid: true,
            walkIn: false,
          ),
        ],
      );
      final servicesRepo = MockServicesRepository();
      final customersRepo = MockCustomersRepository(authRepo, ordersRepo);
      addTearDown(() {
        ordersRepo.dispose();
        servicesRepo.dispose();
      });

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => AuthProvider(authRepository: authRepo),
            ),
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
          child: const MaterialApp(home: Scaffold(body: OrdersPage())),
        ),
      );
      await tester.pumpAndSettle();

      // Walk-in action is docked below the list, not floating over a card.
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.text('Add Walk-in Order'), findsOneWidget);
      final listRect = tester.getRect(find.byType(ListView));
      expect(
        tester.getRect(find.text('Add Walk-in Order')).top,
        greaterThanOrEqualTo(listRect.bottom),
      );

      // Compact filter chips with short labels.
      final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip));
      expect(chips.length, 6);
      for (final chip in chips) {
        expect(chip.visualDensity, VisualDensity.compact);
      }
      expect(find.text('Placed'), findsOneWidget);
      expect(find.text('Ready'), findsOneWidget);

      // Clear order cards: number, customer, status rail, and total.
      final card = find.byKey(const ValueKey('admin-order-card-order-1'));
      expect(card, findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.text('WN-0001')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('Maria Santos')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('₱100.00')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('Wash & Fold • 2.0 kg')),
        findsOneWidget,
      );

      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Filtering logic is unchanged.
      await tester.tap(
        find.byKey(const ValueKey('admin-status-filter-completed')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('admin-order-card-order-3')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('admin-order-card-order-1')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );
}

LaundryOrder _order({
  required String id,
  required String orderNo,
  required OrderStatus status,
  required bool isPaid,
  required bool walkIn,
}) {
  final createdAt = DateTime(2026, 12, 14, 10);
  return LaundryOrder(
    id: id,
    orderNo: orderNo,
    customerId: 'customer-1',
    customerName: 'Maria Santos',
    customerMobile: '09171234567',
    serviceId: 'service-1',
    serviceName: 'Wash & Fold',
    serviceRate: 50,
    serviceUnit: 'kg',
    estimatedQuantity: 2,
    pickupMethod: walkIn ? PickupMethod.dropOffAtShop : PickupMethod.homePickup,
    returnMethod: ReturnMethod.shopPickup,
    scheduledAt: DateTime(2026, 12, 15, 9),
    deliveryFee: 0,
    paymentMethod: PaymentMethod.cash,
    status: status,
    isPaid: isPaid,
    statusHistory: {OrderStatus.orderPlaced: createdAt},
    createdAt: createdAt,
  );
}
