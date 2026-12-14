import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:washnow/core/theme.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/features/auth/loading_page.dart';
import 'package:washnow/features/auth/login_page.dart';
import 'package:washnow/features/auth/register_page.dart';
import 'package:washnow/features/customer/checkout_payment_page.dart';
import 'package:washnow/features/customer/home_page.dart';
import 'package:washnow/features/customer/order_confirmation_page.dart';
import 'package:washnow/features/customer/order_history_page.dart';
import 'package:washnow/features/customer/order_tracking_page.dart';
import 'package:washnow/features/customer/pickup_delivery_page.dart';
import 'package:washnow/features/customer/profile_page.dart';
import 'package:washnow/features/customer/select_service_page.dart';
import 'package:washnow/features/shared/shared.dart';
import 'package:washnow/providers/auth_provider.dart';
import 'package:washnow/providers/order_draft_provider.dart';
import 'package:washnow/providers/orders_provider.dart';
import 'package:washnow/providers/services_provider.dart';

void main() {
  testWidgets(
    'Customer screens scroll to their bottom edge at 360x640 and 412x915',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final address = Address(
        id: 'address-1',
        province: 'Cotabato',
        municipality: 'Tulunan',
        barangay: 'Poblacion',
        street: '10 Rizal St',
        landmark: 'Municipal Hall',
      );
      final authRepository = MockAuthRepository(
        initialUsers: [
          AppUser(
            id: 'customer-1',
            firstName: 'Maria',
            lastName: 'Santos',
            mobile: '09171234567',
            email: 'maria@example.com',
            role: UserRole.customer,
            savedAddresses: [address],
          ),
        ],
        initialPasswords: const {'maria@example.com': 'Password123'},
      );
      final ordersRepository = MockOrdersRepository(
        initialOrders: [_sampleOrder()],
      );
      const service = LaundryService(
        id: 'service-1',
        name: 'Wash & Fold',
        description: 'Everyday wash and fold service',
        rate: 50,
        unit: ServiceUnit.kg,
      );
      final servicesRepository = MockServicesRepository(
        initialServices: const [service],
      );
      addTearDown(() {
        ordersRepository.dispose();
        servicesRepository.dispose();
      });

      final auth = AuthProvider(authRepository: authRepository);
      await tester.runAsync(
        () => auth.login('maria@example.com', 'Password123'),
      );
      final draft = OrderDraftProvider()
        ..setService(service)
        ..setQuantity(2)
        ..setPickupMethod(PickupMethod.homePickup)
        ..setReturnMethod(ReturnMethod.delivery)
        ..setScheduledAt(DateTime.now().add(const Duration(days: 1)))
        ..setAddress(address)
        ..setPaymentMethod(PaymentMethod.cash);
      final services = ServicesProvider(servicesRepository: servicesRepository);
      final orders = OrdersProvider(ordersRepository: ordersRepository);
      addTearDown(() {
        auth.dispose();
        draft.dispose();
        services.dispose();
        orders.dispose();
      });

      Widget wrap(Widget page) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: auth),
            ChangeNotifierProvider.value(value: draft),
            ChangeNotifierProvider.value(value: services),
            ChangeNotifierProvider.value(value: orders),
          ],
          child: MaterialApp(theme: WashNowTheme.lightTheme, home: page),
        );
      }

      const pageCases = <(String, Widget)>[
        ('Login', LoginPage()),
        ('Register', RegisterPage()),
        ('Home', HomePage()),
        ('Select Service', SelectServicePage()),
        ('Pickup & Delivery', PickupDeliveryPage()),
        ('Checkout', CheckoutPaymentPage()),
        ('Order Confirmation', OrderConfirmationPage(orderId: 'order-1')),
        ('Order Tracking', OrderTrackingPage(orderId: 'order-1')),
        ('My Orders', OrderHistoryPage()),
        ('Profile', ProfilePage()),
      ];

      for (final size in [const Size(360, 640), const Size(412, 915)]) {
        tester.view.physicalSize = size;

        for (final (name, page) in pageCases) {
          await tester.pumpWidget(wrap(page));
          await tester.pumpAndSettle();
          await _scrollVerticalViewsToEnd(tester);

          expect(
            tester.takeException(),
            isNull,
            reason: '$name should not overflow at $size',
          );
          _expectBottomContentVisible(tester, name, size);
        }

        await tester.pumpWidget(wrap(const LoadingPage()));
        await tester.pump();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Loading should fit at $size',
        );
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 1300));
      }
    },
  );
}

