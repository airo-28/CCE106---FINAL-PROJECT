import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:washnow/core/formatters.dart';
import 'package:washnow/core/theme.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/features/customer/order_history_page.dart';
import 'package:washnow/features/shared/status_chip.dart';
import 'package:washnow/providers/auth_provider.dart';
import 'package:washnow/providers/orders_provider.dart';

void main() {
  testWidgets(
    'My Orders counts, status rails, progress, and time labels render at 360x640',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final authRepository = MockAuthRepository(
        initialUsers: const [
          AppUser(
            id: 'customer-1',
            firstName: 'Maria',
            lastName: 'Santos',
            mobile: '09171234567',
            email: 'maria@example.com',
            role: UserRole.customer,
          ),
        ],
        initialPasswords: const {'maria@example.com': 'Password123'},
      );
      final auth = AuthProvider(authRepository: authRepository);
      await tester.runAsync(
        () => auth.login('maria@example.com', 'Password123'),
      );
      final ordersRepository = MockOrdersRepository(
        initialOrders: [
          _order(status: OrderStatus.washing, id: 'active-1'),
          _order(status: OrderStatus.completed, id: 'past-1'),
        ],
      );
      final orders = OrdersProvider(ordersRepository: ordersRepository);
      addTearDown(() {
        auth.dispose();
        orders.dispose();
        ordersRepository.dispose();
      });

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: auth),
            ChangeNotifierProvider.value(value: orders),
          ],
          child: MaterialApp(
            theme: WashNowTheme.lightTheme,
            home: const OrderHistoryPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Past'), findsOneWidget);
      expect(find.text('1'), findsNWidgets(2));
      expect(
        find.byKey(const ValueKey('order-status-rail-active-1')),
        findsOneWidget,
      );
      expect(find.text('Washing · Step 3 of 5'), findsOneWidget);
      expect(find.textContaining('Pickup:'), findsOneWidget);
      expect(find.byType(StatusChip), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Past'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('order-status-rail-past-1')),
        findsOneWidget,
      );
      expect(
        find.text('Placed: ${Formatters.dateTime(DateTime(2026, 12, 14, 10))}'),
        findsOneWidget,
      );
      expect(find.text('Completed · Step 5 of 5'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

LaundryOrder _order({required OrderStatus status, required String id}) {
  final createdAt = DateTime(2026, 12, 14, 10);
  return LaundryOrder(
    id: id,
    orderNo: status == OrderStatus.completed ? 'WN-0002' : 'WN-0001',
    customerId: 'customer-1',
    customerName: 'Maria Santos',
    customerMobile: '09171234567',
    serviceId: 'service-1',
    serviceName: 'Wash & Fold',
    serviceRate: 50,
    serviceUnit: 'kg',
    estimatedQuantity: 2,
    pickupMethod: PickupMethod.homePickup,
    returnMethod: ReturnMethod.delivery,
    scheduledAt: DateTime(2026, 12, 15, 9),
    address: const Address(
      id: 'address-1',
      province: 'Cotabato',
      municipality: 'Tulunan',
      barangay: 'Poblacion',
      street: '10 Rizal St',
    ),
    deliveryFee: 30,
    paymentMethod: PaymentMethod.cash,
    status: status,
    statusHistory: {
      OrderStatus.orderPlaced: createdAt,
      if (status != OrderStatus.orderPlaced)
        OrderStatus.pickedUp: DateTime(2026, 12, 14, 11),
      if (status == OrderStatus.completed)
        OrderStatus.completed: DateTime(2026, 12, 14, 15),
    },
    createdAt: createdAt,
  );
}
