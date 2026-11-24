import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../data/services/seed_data.dart';
import '../providers/auth_provider.dart';
import '../providers/order_draft_provider.dart';
import '../providers/services_provider.dart';

class DemoMenuOverlay extends StatefulWidget {
  final Widget child;

  const DemoMenuOverlay({super.key, required this.child});

  @override
  State<DemoMenuOverlay> createState() => _DemoMenuOverlayState();
}

class _DemoMenuOverlayState extends State<DemoMenuOverlay> {
  Offset _fabPosition = const Offset(16, 120);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned(
          left: _fabPosition.dx,
          top: _fabPosition.dy,
          child: GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                _fabPosition += details.delta;
              });
            },
            child: Material(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              color: Colors.deepPurple,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _showDemoMenu(context),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.menu_book, size: 16, color: Colors.white),
                      SizedBox(width: 6),
                      Text(
                        'Demo Menu',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showDemoMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => _DemoMenuSheet(
        parentContext: context,
      ),
    );
  }
}

class _DemoMenuSheet extends StatelessWidget {
  final BuildContext parentContext;

  const _DemoMenuSheet({required this.parentContext});

  Future<void> _loginAs(BuildContext ctx, String email, String password) async {
    final auth = ctx.read<AuthProvider>();
    await auth.login(email, password);
  }

