import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'core/routes.dart';
import 'core/config.dart';
import 'providers/auth_provider.dart';
import 'providers/services_provider.dart';
import 'providers/order_draft_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/admin_provider.dart';
import 'demo/demo_menu.dart';

class WashNowApp extends StatelessWidget {
  const WashNowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ServicesProvider()),
        ChangeNotifierProvider(create: (_) => OrderDraftProvider()),
        ChangeNotifierProvider(create: (_) => OrdersProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
      ],
      child: MaterialApp(
        title: 'WashNow',
        debugShowCheckedModeBanner: false,
        theme: WashNowTheme.lightTheme,
        initialRoute: Routes.loading,
        onGenerateRoute: Routes.onGenerateRoute,
        builder: (context, child) {
          if (AppConfig.demoMenuEnabled) {
            return DemoMenuOverlay(child: child!);
          }
          return child!;
        },
      ),
    );
  }
}