Future<void> _scrollVerticalViewsToEnd(WidgetTester tester) async {
  final scrollableElements = find.byType(Scrollable).evaluate().toList();
  for (final element in scrollableElements) {
    final scrollable = element.widget as Scrollable;
    if (scrollable.axisDirection != AxisDirection.down) continue;
    final state = tester.state<ScrollableState>(
      find.byElementPredicate((candidate) => identical(candidate, element)),
    );
    if (state.position.hasContentDimensions) {
      state.position.jumpTo(state.position.maxScrollExtent);
    }
  }
  await tester.pumpAndSettle();
}

void _expectBottomContentVisible(
  WidgetTester tester,
  String screen,
  Size size,
) {
  switch (screen) {
    case 'Login':
      expect(
        tester.getRect(find.text('Register')).bottom,
        lessThan(size.height),
      );
    case 'Register':
      expect(
        tester.getRect(find.text('Complete Registration')).bottom,
        lessThan(size.height),
      );
    case 'Home':
      final pickupCard = find.ancestor(
        of: find.text('Free Home Pickup in Tulunan'),
        matching: find.byType(AppCard),
      );
      expect(
        tester.getRect(pickupCard).bottom,
        lessThanOrEqualTo(tester.getRect(find.text('Book a Pickup')).top),
      );
    case 'Select Service':
      expect(
        tester.getRect(find.byType(TextFormField).last).bottom,
        lessThanOrEqualTo(tester.getRect(find.text('Next').last).top),
      );
    case 'Pickup & Delivery':
      final addressCard = find.ancestor(
        of: find.textContaining('10 Rizal St'),
        matching: find.byType(AppCard),
      );
      expect(
        tester.getRect(addressCard).bottom,
        lessThanOrEqualTo(tester.getRect(find.text('Next').last).top),
      );
    case 'Checkout':
      expect(
        tester
            .getRect(
              find.text(
                'Final amount is confirmed after your laundry is weighed.',
              ),
            )
            .bottom,
        lessThanOrEqualTo(
          tester.getRect(find.textContaining('Place Order')).top,
        ),
      );
    case 'Order Confirmation':
      expect(
        tester.getRect(find.text('Track Order')).bottom,
        lessThanOrEqualTo(size.height - AppSpacing.xs),
      );
      expect(
        tester.getRect(find.text('Back to Home')).bottom,
        lessThanOrEqualTo(size.height - AppSpacing.xs),
      );
    case 'Order Tracking':
      expect(
        tester.getRect(find.text('Estimated Total')).bottom,
        lessThan(size.height),
      );
      final orderInfoCard = find.ancestor(
        of: find.text('Order Information'),
        matching: find.byType(AppCard),
      );
      expect(
        tester.getRect(orderInfoCard.first).bottom,
        lessThanOrEqualTo(size.height - AppSpacing.xs),
      );
    case 'My Orders':
      expect(
        tester.getRect(find.byType(AppCard).first).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(NavigationBar)).top),
      );
    case 'Profile':
      expect(
        tester.getRect(find.text('Log Out')).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(NavigationBar)).top),
      );
  }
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
    pickupMethod: PickupMethod.homePickup,
    returnMethod: ReturnMethod.delivery,
    scheduledAt: DateTime(2026, 12, 15, 9),
    address: const Address(
      id: 'address-1',
      province: 'Cotabato',
      municipality: 'Tulunan',
      barangay: 'Poblacion',
      street: '10 Rizal St',
      landmark: 'Municipal Hall',
    ),
    deliveryFee: 30,
    paymentMethod: PaymentMethod.cash,
    status: OrderStatus.washing,
    statusHistory: {
      OrderStatus.orderPlaced: createdAt,
      OrderStatus.pickedUp: DateTime(2026, 12, 14, 11),
    },
    createdAt: createdAt,
  );
}
