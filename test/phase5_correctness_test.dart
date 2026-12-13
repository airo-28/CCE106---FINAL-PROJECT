import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:washnow/core/config.dart';
import 'package:washnow/core/routes.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/data/services/business_rules.dart';
import 'package:washnow/data/services/psgc_service.dart';
import 'package:washnow/features/admin/orders_page.dart';
import 'package:washnow/features/customer/checkout_payment_page.dart';
import 'package:washnow/features/customer/order_history_page.dart';
import 'package:washnow/features/shared/shared.dart';
import 'package:washnow/providers/admin_provider.dart';
import 'package:washnow/providers/auth_provider.dart';
import 'package:washnow/providers/order_draft_provider.dart';
import 'package:washnow/providers/orders_provider.dart';
import 'package:washnow/providers/services_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    AppConfig.defaultDeliveryFee = 30.0;
  });

  test('MockOrdersRepository emits current orders immediately to subscribers',
      () async {
    final repo = MockOrdersRepository(initialOrders: [_sampleOrder()]);
    addTearDown(repo.dispose);

    final all = await repo.watchAllOrders().first;
    expect(all, isNotEmpty);

    final customerOrders =
        await repo.watchCustomerOrders(all.first.customerId).first;
    expect(customerOrders, isNotEmpty);
  });

  test('PSGCService falls back to Cotabato snapshot when offline', () async {
    SharedPreferences.setMockInitialValues({});
    PSGCService.clearCache();

    final provinces = await PSGCService.getProvinces();
    expect(provinces, isNotEmpty);
    expect(provinces.first.name, contains('Cotabato'));

    final muns = await PSGCService.getCitiesMunicipalities(provinces.first.code);
    expect(muns.any((m) => m.name.toLowerCase() == 'tulunan'), isTrue);

    final tulunan = muns.firstWhere((m) => m.name.toLowerCase() == 'tulunan');
    final brgys = await PSGCService.getBarangays(tulunan.code);
    expect(brgys, isNotEmpty);
  });

  test('Routes safely handle null and non-string arguments', () {
    final trackNull = Routes.onGenerateRoute(
      const RouteSettings(name: Routes.orderTracking, arguments: null),
    ) as PageRouteBuilder;
    expect(
      trackNull.pageBuilder(
        _DummyContext(),
        const AlwaysStoppedAnimation(0),
        const AlwaysStoppedAnimation(0),
      ),
      isA<OrderHistoryPage>(),
    );

    final confirmBad = Routes.onGenerateRoute(
      const RouteSettings(name: Routes.orderConfirmation, arguments: 123),
    ) as PageRouteBuilder;
    expect(
      confirmBad.pageBuilder(
        _DummyContext(),
        const AlwaysStoppedAnimation(0),
        const AlwaysStoppedAnimation(0),
      ),
      isA<OrderHistoryPage>(),
    );

    final adminBad = Routes.onGenerateRoute(
      const RouteSettings(name: Routes.adminOrderDetails, arguments: ''),
    );
    expect(adminBad, isA<PageRouteBuilder>());
    expect(OrdersPage, isNotNull);
  });

  test('ServicesProvider syncs updated delivery fee with BusinessRules',
      () async {
    final servicesRepo = MockServicesRepository();
    addTearDown(servicesRepo.dispose);

    final prov = ServicesProvider(servicesRepository: servicesRepo);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await prov.updateDeliveryFee(45.0);

    expect(prov.deliveryFee, 45.0);
    expect(BusinessRules.deliveryFee(ReturnMethod.delivery), 45.0);
    expect(BusinessRules.deliveryFee(ReturnMethod.shopPickup), 0.0);
  });

  test('Full end-to-end flow: register, book, pay, track, admin status & sales',
      () async {
    final authRepo = MockAuthRepository();
    final ordersRepo = MockOrdersRepository();
    final servicesRepo = MockServicesRepository(initialServices: [_sampleService()]);
    final customersRepo = MockCustomersRepository(authRepo, ordersRepo);
    addTearDown(() {
      ordersRepo.dispose();
      servicesRepo.dispose();
    });

    final auth = AuthProvider(authRepository: authRepo);
    final ordersProv = OrdersProvider(ordersRepository: ordersRepo);
    final adminProv = AdminProvider(
      ordersRepository: ordersRepo,
      customersRepository: customersRepo,
      servicesRepository: servicesRepo,
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));

    // 1. Register new customer
    final registered = await auth.register(
      firstName: 'Ana',
      lastName: 'Reyes',
      mobile: '09171112222',
      email: 'ana@tulunan.test',
      password: 'Password1',
      defaultAddress: const Address(
        id: 'addr-ana',
        province: 'Cotabato',
        municipality: 'Tulunan',
        barangay: 'Poblacion',
        street: '10 Rizal St',
        landmark: 'Near Plaza',
      ),
    );
    expect(registered, isTrue);
    final user = auth.currentUser!;

    // 2. Book Cash order
    final services = await servicesRepo.watchActiveServices().first;
    final draft = OrderDraftProvider()
      ..setService(services.first)
      ..setQuantity(4.0)
      ..setScheduledAt(DateTime.now().add(const Duration(hours: 3)))
      ..setAddress(user.savedAddresses.first)
      ..setPaymentMethod(PaymentMethod.cash);
    expect(draft.isStep1Valid, isTrue);
    expect(draft.isStep2Valid, isTrue);

    final orderNo = await ordersProv.nextOrderNumber();
    final created = await ordersProv.placeOrder(
      draft.buildOrder(orderNo: orderNo, user: user, isPaid: false),
    );
    expect(created.status, OrderStatus.orderPlaced);
    expect(created.isPaid, isFalse);

    // 3. Admin weighs, advances every forward status, and marks paid
    await adminProv.updateOrderWeight(created.id, 5.0);
    await adminProv.updateOrderStatus(created.id, OrderStatus.pickedUp);
    await adminProv.updateOrderStatus(created.id, OrderStatus.washing);
    await adminProv.updateOrderStatus(created.id, OrderStatus.readyForDelivery);
    await adminProv.markOrderPaid(created.id);
    await adminProv.updateOrderStatus(created.id, OrderStatus.completed);

    final updated = await ordersProv.getOrder(created.id);
    expect(updated, isNotNull);
    expect(updated!.status, OrderStatus.completed);
    expect(updated.isPaid, isTrue);
    expect(updated.finalQuantity, 5.0);
    expect(adminProv.last7DaysSales.last, greaterThanOrEqualTo(updated.total));
  });

  testWidgets('CheckoutPaymentPage prevents duplicate order on rapid double-tap',
      (tester) async {
    final authRepo = MockAuthRepository(
      initialUsers: [_sampleUser()],
      initialPasswords: const {'customer@example.com': 'Password123'},
    );
    final ordersRepo = _SlowOrdersRepository();
    final servicesRepo = MockServicesRepository(initialServices: [_sampleService()]);
    addTearDown(() {
      ordersRepo.dispose();
      servicesRepo.dispose();
    });

    final auth = AuthProvider(authRepository: authRepo);
    final services = await tester.runAsync(() async {
      await auth.login('customer@example.com', 'Password123');
      return servicesRepo.watchActiveServices().first;
    });
    final draft = OrderDraftProvider()
      ..setService(services!.first)
      ..setQuantity(2.0)
      ..setScheduledAt(DateTime.now().add(const Duration(hours: 2)))
      ..setAddress(auth.currentUser!.savedAddresses.first)
      ..setPaymentMethod(PaymentMethod.cash);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: draft),
          ChangeNotifierProvider(
            create: (_) => OrdersProvider(ordersRepository: ordersRepo),
          ),
        ],
        child: MaterialApp(
          onGenerateRoute: Routes.onGenerateRoute,
          home: const CheckoutPaymentPage(),
        ),
      ),
    );

    final button = find.byType(PrimaryButton);
    expect(button, findsOneWidget);

    await tester.tap(button);
    await tester.pump(const Duration(milliseconds: 10));
    await tester.tap(button, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));

    expect(ordersRepo.placeCount, 1);
  });
}

