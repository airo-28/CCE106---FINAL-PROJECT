import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:washnow/core/theme.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/features/customer/order_confirmation_page.dart';
import 'package:washnow/providers/orders_provider.dart';

void main() {
  testWidgets(
    'Order confirmation draws its success mark at 360x640 with reduced motion',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final order = _sampleOrder();
      final ordersRepository = MockOrdersRepository(initialOrders: [order]);
      addTearDown(ordersRepository.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => OrdersProvider(ordersRepository: ordersRepository),
          child: MaterialApp(
            theme: WashNowTheme.lightTheme,
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: const OrderConfirmationPage(orderId: 'order-1'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final successMark = tester.widget<CustomPaint>(
        find.byKey(const ValueKey('order-success-mark')),
      );
      expect(successMark.painter, isNotNull);
      expect(find.text('Order Placed Successfully'), findsOneWidget);
      expect(find.byKey(const ValueKey('confirmation-ticket')), findsOneWidget);
      expect(find.text('Order receipt'), findsOneWidget);
      expect(find.text('What happens next'), findsOneWidget);
      expect(find.text('Track Order'), findsOneWidget);
      expect(find.text('Back to Home'), findsOneWidget);

      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(
        tester
            .getRect(find.widgetWithText(ElevatedButton, 'Track Order'))
            .bottom,
        lessThanOrEqualTo(640),
      );
      expect(
        tester
            .getRect(find.widgetWithText(OutlinedButton, 'Back to Home'))
            .bottom,
        lessThanOrEqualTo(640),
      );
      expect(tester.takeException(), isNull);
    },
  );
}

LaundryOrder _sampleOrder() {
  final createdAt = DateTime(2026, 12, 14, 10);
  return LaundryOrder(
    id: 'order-1',
    orderNo: 'WN-0001',
    customerId: 'customer-1',
    customerName: 'Maria Santos',
    customerMobile: '09171234567',
    serviceId: 'service-1',
    serviceName: 'Wash & Fold',
    serviceRate: 50,
    serviceUnit: 'kg',
    estimatedQuantity: 2,
    pickupMethod: PickupMethod.dropOffAtShop,
    returnMethod: ReturnMethod.shopPickup,
    scheduledAt: DateTime(2026, 12, 15, 9),
    deliveryFee: 0,
    paymentMethod: PaymentMethod.cash,
    status: OrderStatus.orderPlaced,
    statusHistory: {OrderStatus.orderPlaced: createdAt},
    createdAt: createdAt,
  );
}