  void _navigateTo(BuildContext ctx, String routeName, [Object? arguments]) {
    Navigator.of(ctx).pop(); // Close bottom sheet
    final nav = Navigator.of(parentContext);
    nav.pushNamed(routeName, arguments: arguments);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'WashNow Demo Navigator',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                          ),
                        ),
                        Text(
                          'Instant jump to any of the 20 paper screens',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _buildSectionHeader('Customer Screens (Screens 1 – 12)'),
                _buildMenuItem(
                  context,
                  num: '1',
                  title: 'Loading Page',
                  subtitle: 'WashNow logo splash + tagline',
                  account: 'Any',
                  onTap: () => _navigateTo(context, Routes.loading),
                ),
                _buildMenuItem(
                  context,
                  num: '2',
                  title: 'Login Page',
                  subtitle: 'Sign-in form, demo accounts tile',
                  account: 'Logged Out',
                  onTap: () async {
                    await parentContext.read<AuthProvider>().logout();
                    if (!context.mounted) return;
                    _navigateTo(context, Routes.login);
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '3',
                  title: 'Register Page',
                  subtitle: 'Customer registration with PSGC dropdowns',
                  account: 'Logged Out',
                  onTap: () async {
                    await parentContext.read<AuthProvider>().logout();
                    if (!context.mounted) return;
                    _navigateTo(context, Routes.register);
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '4',
                  title: 'Home Page (Dashboard)',
                  subtitle: 'Active washing order card, services catalog',
                  account: 'customer@washnow.demo (Maria Santos)',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoCustomerEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    _navigateTo(context, Routes.home);
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '5',
                  title: 'Select Service Page',
                  subtitle: 'Step 1 of 3: Service radio cards, quantity, subtotal',
                  account: 'customer@washnow.demo',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoCustomerEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    final draft = parentContext.read<OrderDraftProvider>();
                    draft.reset();
                    final svcs =
                        parentContext.read<ServicesProvider>().activeServices;
                    if (svcs.isNotEmpty) draft.setService(svcs.first);
                    _navigateTo(context, Routes.selectService);
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '6',
                  title: 'Pickup and Delivery Page',
                  subtitle: 'Step 2 of 3: Segmented buttons, schedule picker, address',
                  account: 'customer@washnow.demo',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoCustomerEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    final draft = parentContext.read<OrderDraftProvider>();
                    draft.reset();
                    final svcs =
                        parentContext.read<ServicesProvider>().activeServices;
                    if (svcs.isNotEmpty) draft.setService(svcs.first);
                    _navigateTo(context, Routes.pickupDelivery);
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '7',
                  title: 'Checkout and Payment Page',
                  subtitle: 'Step 3 of 3: Order summary, GCash radio, weighing note',
                  account: 'customer@washnow.demo',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoCustomerEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    final draft = parentContext.read<OrderDraftProvider>();
                    draft.reset();
                    final svcs =
                        parentContext.read<ServicesProvider>().activeServices;
                    if (svcs.isNotEmpty) draft.setService(svcs.first);
                    draft.setScheduledAt(
                        DateTime.now().add(const Duration(hours: 3)));
                    final user = parentContext.read<AuthProvider>().currentUser;
                    if (user != null && user.savedAddresses.isNotEmpty) {
                      draft.setAddress(user.savedAddresses.first);
                    }
                    _navigateTo(context, Routes.checkoutPayment);
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '8',
                  title: 'Order Confirmation Page',
                  subtitle: 'Lottie success animation, order summary, tracking button',
                  account: 'customer@washnow.demo',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoCustomerEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    _navigateTo(
                      context,
                      Routes.orderConfirmation,
                      'order-maria-placed',
                    );
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '9',
                  title: 'Order Tracking Page',
                  subtitle: 'Live Stepper (Washing stage), order details',
                  account: 'customer@washnow.demo',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoCustomerEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    _navigateTo(
                      context,
                      Routes.orderTracking,
                      'order-maria-washing',
                    );
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '10',
                  title: 'Order History Page',
                  subtitle: 'Active & Past tabs, reorder buttons',
                  account: 'customer@washnow.demo',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoCustomerEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    _navigateTo(context, Routes.orderHistory);
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '11',
                  title: 'Empty Order History Message',
                  subtitle: 'Illustration, "No orders yet", Book Pickup button',
                  account: 'newuser@washnow.demo (Juan Dela Cruz)',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoNewUserEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    _navigateTo(context, Routes.orderHistory);
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '12',
                  title: 'Profile Page',
                  subtitle: 'User details, saved addresses in Tulunan, Log Out',
                  account: 'customer@washnow.demo',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoCustomerEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    _navigateTo(context, Routes.profile);
                  },
                ),

                const SizedBox(height: 16),
                _buildSectionHeader('Admin Screens (Screens 13 – 20)'),
                _buildMenuItem(
                  context,
                  num: '13',
                  title: 'Layout Sidebar (Admin)',
                  subtitle: 'Drawer open over Dashboard / NavigationRail',
                  account: 'admin@washnow.demo',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoAdminEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    _navigateTo(context, Routes.adminDashboard);
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '14',
                  title: 'Dashboard Page (Admin)',
                  subtitle: 'Stat cards, fl_chart line chart, recent orders',
                  account: 'admin@washnow.demo',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoAdminEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    _navigateTo(context, Routes.adminDashboard);
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '15',
                  title: 'Orders Page (Admin)',
                  subtitle: 'Order search, status filter chips, Walk-in button',
                  account: 'admin@washnow.demo',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoAdminEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    _navigateTo(context, Routes.adminOrders);
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '16',
                  title: 'Order Details & Update Status',
                  subtitle: 'Weighed weight, status Stepper, next status button',
                  account: 'admin@washnow.demo',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoAdminEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    _navigateTo(
                      context,
                      Routes.adminOrderDetails,
                      'order-maria-washing',
                    );
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '17',
                  title: 'Pickup & Delivery Schedule',
                  subtitle: 'Horizontal date selector, grouped by time & barangay',
                  account: 'admin@washnow.demo',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoAdminEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    _navigateTo(context, Routes.adminSchedule);
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '18',
                  title: 'Customers Page (Admin)',
                  subtitle: 'Customer contact directory, barangay, order count',
                  account: 'admin@washnow.demo',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoAdminEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    _navigateTo(context, Routes.adminCustomers);
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '19',
                  title: 'Services Page (Admin)',
                  subtitle: 'Catalog CRUD, active switches, delivery fee setting',
                  account: 'admin@washnow.demo',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoAdminEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    _navigateTo(context, Routes.adminServices);
                  },
                ),
                _buildMenuItem(
                  context,
                  num: '20',
                  title: 'Sales Report Page (Admin)',
                  subtitle: 'Date range picker, fl_chart bar chart, PDF export',
                  account: 'admin@washnow.demo',
                  onTap: () async {
                    await _loginAs(
                      parentContext,
                      SeedData.demoAdminEmail,
                      SeedData.demoPassword,
                    );
                    if (!context.mounted) return;
                    _navigateTo(context, Routes.adminSalesReport);
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: WashNowTheme.primaryBlue,
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required String num,
    required String title,
    required String subtitle,
    required String account,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        dense: true,
        leading: CircleAvatar(
          radius: 14,
          backgroundColor: Colors.deepPurple.shade50,
          child: Text(
            num,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle, style: const TextStyle(fontSize: 11)),
            Text(
              'Account: $account',
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
        onTap: onTap,
      ),
    );
  }
}
