import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../shared/shared.dart';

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

  static const _navItems = [
    (
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
    ),
    (
      label: 'Orders',
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long,
    ),
    (
      label: 'Schedule',
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month,
    ),
    (
      label: 'Customers',
      icon: Icons.people_outline,
      selectedIcon: Icons.people,
    ),
    (
      label: 'Services',
      icon: Icons.local_laundry_service_outlined,
      selectedIcon: Icons.local_laundry_service,
    ),
    (
      label: 'Inventory',
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2,
    ),
    (
      label: 'Sales Reports',
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart,
    ),
  ];

  int _getSelectedIndex(String? currentRoute) {
    if (currentRoute == Routes.adminDashboard) return 0;
    if (currentRoute == Routes.adminOrders ||
        currentRoute == Routes.adminOrderDetails) {
      return 1;
    }
    if (currentRoute == Routes.adminSchedule) return 2;
    if (currentRoute == Routes.adminCustomers) return 3;
    if (currentRoute == Routes.adminServices ||
        currentRoute == Routes.adminServiceUsage) {
      return 4;
    }
    if (currentRoute == Routes.adminInventory ||
        currentRoute == Routes.adminInventoryDetails) {
      return 5;
    }
    if (currentRoute == Routes.adminSalesReport) return 6;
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
        Navigator.of(context).pushReplacementNamed(Routes.adminInventory);
        break;
      case 6:
        Navigator.of(context).pushReplacementNamed(Routes.adminSalesReport);
        break;
      case 7:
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
          4 => currentRoute == Routes.adminServiceUsage
              ? 'Service Usage Setup'
              : 'Laundry Services',
          5 => currentRoute == Routes.adminInventoryDetails
              ? 'Inventory Item Details'
              : 'Inventory',
          6 => 'Sales Reports',
          _ => 'WashNow Admin',
        };

    if (isWide) {
      return Scaffold(
        appBar: WashNowAppBar(
          title: pageTitle,
          actions: [
            IconButton(
              icon: Icon(_railExtended ? Icons.menu_open : Icons.menu),
              tooltip: _railExtended ? 'Collapse sidebar' : 'Expand sidebar',
              onPressed: () => setState(() => _railExtended = !_railExtended),
            ),
          ],
        ),
        body: Row(
          children: [
            NavigationRail(
              backgroundColor: AppColors.surface,
              indicatorColor: AppColors.cobaltTint,
              selectedIconTheme: const IconThemeData(color: AppColors.cobalt),
              unselectedIconTheme:
                  const IconThemeData(color: AppColors.textMuted),
              selectedLabelTextStyle: AppTextStyles.label.copyWith(
                color: AppColors.cobalt,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelTextStyle: AppTextStyles.label,
              extended: _railExtended,
              selectedIndex: selectedIndex,
              onDestinationSelected: (idx) => _onNavigate(idx, context),
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.base),
                child: Column(
                  children: [
                    WashNowLogo(
                      size: _railExtended ? 52 : 40,
                      padding: 4,
                      borderRadius: AppRadius.control,
                    ),
                    if (_railExtended) ...[
                      const SizedBox(height: AppSpacing.sm),
                      const Text(
                        'WashNow Admin',
                        style: AppTextStyles.bodyMedium,
                      ),
                      const Text(
                        'DC Laundry Tulunan',
                        style: AppTextStyles.label,
                      ),
                    ],
                  ],
                ),
              ),
              destinations: _navItems
                  .map(
                    (item) => NavigationRailDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.selectedIcon),
                      label: Text(item.label),
                    ),
                  )
                  .toList(),
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.base),
                    child: IconButton(
                      icon: const Icon(Icons.logout, color: AppColors.error),
                      tooltip: 'Log Out',
                      onPressed: () => _onNavigate(7, context),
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

    return Scaffold(
      appBar: WashNowAppBar(title: pageTitle),
      drawer: Drawer(
        backgroundColor: AppColors.surface,
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppColors.navy),
              currentAccountPicture: const WashNowLogo(
                size: 64,
                padding: 6,
                borderRadius: AppRadius.card,
              ),
              accountName: const Text(
                'WashNow Admin',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              accountEmail: const Text('DC Laundry • Tulunan, Cotabato'),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                itemCount: _navItems.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.xs),
                itemBuilder: (context, index) {
                  final item = _navItems[index];
                  final isSelected = selectedIndex == index;
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.controlAll,
                    ),
                    selected: isSelected,
                    selectedTileColor: AppColors.cobaltTint,
                    leading: Icon(
                      isSelected ? item.selectedIcon : item.icon,
                      color: isSelected
                          ? AppColors.cobalt
                          : AppColors.textSecondary,
                    ),
                    title: Text(
                      item.label,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: isSelected
                            ? AppColors.cobalt
                            : AppColors.textPrimary,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      _onNavigate(index, context);
                    },
                  );
                },
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadius.controlAll,
                ),
                leading: const Icon(Icons.logout, color: AppColors.error),
                title: Text(
                  'Log Out',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.error,
                  ),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  _onNavigate(7, context);
                },
              ),
            ),
          ],
        ),
      ),
      body: widget.child,
    );
  }
}
