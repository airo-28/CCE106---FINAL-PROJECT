import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/features/admin/inventory_page.dart';
import 'package:washnow/features/admin/orders_page.dart';
import 'package:washnow/features/shared/app_svg_icon.dart';
import 'package:washnow/features/shared/status_chip.dart';
import 'package:washnow/providers/admin_provider.dart';
import 'package:washnow/providers/auth_provider.dart';
import 'package:washnow/providers/inventory_provider.dart';
import 'package:washnow/providers/services_provider.dart';

void main() {
  testWidgets(
    'OrdersPage displays all status chips without clipping at 360x640',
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

      const shortLabels = [
        'Placed',
        'Picked up',
        'Washing',
        'Ready',
        'Completed',
      ];
      for (final label in shortLabels) {
        expect(find.text(label), findsOneWidget);
      }
      // Every chip stays inside the 360 px viewport (wraps instead of clipping).
      for (final chip in find.byType(ChoiceChip).evaluate()) {
        final rect = tester.getRect(find.byWidget(chip.widget));
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(360));
      }
      final statusFilterChips = tester
          .widgetList<ChoiceChip>(find.byType(ChoiceChip))
          .skip(1);
      for (final chip in statusFilterChips) {
        expect(chip.visualDensity, VisualDensity.compact);
        expect(chip.materialTapTargetSize, MaterialTapTargetSize.shrinkWrap);
        expect(chip.labelStyle?.fontSize, 11);
      }
      for (final (index, status) in OrderStatus.values.indexed) {
        final avatar = statusFilterChips.elementAt(index).avatar;
        expect(avatar, isA<AppSvgIcon>());
        expect(
          (avatar! as AppSvgIcon).color,
          StatusChip.getStatusColor(status),
        );
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'InventoryPage displays all category chips without clipping at 360x640',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final authRepo = MockAuthRepository();
      final invRepo = FakeInventoryRepository();
      addTearDown(invRepo.dispose);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => AuthProvider(authRepository: authRepo),
            ),
            ChangeNotifierProvider(
              create: (_) => InventoryProvider(inventoryRepository: invRepo),
            ),
          ],
          child: const MaterialApp(home: Scaffold(body: InventoryPage())),
        ),
      );
      await tester.pumpAndSettle();

      for (final cat in InventoryCategory.values) {
        expect(find.text(cat.label), findsOneWidget);
      }
    },
  );
}
