import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../shared/washnow_app_bar.dart';

class AdminShell extends StatefulWidget {
  final Widget child;
  final String? title;

  const AdminShell({
    super.key,
    required this.child,
    this.title,
  });

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  bool _railExtended = false;

  int _getSelectedIndex(String? currentRoute) {
    if (currentRoute == Routes.adminDashboard) return 0;
    if (currentRoute == Routes.adminOrders ||
        currentRoute == Routes.adminOrderDetails) {
      return 1;
    }
    if (currentRoute == Routes.adminSchedule) return 2;
    if (currentRoute == Routes.adminCustomers) return 3;
    if (currentRoute == Routes.adminServices) return 4;
    if (currentRoute == Routes.adminSalesReport) return 5;
    return 0;
  }

  void _onNavigate(int index, BuildContext context) {
    switch (index) {
      case 0:
        Navigator.of(context).pushReplacementNamed(Routes.adminDashboard);
        break;
      case 1:
        Navigator.of(context).pushReplacementNamed(Routes.adminOrders);
        break;
      case 2:
        Navigator.of(context).pushReplacementNamed(Routes.adminSchedule);
        break;
      case 3:
        Navigator.of(context).pushReplacementNamed(Routes.adminCustomers);
        break;
      case 4:
        Navigator.of(context).pushReplacementNamed(Routes.adminServices);
        break;
      case 5:
        Navigator.of(context).pushReplacementNamed(Routes.adminSalesReport);
        break;
      case 6:
        // Log out
        context.read<AuthProvider>().logout();
        Navigator.of(context)
            .pushNamedAndRemoveUntil(Routes.login, (route) => false);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentRoute = ModalRoute.of(context)?.settings.name;
    final selectedIndex = _getSelectedIndex(currentRoute);
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 600;

    final String pageTitle = widget.title ??
        switch (selectedIndex) {
          0 => 'Admin Dashboard',
          1 => 'Manage Orders',
          2 => 'Schedule',
          3 => 'Customers',
          4 => 'Laundry Services',
          5 => 'Sales Reports',
          _ => 'WashNow Admin',
        };

    if (isWide) {
      return Scaffold(
        appBar: WashNowAppBar(
          title: pageTitle,
          actions: [
            IconButton(
              icon: Icon(_railExtended ? Icons.menu_open : Icons.menu),
              onPressed: () => setState(() => _railExtended = !_railExtended),
            ),
          ],
        ),
        body: Row(
          children: [
            NavigationRail(
              extended: _railExtended,
              selectedIndex: selectedIndex,
              onDestinationSelected: (idx) => _onNavigate(idx, context),
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  children: [
                    const CircleAvatar(
                      backgroundColor: WashNowTheme.primaryBlue,
                      child: Icon(Icons.admin_panel_settings, color: Colors.white),
                    ),
                    if (_railExtended) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'Hello, Admin',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Text(
                        'DC Laundry Tulunan',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ],
                ),
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: Text('Dashboard'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long),
                  label: Text('Orders'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month),
                  label: Text('Schedule'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.people_outline),
                  selectedIcon: Icon(Icons.people),
                  label: Text('Customers'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.local_laundry_service_outlined),
                  selectedIcon: Icon(Icons.local_laundry_service),
                  label: Text('Services'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.bar_chart_outlined),
                  selectedIcon: Icon(Icons.bar_chart),
                  label: Text('Sales Reports'),
                ),
              ],
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: IconButton(
                      icon: const Icon(Icons.logout, color: Colors.red),
                      tooltip: 'Log Out',
                      onPressed: () => _onNavigate(6, context),
                    ),
                  ),
                ),
              ),
            ),
            const VerticalDivider(thickness: 1, width: 1),
            Expanded(child: widget.child),
          ],
        ),
      );
    }

    // Phone layout with Drawer
    return Scaffold(
      appBar: WashNowAppBar(title: pageTitle),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: WashNowTheme.primaryBlue),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.admin_panel_settings_rounded,
                  size: 42,
                  color: WashNowTheme.primaryBlue,
                ),
              ),
              accountName: const Text(
                'Hello, Admin',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              accountEmail: const Text('DC Laundry • Tulunan, Cotabato'),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard_outlined),
              title: const Text('Dashboard'),
              selected: selectedIndex == 0,
              onTap: () {
                Navigator.of(context).pop();
                _onNavigate(0, context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: const Text('Orders'),
              selected: selectedIndex == 1,
              onTap: () {
                Navigator.of(context).pop();
                _onNavigate(1, context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_month_outlined),
              title: const Text('Schedule'),
              selected: selectedIndex == 2,
              onTap: () {
                Navigator.of(context).pop();
                _onNavigate(2, context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.people_outline),
              title: const Text('Customers'),
              selected: selectedIndex == 3,
              onTap: () {
                Navigator.of(context).pop();
                _onNavigate(3, context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.local_laundry_service_outlined),
              title: const Text('Services'),
              selected: selectedIndex == 4,
              onTap: () {
                Navigator.of(context).pop();
                _onNavigate(4, context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.bar_chart_outlined),
              title: const Text('Sales Reports'),
              selected: selectedIndex == 5,
              onTap: () {
                Navigator.of(context).pop();
                _onNavigate(5, context);
              },
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Log Out', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.of(context).pop();
                _onNavigate(6, context);
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      body: widget.child,
    );
  }
}
