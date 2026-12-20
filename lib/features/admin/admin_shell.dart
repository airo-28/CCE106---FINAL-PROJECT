import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models/app_user.dart';
import '../../data/services/permissions.dart';
import '../../providers/auth_provider.dart';
import '../shared/shared.dart';

class _AdminNavItem {
  final String route;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool Function(UserRole role) isAllowed;

  const _AdminNavItem({
    required this.route,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.isAllowed,
  });
}

class AdminShell extends StatefulWidget {
  final Widget child;
  final String? title;

  const AdminShell({super.key, required this.child, this.title});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  bool _railExtended = false;

  static final List<_AdminNavItem> _allNavItems = [
    _AdminNavItem(
      route: Routes.adminDashboard,
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      isAllowed: Permissions.canViewDashboardAndReports,
    ),
    _AdminNavItem(
      route: Routes.adminOrders,
      label: 'Orders',
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long,
      isAllowed: Permissions.canViewAllOrders,
    ),
    _AdminNavItem(
      route: Routes.adminSchedule,
      label: 'Schedule',
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month,
      isAllowed: Permissions.canViewSchedule,
    ),
    _AdminNavItem(
      route: Routes.adminCustomers,
      label: 'Customers',
      icon: Icons.people_outline,
      selectedIcon: Icons.people,
      isAllowed: Permissions.canViewCustomers,
    ),
    _AdminNavItem(
      route: Routes.adminServices,
      label: 'Services',
      icon: Icons.local_laundry_service_outlined,
      selectedIcon: Icons.local_laundry_service,
      isAllowed: Permissions.canManageServices,
    ),
    _AdminNavItem(
      route: Routes.adminInventory,
      label: 'Inventory',
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2,
      isAllowed: Permissions.canViewInventory,
    ),
    _AdminNavItem(
      route: Routes.adminSalesReport,
      label: 'Sales Reports',
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart,
      isAllowed: Permissions.canViewDashboardAndReports,
    ),
  ];

  bool _isRouteAllowed(String? route, UserRole role) {
    switch (route) {
      case Routes.adminDashboard:
      case Routes.adminSalesReport:
        return Permissions.canViewDashboardAndReports(role);
      case Routes.adminServices:
      case Routes.adminServiceUsage:
        return Permissions.canManageServices(role);
      case Routes.adminOrders:
      case Routes.adminOrderDetails:
        return Permissions.canViewAllOrders(role);
      case Routes.adminSchedule:
        return Permissions.canViewSchedule(role);
      case Routes.adminCustomers:
        return Permissions.canViewCustomers(role);
      case Routes.adminInventory:
      case Routes.adminInventoryDetails:
        return Permissions.canViewInventory(role);
      default:
        return Permissions.canAccessAdminShell(role);
    }
  }

  int _getSelectedIndex(String? currentRoute, List<_AdminNavItem> items) {
    String matchRoute = currentRoute ?? '';
    if (matchRoute == Routes.adminOrderDetails) matchRoute = Routes.adminOrders;
    if (matchRoute == Routes.adminServiceUsage) {
      matchRoute = Routes.adminServices;
    }
    if (matchRoute == Routes.adminInventoryDetails) {
      matchRoute = Routes.adminInventory;
    }
    final idx = items.indexWhere((i) => i.route == matchRoute);
    return idx >= 0 ? idx : 0;
  }

  String _titleForRoute(String? route, UserRole role) {
    if (widget.title != null) return widget.title!;
    switch (route) {
      case Routes.adminDashboard:
        return 'Admin Dashboard';
      case Routes.adminOrders:
      case Routes.adminOrderDetails:
        return 'Manage Orders';
      case Routes.adminSchedule:
        return 'Schedule';
      case Routes.adminCustomers:
        return 'Customers';
      case Routes.adminServices:
        return 'Laundry Services';
      case Routes.adminServiceUsage:
        return 'Service Usage Setup';
      case Routes.adminInventory:
        return 'Inventory';
      case Routes.adminInventoryDetails:
        return 'Inventory Item Details';
      case Routes.adminSalesReport:
        return 'Sales Reports';
      default:
        return role == UserRole.cashier ? 'WashNow Cashier' : 'WashNow Admin';
    }
  }

