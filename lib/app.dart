import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'core/routes.dart';
import 'core/config.dart';
import 'data/repositories/mock_auth_repository.dart';
import 'data/repositories/mock_services_repository.dart';
import 'data/repositories/mock_orders_repository.dart';
import 'data/repositories/mock_customers_repository.dart';
import 'providers/auth_provider.dart';
import 'providers/services_provider.dart';
import 'providers/order_draft_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/admin_provider.dart';
import 'demo/demo_menu.dart';

class WashNowApp extends StatefulWidget {
  const WashNowApp({super.key});

  @override
  State<WashNowApp> createState() => _WashNowAppState();
}

class _WashNowAppState extends State<WashNowApp> {
  late final MockAuthRepository _authRepo;
  late final MockServicesRepository _servicesRepo;
  late final MockOrdersRepository _ordersRepo;
  late final MockCustomersRepository _customersRepo;

  @override
  void initState() {
    super.initState();
    _authRepo = MockAuthRepository();
    _servicesRepo = MockServicesRepository();
    _ordersRepo = MockOrdersRepository();
    _customersRepo = MockCustomersRepository(_authRepo, _ordersRepo);
  }

  @override
  void dispose() {
    _servicesRepo.dispose();
    _ordersRepo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository: _authRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => ServicesProvider(servicesRepository: _servicesRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => OrderDraftProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => OrdersProvider(ordersRepository: _ordersRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => AdminProvider(
            ordersRepository: _ordersRepo,
            customersRepository: _customersRepo,
            servicesRepository: _servicesRepo,
          ),
        ),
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
