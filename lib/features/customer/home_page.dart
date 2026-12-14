import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/motion.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_draft_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/services_provider.dart';
import '../shared/shared.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final int _navIndex = 0;

  void _onNavigationItemTapped(int index) {
    if (index == _navIndex) return;
    if (index == 1) {
      Navigator.of(context).pushReplacementNamed(Routes.orderHistory);
    } else if (index == 2) {
      Navigator.of(context).pushReplacementNamed(Routes.profile);
    }
  }

  void _startBooking([LaundryService? service]) {
    final draft = context.read<OrderDraftProvider>();
    draft.reset();
    if (service != null) {
      draft.setService(service);
    } else {
      final services = context.read<ServicesProvider>().activeServices;
      if (services.isNotEmpty) draft.setService(services.first);
    }
    Navigator.of(context).pushNamed(Routes.selectService);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthProvider, AppUser?>((a) => a.currentUser);
    final servicesProv = context.watch<ServicesProvider>();
    final ordersProv = context.read<OrdersProvider>();

    final userName = user?.firstName ?? 'Customer';

    return Scaffold(
      appBar: WashNowAppBar(
        title: 'WashNow',
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Notifications',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('No new notifications')),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<LaundryOrder>>(
        stream: user != null
            ? ordersProv.watchCustomerOrders(user.id)
            : const Stream.empty(),
        builder: (context, orderSnapshot) {
          if (orderSnapshot.hasError) {
            return const EmptyState(
              isError: true,
              icon: Icons.error_outline,
              title: 'Unable to load orders',
              message: 'Please try again in a moment.',
            );
          }

          final orders = orderSnapshot.data ?? [];
          final activeOrder = orders.where((o) => o.isActive).firstOrNull;

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base,
              AppSpacing.base,
              AppSpacing.base,
              AppSpacing.base,
            ),
            children: [
              // Branded Header
              Row(
                children: [
                  const WashNowLogo(
                    size: 48,
                    padding: 4,
                    borderRadius: AppRadius.control,
                    heroTag: 'washnow-logo',
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DC Laundry • Tulunan',
                          style: AppTextStyles.titleLarge,
                        ),
                        Text(
                          '$userName • Pickup & Delivery',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Active Order Section
              if (orderSnapshot.connectionState == ConnectionState.waiting &&
                  user != null) ...[
                const SectionHeader(title: 'Active Order'),
                const SizedBox(height: AppSpacing.sm),
                const SkeletonCardList(itemCount: 1, padding: EdgeInsets.zero),
                const SizedBox(height: AppSpacing.lg),
              ] else if (activeOrder != null) ...[
                SectionHeader(
                  title: 'Active Order',
                  actionLabel: 'View all',
                  onAction: () =>
                      Navigator.of(context).pushNamed(Routes.orderHistory),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            activeOrder.orderNo,
                            style: AppTextStyles.figure.copyWith(
                              color: AppColors.cobalt,
                            ),
                          ),
                          StatusChip(status: activeOrder.status),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          const Icon(
                            Icons.dry_cleaning_outlined,
                            size: 18,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              '${activeOrder.serviceName} (${activeOrder.effectiveQuantity.toStringAsFixed(1)} ${activeOrder.serviceUnit})',
                              style: AppTextStyles.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 18,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Scheduled: ${Formatters.dateTime(activeOrder.scheduledAt)}',
                              style: AppTextStyles.caption,
                            ),
                          ),
                        ],
                      ),
                      const LaundryTicketDivider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activeOrder.isEstimated
                                    ? 'Estimated'
                                    : 'Final total',
                                style: AppTextStyles.label,
                              ),
                              Text(
                                Formatters.peso(activeOrder.total),
                                style: AppTextStyles.figure,
                              ),
                            ],
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(
                                left: AppSpacing.md,
                              ),
                              child: PrimaryButton(
                                label: 'Track Order',
                                icon: Icons.track_changes,
                                onPressed: () {
                                  Navigator.of(context).pushNamed(
                                    Routes.orderTracking,
                                    arguments: activeOrder.id,
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],

              // Our Services Section
              SectionHeader(
                title: 'Our Services',
                trailing: Text(
                  '${servicesProv.activeServices.length} available',
                  style: AppTextStyles.label,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              if (servicesProv.isLoading)
                const SkeletonCardList(itemCount: 3, padding: EdgeInsets.zero)
              else if (servicesProv.errorMessage != null)
                EmptyState(
                  isError: true,
                  icon: Icons.error_outline,
                  title: 'Unable to load services',
                  message: servicesProv.errorMessage!,
                )
              else if (servicesProv.activeServices.isEmpty)
                const EmptyState(
                  icon: Icons.local_laundry_service_outlined,
                  svgIcon: 'empty_orders',
                  title: 'No services available yet',
                  message: 'DC Laundry is setting up its service catalog.',
                )
              else
                ...servicesProv.activeServices.asMap().entries.map((entry) {
                  final service = entry.value;
                  return StaggeredEntrance(
                    index: entry.key,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: AppCard(
                        onTap: () => _startBooking(service),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.cobaltTint,
                                borderRadius: AppRadius.controlAll,
                              ),
                              child: Center(
                                child: AppSvgIcon(
                                  AppSvgIcon.forService(service.iconKey),
                                  color: AppColors.cobalt,
                                  size: 22,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.base),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    service.name,
                                    style: AppTextStyles.titleMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    service.description,
                                    style: AppTextStyles.caption,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    '${Formatters.peso(service.rate)} / ${service.unitLabel}',
                                    style: AppTextStyles.figure.copyWith(
                                      fontSize: 14,
                                      color: AppColors.cobalt,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              size: 20,
                              color: AppColors.textMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

              const SizedBox(height: AppSpacing.sm),
              // Pickup & Delivery Info Card
              AppCard(
                backgroundColor: AppColors.aquaTint,
                borderColor: AppColors.aqua.withAlpha(90),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.controlAll,
                      ),
                      child: const Icon(
                        Icons.delivery_dining_rounded,
                        size: 24,
                        color: AppColors.cobalt,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Free Home Pickup in Tulunan',
                            style: AppTextStyles.bodyMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Pickup is free. Standard return delivery fee is ${Formatters.peso(servicesProv.deliveryFee)}.',
                            style: AppTextStyles.label,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ColoredBox(
            color: AppColors.surface,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.base,
                vertical: AppSpacing.sm,
              ),
              child: PrimaryButton(
                label: 'Book a Pickup',
                icon: Icons.local_shipping_outlined,
                onPressed: () => _startBooking(),
              ),
            ),
          ),
          NavigationBar(
            selectedIndex: _navIndex,
            onDestinationSelected: _onNavigationItemTapped,
            destinations: const [
              NavigationDestination(
                icon: AppSvgIcon(
                  'nav_home',
                  size: 22,
                  color: AppColors.textMuted,
                ),
                selectedIcon: AppSvgIcon(
                  'nav_home',
                  size: 22,
                  color: AppColors.cobalt,
                ),
                label: 'Home',
              ),
              NavigationDestination(
                icon: AppSvgIcon(
                  'nav_orders',
                  size: 22,
                  color: AppColors.textMuted,
                ),
                selectedIcon: AppSvgIcon(
                  'nav_orders',
                  size: 22,
                  color: AppColors.cobalt,
                ),
                label: 'Orders',
              ),
              NavigationDestination(
                icon: AppSvgIcon(
                  'nav_profile',
                  size: 22,
                  color: AppColors.textMuted,
                ),
                selectedIcon: AppSvgIcon(
                  'nav_profile',
                  size: 22,
                  color: AppColors.cobalt,
                ),
                label: 'Profile',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
