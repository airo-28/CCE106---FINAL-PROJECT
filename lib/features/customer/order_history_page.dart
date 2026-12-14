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

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final int _navIndex = 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onNavigationItemTapped(int index) {
    if (index == _navIndex) return;
    if (index == 0) {
      Navigator.of(context).pushReplacementNamed(Routes.home);
    } else if (index == 2) {
      Navigator.of(context).pushReplacementNamed(Routes.profile);
    }
  }

  void _handleReorder(LaundryOrder order) {
    final draft = context.read<OrderDraftProvider>();
    final services = context.read<ServicesProvider>().services;
    draft.reset();
    draft.prefillFromOrder(order, services);
    Navigator.of(context).pushNamed(Routes.selectService);
  }

  void _startNewBooking() {
    final draft = context.read<OrderDraftProvider>();
    draft.reset();
    final services = context.read<ServicesProvider>().activeServices;
    if (services.isNotEmpty) draft.setService(services.first);
    Navigator.of(context).pushNamed(Routes.selectService);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthProvider, AppUser?>((a) => a.currentUser);
    final ordersProv = context.read<OrdersProvider>();

    return Scaffold(
      appBar: WashNowAppBar(
        title: 'My Orders',
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.cobalt,
          unselectedLabelColor: AppColors.textMuted,
          indicatorColor: AppColors.cobalt,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'Active Orders'),
            Tab(text: 'Past Orders'),
          ],
        ),
      ),
      body: StreamBuilder<List<LaundryOrder>>(
        stream: user != null
            ? ordersProv.watchCustomerOrders(user.id)
            : const Stream.empty(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              user != null) {
            return const SkeletonCardList(itemCount: 3);
          }

          if (snapshot.hasError) {
            return const EmptyState(
              isError: true,
              icon: Icons.error_outline,
              title: 'Unable to load orders',
              message: 'Please try again in a moment.',
            );
          }

          final allOrders = snapshot.data ?? [];
          final activeOrders = allOrders.where((o) => o.isActive).toList();
          final pastOrders = allOrders.where((o) => !o.isActive).toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildOrdersList(activeOrders, isActiveTab: true),
              _buildOrdersList(pastOrders, isActiveTab: false),
            ],
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: _onNavigationItemTapped,
        destinations: const [
          NavigationDestination(
            icon: AppSvgIcon('nav_home', size: 22, color: AppColors.textMuted),
            selectedIcon:
                AppSvgIcon('nav_home', size: 22, color: AppColors.cobalt),
            label: 'Home',
          ),
          NavigationDestination(
            icon: AppSvgIcon('nav_orders', size: 22, color: AppColors.textMuted),
            selectedIcon:
                AppSvgIcon('nav_orders', size: 22, color: AppColors.cobalt),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: AppSvgIcon('nav_profile', size: 22, color: AppColors.textMuted),
            selectedIcon:
                AppSvgIcon('nav_profile', size: 22, color: AppColors.cobalt),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersList(List<LaundryOrder> orders, {required bool isActiveTab}) {
    if (orders.isEmpty) {
      return EmptyState(
        icon: Icons.local_laundry_service_outlined,
        svgIcon: 'empty_orders',
        title: isActiveTab ? 'No active orders' : 'No orders yet',
        message: isActiveTab
            ? 'You do not have any orders in progress right now.'
            : 'Start by booking a pickup or drop-off for DC Laundry.',
        actionLabel: 'Book a Pickup',
        onAction: _startNewBooking,
      );
    }

    return ListView.separated(
      padding: AppSpacing.page,
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final order = orders[index];
        final timeLabel = order.isActive ? 'Pickup' : 'Placed';
        final orderTime = order.isActive ? order.scheduledAt : order.createdAt;
        return StaggeredEntrance(
          index: index,
          child: AppCard(
          onTap: () {
            Navigator.of(context).pushNamed(
              Routes.orderTracking,
              arguments: order.id,
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order.orderNo,
                    style: AppTextStyles.figure.copyWith(
                      color: AppColors.cobalt,
                    ),
                  ),
                  StatusChip(status: order.status),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${order.serviceName} • ${order.effectiveQuantity.toStringAsFixed(1)} ${order.serviceUnit}',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      '$timeLabel: ${Formatters.dateTime(orderTime)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label,
                    ),
                  ),
                ],
              ),
              const LaundryTicketDivider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.isEstimated ? 'Estimated' : 'Final total',
                        style: AppTextStyles.label,
                      ),
                      Text(
                        Formatters.peso(order.total),
                        style: AppTextStyles.figure.copyWith(
                          color: order.status == OrderStatus.completed
                              ? AppColors.success
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  if (order.status == OrderStatus.completed)
                    PrimaryButton(
                      label: 'Reorder',
                      icon: Icons.replay_rounded,
                      isFullWidth: false,
                      onPressed: () => _handleReorder(order),
                    )
                  else
                    SecondaryButton(
                      label: 'Track',
                      icon: Icons.track_changes,
                      isFullWidth: false,
                      onPressed: () {
                        Navigator.of(context).pushNamed(
                          Routes.orderTracking,
                          arguments: order.id,
                        );
                      },
                    ),
                ],
              ),
            ],
          ),
          ),
        );
      },
    );
  }
}
