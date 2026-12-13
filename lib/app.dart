import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'core/routes.dart';
import 'core/config.dart';
import 'data/repositories/repositories.dart';
import 'providers/auth_provider.dart';
import 'providers/services_provider.dart';
import 'providers/order_draft_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/admin_provider.dart';
import 'providers/inventory_provider.dart';

class WashNowApp extends StatefulWidget {
  const WashNowApp({super.key});

  @override
  State<WashNowApp> createState() => _WashNowAppState();
}

class _WashNowAppState extends State<WashNowApp> {
  late final AuthRepository _authRepo;
  late final ServicesRepository _servicesRepo;
  late final OrdersRepository _ordersRepo;
  late final CustomersRepository _customersRepo;
  late final InventoryRepository _inventoryRepo;

  @override
  void initState() {
    super.initState();
    if (AppConfig.useMockData) {
      final mockAuth = MockAuthRepository();
      final mockOrders = MockOrdersRepository();
      _authRepo = mockAuth;
      _servicesRepo = MockServicesRepository();
      _ordersRepo = mockOrders;
      _customersRepo = MockCustomersRepository(mockAuth, mockOrders);
      _inventoryRepo = FakeInventoryRepository();
    } else {
      _authRepo = FirebaseAuthRepository();
      _servicesRepo = FirebaseServicesRepository();
      _ordersRepo = FirebaseOrdersRepository();
      _customersRepo = FirebaseCustomersRepository();
      _inventoryRepo = FirebaseInventoryRepository();
    }
  }

  @override
  void dispose() {
    final services = _servicesRepo;
    if (services is MockServicesRepository) {
      services.dispose();
    }
    final orders = _ordersRepo;
    if (orders is MockOrdersRepository) {
      orders.dispose();
    }
    final inventory = _inventoryRepo;
    if (inventory is FakeInventoryRepository) {
      inventory.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository: _authRepo),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ServicesProvider>(
          create: (_) => ServicesProvider(
            servicesRepository: _servicesRepo,
            autoSubscribe: false,
          ),
          update: (_, auth, prev) =>
              prev!..syncAuth(isAuthenticated: auth.isAuthenticated),
        ),
        ChangeNotifierProvider(
          create: (_) => OrderDraftProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => OrdersProvider(ordersRepository: _ordersRepo),
        ),
        ChangeNotifierProxyProvider<AuthProvider, AdminProvider>(
          create: (_) => AdminProvider(
            ordersRepository: _ordersRepo,
            customersRepository: _customersRepo,
            servicesRepository: _servicesRepo,
            autoSubscribe: false,
          ),
          update: (_, auth, prev) => prev!
            ..syncAuth(
              isStaff: auth.isStaff,
              userId: auth.currentUser?.id,
            ),
        ),
        ChangeNotifierProxyProvider<AuthProvider, InventoryProvider>(
          create: (_) => InventoryProvider(
            inventoryRepository: _inventoryRepo,
            autoSubscribe: false,
          ),
          update: (_, auth, prev) => prev!
            ..syncAuth(
              isStaff: auth.isStaff,
              userId: auth.currentUser?.id,
            ),
        ),
      ],
      child: MaterialApp(
        navigatorKey: Routes.navigatorKey,
        title: 'WashNow',
        debugShowCheckedModeBanner: false,
        theme: WashNowTheme.lightTheme,
        initialRoute: Routes.loading,
        onGenerateRoute: Routes.onGenerateRoute,
      ),
    );
  }
}