  void _logout(BuildContext context) {
    context.read<AuthProvider>().logout();
    Navigator.of(context)
        .pushNamedAndRemoveUntil(Routes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final role = context.select<AuthProvider, UserRole>((a) => a.role);
    final navItems = _allNavItems.where((i) => i.isAllowed(role)).toList();
    final currentRoute = ModalRoute.of(context)?.settings.name;
    final selectedIndex = _getSelectedIndex(currentRoute, navItems);
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 600;
    final pageTitle = _titleForRoute(currentRoute, role);
    final staffTitle = role == UserRole.cashier
        ? 'WashNow Cashier'
        : 'WashNow Admin';

    final bodyContent = _isRouteAllowed(currentRoute, role)
        ? widget.child
        : EmptyState(
            icon: Icons.lock_outline,
            title: 'Access restricted',
            message: 'Your role does not have permission to view this page.',
            actionLabel: 'Go to Orders',
            onAction: () =>
                Navigator.of(context).pushReplacementNamed(Routes.adminOrders),
          );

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
              unselectedIconTheme: const IconThemeData(
                color: AppColors.textMuted,
              ),
              selectedLabelTextStyle: AppTextStyles.label.copyWith(
                color: AppColors.cobalt,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelTextStyle: AppTextStyles.label,
              extended: _railExtended,
              selectedIndex: selectedIndex,
              onDestinationSelected: (idx) =>
                  Navigator.of(context)
                      .pushReplacementNamed(navItems[idx].route),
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cobaltTint,
                          borderRadius: AppRadius.tagAll,
                          border: Border.all(
                            color: AppColors.cobalt.withAlpha(50),
                          ),
                        ),
                        child: Text(
                          role == UserRole.cashier ? 'Cashier' : 'Admin',
                          style: AppTextStyles.label.copyWith(
                            fontSize: 11,
                            color: AppColors.cobalt,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 168),
                        child: Text(
                          staffTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Text(
                        'DC Laundry Tulunan',
                        style: AppTextStyles.label,
                      ),
                    ],
                  ],
                ),
              ),
              destinations: navItems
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
                      onPressed: () => _logout(context),
                    ),
                  ),
                ),
              ),
            ),
            const VerticalDivider(thickness: 1, width: 1),
            Expanded(child: bodyContent),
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
            BrandHero(
              borderRadius: AppRadius.heroBottom,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                MediaQuery.paddingOf(context).top + AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Row(
                children: [
                  const WashNowLogo(
                    size: 56,
                    padding: 5,
                    borderRadius: AppRadius.control,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          staffTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleMedium.copyWith(
                            color: Colors.white,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(30),
                            borderRadius: AppRadius.tagAll,
                            border: Border.all(
                              color: Colors.white.withAlpha(70),
                            ),
                          ),
                          child: Text(
                            role == UserRole.cashier
                                ? 'Cashier access'
                                : 'Admin access',
                            style: AppTextStyles.label.copyWith(
                              fontSize: 11,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'DC Laundry • Tulunan, Cotabato',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.label.copyWith(
                            color: Colors.white.withAlpha(220),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.md,
                ),
                itemCount: navItems.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.xs),
                itemBuilder: (context, index) {
                  final item = navItems[index];
                  final isSelected = selectedIndex == index;
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.controlAll,
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.cobalt.withAlpha(50)
                            : Colors.transparent,
                      ),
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
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushReplacementNamed(item.route);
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
                  side: BorderSide(color: AppColors.error.withAlpha(40)),
                ),
                tileColor: AppColors.errorSurface,
                leading: const Icon(Icons.logout, color: AppColors.error),
                title: Text(
                  'Log Out',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  _logout(context);
                },
              ),
            ),
          ],
        ),
      ),
      body: bodyContent,
    );
  }
}
