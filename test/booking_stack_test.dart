import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:washnow/core/motion.dart';
import 'package:washnow/core/routes.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/features/customer/checkout_payment_page.dart';
import 'package:washnow/features/customer/home_page.dart';
import 'package:washnow/features/customer/order_confirmation_page.dart';
import 'package:washnow/features/customer/order_tracking_page.dart';
import 'package:washnow/features/customer/pickup_delivery_page.dart';
import 'package:washnow/features/customer/select_service_page.dart';
import 'package:washnow/features/shared/shared.dart';
import 'package:washnow/providers/auth_provider.dart';
import 'package:washnow/providers/order_draft_provider.dart';
import 'package:washnow/providers/orders_provider.dart';
import 'package:washnow/providers/services_provider.dart';

void main() {
  testWidgets(
      'Placing an order clears booking stack: Confirmation Back -> Home, Track -> Tracking Back -> Home',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final authRepo = MockAuthRepository(
      initialUsers: const [
        AppUser(
          id: 'u1',
          firstName: 'Maria',
          lastName: 'Santos',
          mobile: '09171234567',
          email: 'maria@example.com',
          role: UserRole.customer,
          savedAddresses: [
            Address(
              id: 'a1',
              province: 'Cotabato',
              municipality: 'Tulunan',
              barangay: 'Poblacion',
              street: '10 Rizal St',
            ),
          ],
        ),
      ],
      initialPasswords: const {'maria@example.com': 'Password123'},
    );
    final ordersRepo = MockOrdersRepository();
    final servicesRepo = MockServicesRepository(
      initialServices: const [
        LaundryService(
          id: 'svc-1',
          name: 'Wash & Fold',
          description: 'Everyday wash',
          rate: 50,
          unit: ServiceUnit.kg,
        ),
      ],
    );
    addTearDown(() {
      ordersRepo.dispose();
      servicesRepo.dispose();
    });

    final auth = AuthProvider(authRepository: authRepo);
    await tester.runAsync(() => auth.login('maria@example.com', 'Password123'));

    final draft = OrderDraftProvider()
      ..setService(
        const LaundryService(
          id: 'svc-1',
          name: 'Wash & Fold',
          description: 'Everyday wash',
          rate: 50,
          unit: ServiceUnit.kg,
        ),
      )
      ..setQuantity(3.0)
      ..setScheduledAt(DateTime.now().add(const Duration(hours: 3)))
      ..setAddress(auth.currentUser!.savedAddresses.first)
      ..setPaymentMethod(PaymentMethod.cash);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider(
            create: (_) => ServicesProvider(servicesRepository: servicesRepo),
          ),
          ChangeNotifierProvider.value(value: draft),
          ChangeNotifierProvider(
            create: (_) => OrdersProvider(ordersRepository: ordersRepo),
          ),
        ],
        child: MaterialApp(
          onGenerateRoute: Routes.onGenerateRoute,
          home: const HomePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);

    final nav = tester.state<NavigatorState>(find.byType(Navigator));

    // Push booking stack: SelectService -> PickupDelivery -> CheckoutPayment
    nav.pushNamed(Routes.selectService);
    await tester.pumpAndSettle();
    expect(find.byType(SelectServicePage), findsOneWidget);
    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(find.byType(CountUpNumber), findsOneWidget);

    nav.pushNamed(Routes.pickupDelivery);
    await tester.pumpAndSettle();
    expect(find.byType(PickupDeliveryPage), findsOneWidget);
    expect(find.text('Step 2 of 3'), findsOneWidget);
    expect(find.byType(SegmentedButton), findsNothing);
    expect(find.byType(CountUpNumber), findsOneWidget);
    expect(find.text('+ ₱30.00'), findsOneWidget);

    nav.pushNamed(Routes.checkoutPayment);
    await tester.pumpAndSettle();
    expect(find.byType(CheckoutPaymentPage), findsOneWidget);
    expect(find.text('Step 3 of 3'), findsOneWidget);
    expect(find.text('Order receipt'), findsOneWidget);
    expect(find.byType(CountUpNumber), findsOneWidget);
    expect(find.text('Place Order'), findsOneWidget);

    // Place Cash order
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();

    expect(find.byType(OrderConfirmationPage), findsOneWidget);
    expect(draft.selectedService, isNull);

    // Tap Track Order -> replaces Confirmation with Tracking (stack = Home + Tracking)
    await tester.ensureVisible(find.text('Track Order'));
    await tester.tap(find.text('Track Order'));
    await tester.pumpAndSettle();
    expect(find.byType(OrderTrackingPage), findsOneWidget);

    // Back from OrderTrackingPage -> returns directly to HomePage (not PickupDeliveryPage)
    await nav.maybePop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(HomePage), findsOneWidget);
    await tester.pumpAndSettle();

    final activeOrderCard = tester.getRect(find.byType(AppCard).first);
    final trackButton = tester.getRect(
      find.widgetWithText(ElevatedButton, 'Track Order'),
    );
    expect(activeOrderCard.right - trackButton.right, closeTo(17, 2));
  });

  testWidgets('PickupDeliveryPage selectable cards and running total fit at 360x640',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    SharedPreferences.setMockInitialValues({});
    final authRepo = MockAuthRepository(
      initialUsers: const [
        AppUser(
          id: 'u1',
          firstName: 'Maria',
          lastName: 'Santos',
          mobile: '09171234567',
          email: 'maria@example.com',
          role: UserRole.customer,
          savedAddresses: [
            Address(
              id: 'a1',
              province: 'Cotabato',
              municipality: 'Tulunan',
              barangay: 'Poblacion',
              street: '10 Rizal St',
            ),
          ],
        ),
      ],
      initialPasswords: const {'maria@example.com': 'Password123'},
    );
    final servicesRepo = MockServicesRepository();
    addTearDown(servicesRepo.dispose);

    final auth = AuthProvider(authRepository: authRepo);
    await tester.runAsync(() => auth.login('maria@example.com', 'Password123'));

    final draft = OrderDraftProvider()
      ..setService(
        const LaundryService(
          id: 'svc-1',
          name: 'Wash & Fold',
          description: 'Everyday wash',
          rate: 50,
          unit: ServiceUnit.kg,
        ),
      );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider(
            create: (_) => ServicesProvider(servicesRepository: servicesRepo),
          ),
          ChangeNotifierProvider.value(value: draft),
        ],
        child: const MaterialApp(home: PickupDeliveryPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(draft.selectedAddress?.id, 'a1');
    expect(draft.isStep2Valid, isTrue);
    final nextButton = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(nextButton.onPressed, isNotNull);
    expect(find.byType(SegmentedButton), findsNothing);
    expect(find.byType(CountUpNumber), findsOneWidget);
    expect(
      tester.widget<CountUpNumber>(find.byType(CountUpNumber)).value,
      draft.total,
    );
    expect(find.text('Delivery'), findsOneWidget);
    expect(find.text('+ ₱30.00'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Return to your address')).maxLines,
      1,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('pickup-dropoff-card')),
        matching: find.byType(AppCard),
      ),
    );
    await tester.pumpAndSettle();
    expect(draft.pickupMethod, PickupMethod.dropOffAtShop);
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('return-shop-card')),
        matching: find.byType(AppCard),
      ),
    );
    await tester.pumpAndSettle();
    expect(draft.returnMethod, ReturnMethod.shopPickup);
    expect(
      tester.widget<CountUpNumber>(find.byType(CountUpNumber)).value,
      draft.total,
    );
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('pickup-home-card')),
        matching: find.byType(AppCard),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('return-delivery-card')),
        matching: find.byType(AppCard),
      ),
    );
    await tester.pumpAndSettle();
    expect(draft.pickupMethod, PickupMethod.homePickup);
    expect(draft.returnMethod, ReturnMethod.delivery);
    expect(draft.isStep2Valid, isTrue);
    expect(tester.takeException(), isNull);
  });
}
