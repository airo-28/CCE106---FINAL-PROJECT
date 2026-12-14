import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:washnow/core/theme.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/features/customer/order_history_page.dart';
import 'package:washnow/providers/auth_provider.dart';
import 'package:washnow/providers/orders_provider.dart';

void main() {
  testWidgets('My Orders tabs stay visible on the white AppBar at 360x640',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final ordersRepository = MockOrdersRepository();
    addTearDown(ordersRepository.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AuthProvider(authRepository: MockAuthRepository()),
          ),
          ChangeNotifierProvider(
            create: (_) => OrdersProvider(ordersRepository: ordersRepository),
          ),
        ],
        child: MaterialApp(
          theme: WashNowTheme.lightTheme,
          home: const OrderHistoryPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final tabBar = tester.widget<TabBar>(find.byType(TabBar));
    expect(tabBar.labelColor, AppColors.cobalt);
    expect(tabBar.unselectedLabelColor, AppColors.textMuted);
    expect(tabBar.indicatorColor, AppColors.cobalt);
    expect(find.text('Active Orders'), findsOneWidget);
    expect(find.text('Past Orders'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
