import 'package:flutter/material.dart';
import 'motion.dart';

// Customer screens
import '../features/auth/loading_page.dart';
import '../features/auth/login_page.dart';
import '../features/auth/register_page.dart';
import '../features/customer/home_page.dart';
import '../features/customer/select_service_page.dart';
import '../features/customer/pickup_delivery_page.dart';
import '../features/customer/checkout_payment_page.dart';
import '../features/customer/order_confirmation_page.dart';
import '../features/customer/order_tracking_page.dart';
import '../features/customer/order_history_page.dart';
import '../features/customer/profile_page.dart';

// Admin screens
import '../features/admin/admin_shell.dart';
import '../features/admin/dashboard_page.dart';
import '../features/admin/orders_page.dart';
import '../features/admin/order_details_page.dart';
import '../features/admin/schedule_page.dart';
import '../features/admin/customers_page.dart';
import '../features/admin/services_page.dart';
import '../features/admin/sales_report_page.dart';
import '../features/admin/inventory_page.dart';
import '../features/admin/inventory_item_details_page.dart';
import '../features/admin/service_usage_setup_page.dart';

/// Named route constants.
class Routes {
  Routes._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static const String loading = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String selectService = '/book/service';
  static const String pickupDelivery = '/book/pickup-delivery';
  static const String checkoutPayment = '/book/checkout';
  static const String orderConfirmation = '/order-confirmation';
  static const String orderTracking = '/order-tracking';
  static const String orderHistory = '/orders';
  static const String profile = '/profile';

  // Admin
  static const String adminDashboard = '/admin';
  static const String adminOrders = '/admin/orders';
  static const String adminOrderDetails = '/admin/orders/details';
  static const String adminSchedule = '/admin/schedule';
  static const String adminCustomers = '/admin/customers';
  static const String adminServices = '/admin/services';
  static const String adminServiceUsage = '/admin/services/usage';
  static const String adminInventory = '/admin/inventory';
  static const String adminInventoryDetails = '/admin/inventory/details';
  static const String adminSalesReport = '/admin/reports';

  /// Route generator using onGenerateRoute for Navigator.
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case loading:
        return _build(const LoadingPage(), settings);
      case login:
        return _build(const LoginPage(), settings);
      case register:
        return _build(const RegisterPage(), settings);
      case home:
        return _build(const HomePage(), settings);
      case selectService:
        return _build(const SelectServicePage(), settings);
      case pickupDelivery:
        return _build(const PickupDeliveryPage(), settings);
      case checkoutPayment:
        return _build(const CheckoutPaymentPage(), settings);
      case orderConfirmation:
        final orderId = _stringArg(settings);
        if (orderId == null) {
          return _build(const OrderHistoryPage(), settings);
        }
        return _build(OrderConfirmationPage(orderId: orderId), settings);
      case orderTracking:
        final orderId = _stringArg(settings);
        if (orderId == null) {
          return _build(const OrderHistoryPage(), settings);
        }
        return _build(OrderTrackingPage(orderId: orderId), settings);
      case orderHistory:
        return _build(const OrderHistoryPage(), settings);
      case profile:
        return _build(const ProfilePage(), settings);
      case adminDashboard:
        return _build(
          const AdminShell(child: DashboardPage()),
          settings,
        );
      case adminOrders:
        return _build(
          const AdminShell(child: OrdersPage()),
          settings,
        );
      case adminOrderDetails:
        final orderId = _stringArg(settings);
        if (orderId == null) {
          return _build(
            const AdminShell(child: OrdersPage()),
            settings,
          );
        }
        return _build(
          AdminShell(child: OrderDetailsPage(orderId: orderId)),
          settings,
        );
      case adminSchedule:
        return _build(
          const AdminShell(child: SchedulePage()),
          settings,
        );
      case adminCustomers:
        return _build(
          const AdminShell(child: CustomersPage()),
          settings,
        );
      case adminServices:
        return _build(
          const AdminShell(child: ServicesPage()),
          settings,
        );
      case adminServiceUsage:
        final serviceId = _stringArg(settings);
        if (serviceId == null) {
          return _build(
            const AdminShell(child: ServicesPage()),
            settings,
          );
        }
        return _build(
          AdminShell(child: ServiceUsageSetupPage(serviceId: serviceId)),
          settings,
        );
      case adminInventory:
        return _build(
          const AdminShell(child: InventoryPage()),
          settings,
        );
      case adminInventoryDetails:
        final itemId = _stringArg(settings);
        if (itemId == null) {
          return _build(
            const AdminShell(child: InventoryPage()),
            settings,
          );
        }
        return _build(
          AdminShell(child: InventoryItemDetailsPage(itemId: itemId)),
          settings,
        );
      case adminSalesReport:
        return _build(
          const AdminShell(child: SalesReportPage()),
          settings,
        );
      default:
        return _build(const LoginPage(), settings);
    }
  }

  static String? _stringArg(RouteSettings settings) {
    final args = settings.arguments;
    if (args is String && args.isNotEmpty) {
      return args;
    }
    return null;
  }

  static PageRoute<dynamic> _build(Widget page, RouteSettings settings) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: AppMotion.normal,
      reverseTransitionDuration: AppMotion.fast,
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (context, animation, _, child) {
        if (AppMotion.reduceMotion(context)) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.curve,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.02),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
