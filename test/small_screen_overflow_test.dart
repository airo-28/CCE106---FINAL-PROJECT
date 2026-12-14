import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:washnow/features/admin/dashboard_page.dart';
import 'package:washnow/features/admin/sales_report_page.dart';
import 'package:washnow/features/customer/home_page.dart';
import 'package:washnow/features/shared/shared.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/providers/admin_provider.dart';
import 'package:washnow/providers/auth_provider.dart';
import 'package:washnow/providers/inventory_provider.dart';
import 'package:washnow/providers/order_draft_provider.dart';
import 'package:washnow/providers/orders_provider.dart';
import 'package:washnow/providers/services_provider.dart';

void main() {
  testWidgets(
    'SalesReportPage empty state and short date range fit at 360x640 without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final authRepo = MockAuthRepository();
      final ordersRepo = MockOrdersRepository();
      final servicesRepo = MockServicesRepository();
      final customersRepo = MockCustomersRepository(authRepo, ordersRepo);
      final invRepo = FakeInventoryRepository();
      addTearDown(() {
        ordersRepo.dispose();
        servicesRepo.dispose();
        invRepo.dispose();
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
          child: const MaterialApp(home: SalesReportPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No paid orders'), findsOneWidget);
      expect(find.text('Export PDF'), findsOneWidget);
    },
  );

  testWidgets('DashboardPage and HomePage render at 360x640 without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final authRepo = MockAuthRepository();
    final ordersRepo = MockOrdersRepository();
    final servicesRepo = MockServicesRepository();
    final customersRepo = MockCustomersRepository(authRepo, ordersRepo);
    final invRepo = FakeInventoryRepository();
    addTearDown(() {
      ordersRepo.dispose();
      servicesRepo.dispose();
      invRepo.dispose();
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
          ChangeNotifierProvider(create: (_) => OrderDraftProvider()),
          ChangeNotifierProvider(
            create: (_) => OrdersProvider(ordersRepository: ordersRepo),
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
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AuthProvider(authRepository: authRepo),
          ),
          ChangeNotifierProvider(
            create: (_) => ServicesProvider(servicesRepository: servicesRepo),
          ),
          ChangeNotifierProvider(create: (_) => OrderDraftProvider()),
          ChangeNotifierProvider(
            create: (_) => OrdersProvider(ordersRepository: ordersRepo),
          ),
        ],
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    final pickupCard = find.ancestor(
      of: find.text('Free Home Pickup in Tulunan'),
      matching: find.byType(AppCard),
    );
    final pickupCardRect = tester.getRect(pickupCard);
    final bookButtonRect = tester.getRect(find.text('Book a Pickup'));
    expect(pickupCardRect.bottom, lessThanOrEqualTo(bookButtonRect.top));
  });
}
