import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:washnow/core/config.dart';
import 'package:washnow/core/formatters.dart';
import 'package:washnow/core/theme.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/features/customer/home_page.dart';
import 'package:washnow/features/customer/order_history_page.dart';
import 'package:washnow/features/shared/status_chip.dart';
import 'package:washnow/providers/auth_provider.dart';
import 'package:washnow/providers/order_draft_provider.dart';
import 'package:washnow/providers/orders_provider.dart';
import 'package:washnow/providers/services_provider.dart';

void main() {
  testWidgets(
    'Home hero, active order, services, and time labels fit at 360x640',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final oldShowStudentTag = AppConfig.showStudentTag;
      AppConfig.showStudentTag = true;
      addTearDown(() => AppConfig.showStudentTag = oldShowStudentTag);

      final address = const Address(
        id: 'address-1',
        province: 'Cotabato',
        municipality: 'Tulunan',
        barangay: 'Poblacion',
        street: '10 Rizal St',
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
        initialOrders: [
          _order(status: OrderStatus.washing, id: 'active-order'),
          _order(status: OrderStatus.completed, id: 'past-order'),
        ],
      );
      final servicesRepository = MockServicesRepository(
        initialServices: const [
          LaundryService(
            id: 'service-1',
            name: 'Wash & Fold',
            description: 'Everyday wash and fold service',
            rate: 50,
            unit: ServiceUnit.kg,
          ),
        ],
      );
      final auth = AuthProvider(authRepository: authRepository);
      await tester.runAsync(
        () => auth.login('maria@example.com', 'Password123'),
      );
      final services = ServicesProvider(servicesRepository: servicesRepository);
      final orders = OrdersProvider(ordersRepository: ordersRepository);
      final draft = OrderDraftProvider();
      addTearDown(() {
        auth.dispose();
        services.dispose();
        orders.dispose();
        draft.dispose();
        servicesRepository.dispose();
        ordersRepository.dispose();
      });

      Widget wrap(Widget page) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: auth),
            ChangeNotifierProvider.value(value: services),
            ChangeNotifierProvider.value(value: orders),
            ChangeNotifierProvider.value(value: draft),
          ],
          child: MaterialApp(theme: WashNowTheme.lightTheme, home: page),
        );
      }

      for (final size in [const Size(360, 640), const Size(412, 915)]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(wrap(const HomePage()));
        await tester.pumpAndSettle();

        final hero = find.byKey(const ValueKey('home-hero'));
        expect(tester.getRect(hero).width, size.width);
        final bubbles = find.descendant(
          of: hero,
          matching: find.byType(CustomPaint),
        );
        expect(tester.getSize(bubbles.first).width, size.width);
        final heroContainer = tester.widget<Container>(
          find.descendant(of: hero, matching: find.byType(Container)).first,
        );
        expect(
          (heroContainer.decoration! as BoxDecoration).borderRadius,
          AppRadius.heroBottom,
        );
        expect(tester.takeException(), isNull);
      }

      tester.view.physicalSize = const Size(360, 640);
      await tester.pumpWidget(wrap(const HomePage()));
      await tester.pumpAndSettle();

      final hour = DateTime.now().hour;
      final greeting = hour < 12
          ? 'Good morning, Maria'
          : hour < 17
          ? 'Good afternoon, Maria'
          : 'Good evening, Maria';
      expect(find.text(greeting), findsOneWidget);
      expect(find.text('DC Laundry • Tulunan'), findsOneWidget);
      expect(find.text('Student · ${AppConfig.studentName}'), findsOneWidget);
      expect(find.textContaining('Pickup:'), findsOneWidget);
      expect(find.text('Washing · Step 3 of 5'), findsOneWidget);
      for (final stage in OrderStatus.values.take(
        OrderStatus.washing.stepIndex + 1,
      )) {
        final segment = tester.widget<Container>(
          find.byKey(ValueKey('home-status-progress-${stage.name}')),
        );
        expect(
          (segment.decoration! as BoxDecoration).color,
          stage.stepIndex < OrderStatus.washing.stepIndex
              ? AppColors.cobalt
              : StatusChip.getStatusColor(stage),
        );
      }
      expect(tester.takeException(), isNull);

      final heroRect = tester.getRect(find.byKey(const ValueKey('home-hero')));
      final orderCardRect = tester.getRect(
        find.byKey(const ValueKey('home-active-order-card')),
      );
      expect(orderCardRect.top, greaterThan(heroRect.top));
      expect(
        tester.getRect(find.text('Student · ${AppConfig.studentName}')).bottom,
        lessThan(orderCardRect.top),
      );
      expect(orderCardRect.top, lessThan(heroRect.bottom));
      expect(orderCardRect.bottom, greaterThan(heroRect.bottom));
      expect(
        tester.getRect(find.text('Book a Pickup')).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(NavigationBar)).top),
      );

      await tester.drag(find.byType(ListView).first, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('₱50.00 per kg'), findsOneWidget);
      expect(find.text('Free Home Pickup in Tulunan'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(wrap(const OrderHistoryPage()));
      await tester.pumpAndSettle();
      expect(find.textContaining('Pickup:'), findsOneWidget);
      await tester.tap(find.text('Past'));
      await tester.pumpAndSettle();
      expect(
        find.text('Placed: ${Formatters.dateTime(DateTime(2026, 12, 14, 10))}'),
        findsOneWidget,
      );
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
