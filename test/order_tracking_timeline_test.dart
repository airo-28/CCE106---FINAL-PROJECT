import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:washnow/core/theme.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/features/customer/order_tracking_page.dart';
import 'package:washnow/providers/orders_provider.dart';

void main() {
  testWidgets(
    'Tracking timeline shows all stages, progress states, and no pulse with reduced motion at 360x640',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final ordersRepository = MockOrdersRepository(
        initialOrders: [_sampleOrder()],
      );
      addTearDown(ordersRepository.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => OrdersProvider(ordersRepository: ordersRepository),
          child: MaterialApp(
            theme: WashNowTheme.lightTheme,
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: const OrderTrackingPage(orderId: 'order-1'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final status in OrderStatus.values) {
        expect(find.text(status.label), findsWidgets);
      }
      expect(find.byIcon(Icons.check), findsNWidgets(3));
      expect(
        find.byIcon(Icons.local_laundry_service_outlined),
        findsNWidgets(2),
      );
      expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
      expect(find.text('Pending'), findsNWidgets(2));
      expect(find.text('In progress'), findsOneWidget);
      expect(find.text('Current status'), findsOneWidget);
      expect(
        find.text('Your laundry is being washed at DC Laundry'),
        findsOneWidget,
      );
      expect(find.textContaining('Last updated:'), findsOneWidget);
      final currentMarker = tester.widget<Container>(
        find.byKey(const ValueKey('tracking-status-marker-washing')),
      );
      expect(
        (currentMarker.decoration! as BoxDecoration).border!.top.color,
        AppColors.aqua,
      );
      final upcomingMarker = tester.widget<Container>(
        find.byKey(const ValueKey('tracking-status-marker-readyForDelivery')),
      );
      expect(
        (upcomingMarker.decoration! as BoxDecoration).color,
        AppColors.surface,
      );
      expect(
        (upcomingMarker.decoration! as BoxDecoration).border!.top.color,
        AppColors.border,
      );
      for (final completedStage in [
        OrderStatus.orderPlaced,
        OrderStatus.pickedUp,
      ]) {
        final marker = tester.widget<Container>(
          find.byKey(ValueKey('tracking-status-marker-${completedStage.name}')),
        );
        final connector = tester.widget<Container>(
          find.byKey(
            ValueKey('tracking-status-connector-${completedStage.name}'),
          ),
        );
        expect((marker.decoration! as BoxDecoration).color, AppColors.cobalt);
        expect(
          (connector.decoration! as BoxDecoration).color,
          AppColors.cobalt,
        );
      }
      expect(
        find.byWidgetPredicate(
          (widget) => widget.runtimeType.toString() == 'Animate',
        ),
        findsNothing,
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
    status: OrderStatus.washing,
    statusHistory: {
      OrderStatus.orderPlaced: createdAt,
      OrderStatus.pickedUp: createdAt.add(const Duration(hours: 1)),
    },
    createdAt: createdAt,
  );
}