class _SlowOrdersRepository extends MockOrdersRepository {
  int placeCount = 0;

  @override
  Future<LaundryOrder> placeOrder(LaundryOrder order) async {
    placeCount++;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return super.placeOrder(order);
  }
}

class _DummyContext extends BuildContext {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

LaundryService _sampleService() => const LaundryService(
      id: 'svc-test',
      name: 'Wash & Fold',
      description: 'Everyday wash and fold',
      rate: 50.0,
      unit: ServiceUnit.kg,
    );

AppUser _sampleUser() => const AppUser(
      id: 'user-test',
      firstName: 'Maria',
      lastName: 'Santos',
      mobile: '09171234567',
      email: 'customer@example.com',
      role: UserRole.customer,
      savedAddresses: [
        Address(
          id: 'addr-test',
          province: 'Cotabato',
          municipality: 'Tulunan',
          barangay: 'Poblacion',
          street: '10 Rizal St',
          landmark: 'Near Plaza',
        ),
      ],
    );

LaundryOrder _sampleOrder() {
  final now = DateTime.now();
  return LaundryOrder(
    id: 'ord-test',
    orderNo: 'WN-0001',
    customerId: 'user-test',
    customerName: 'Maria Santos',
    customerMobile: '09171234567',
    serviceId: 'svc-test',
    serviceName: 'Wash & Fold',
    serviceRate: 50.0,
    serviceUnit: 'kg',
    estimatedQuantity: 3.0,
    pickupMethod: PickupMethod.homePickup,
    returnMethod: ReturnMethod.delivery,
    scheduledAt: now.add(const Duration(hours: 2)),
    deliveryFee: 30.0,
    paymentMethod: PaymentMethod.cash,
    status: OrderStatus.orderPlaced,
    statusHistory: {OrderStatus.orderPlaced: now},
    createdAt: now,
  );
}
