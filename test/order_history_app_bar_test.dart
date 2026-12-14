import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:washnow/core/theme.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/features/customer/order_history_page.dart';
import 'package:washnow/providers/auth_provider.dart';
import 'package:washnow/providers/orders_provider.dart';

void main() {
  testWidgets('My Orders segmented control and empty art fit at 360x640', (
    tester,
  ) async {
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
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: const OrderHistoryPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TabBar), findsNothing);
    expect(
      tester
          .widget<AnimatedAlign>(
            find.byKey(const ValueKey('orders-selected-pill')),
          )
          .duration,
      Duration.zero,
    );
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Past'), findsOneWidget);
    expect(find.byKey(const ValueKey('orders-active-count')), findsOneWidget);
    expect(find.byKey(const ValueKey('orders-past-count')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('empty-active-illustration')),
      findsOneWidget,
    );

    await tester.tap(find.text('Past'));
    await tester.pumpAndSettle();
    expect(find.text('No orders yet'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('empty-past-illustration')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
