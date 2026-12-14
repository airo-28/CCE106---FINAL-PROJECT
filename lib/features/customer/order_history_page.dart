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
  late final TabController _tabController;
  int _selectedTab = 0;
  final int _navIndex = 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(_handleTabChange);
  }

  void _handleTabChange() {
    if (_selectedTab == _tabController.index) return;
    setState(() => _selectedTab = _tabController.index);
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_handleTabChange)
      ..dispose();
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
      appBar: const WashNowAppBar(title: 'My Orders'),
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

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.base,
                  AppSpacing.md,
                  AppSpacing.base,
                  AppSpacing.sm,
                ),
                child: _OrdersSegmentedControl(
                  selectedIndex: _selectedTab,
                  activeCount: activeOrders.length,
                  pastCount: pastOrders.length,
                  onSelected: (index) {
                    _tabController.animateTo(
                      index,
                      duration: AppMotion.reduceMotion(context)
                          ? Duration.zero
                          : AppMotion.normal,
                      curve: AppMotion.curve,
                    );
                  },
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOrdersList(activeOrders, isActiveTab: true),
                    _buildOrdersList(pastOrders, isActiveTab: false),
                  ],
                ),
              ),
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
    );
  }

  Widget _buildOrdersList(
    List<LaundryOrder> orders, {
    required bool isActiveTab,
  }) {
    if (orders.isEmpty) {
      return _OrdersEmptyState(
        isActiveTab: isActiveTab,
        onBook: _startNewBooking,
      );
    }

    return ListView.separated(
      padding: AppSpacing.page,
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final order = orders[index];
        return StaggeredEntrance(
          index: index,
          child: _OrderHistoryCard(
            order: order,
            onTap: () {
              Navigator.of(context)
                  .pushNamed(Routes.orderTracking, arguments: order.id);
            },
            onTrack: () {
              Navigator.of(context)
                  .pushNamed(Routes.orderTracking, arguments: order.id);
            },
            onReorder: () => _handleReorder(order),
          ),
        );
      },
    );
  }
}

class _OrdersSegmentedControl extends StatelessWidget {
  final int selectedIndex;
  final int activeCount;
  final int pastCount;
  final ValueChanged<int> onSelected;

  const _OrdersSegmentedControl({
    required this.selectedIndex,
    required this.activeCount,
    required this.pastCount,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.reduceMotion(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);

    return Container(
      height: 48,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedAlign(
            key: const ValueKey('orders-selected-pill'),
            alignment: selectedIndex == 0
                ? Alignment.centerLeft
                : Alignment.centerRight,
            duration: duration,
            curve: AppMotion.curve,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.cobalt,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
          Row(
            children: [
              _OrdersSegment(
                label: 'Active',
                count: activeCount,
                isSelected: selectedIndex == 0,
                onTap: () => onSelected(0),
              ),
              _OrdersSegment(
                label: 'Past',
                count: pastCount,
                isSelected: selectedIndex == 1,
                onTap: () => onSelected(1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrdersSegment extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _OrdersSegment({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.reduceMotion(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);
    final textColor = isSelected ? Colors.white : AppColors.textSecondary;

    return Expanded(
      child: Semantics(
        key: ValueKey('orders-${label.toLowerCase()}-segment'),
        button: true,
        selected: isSelected,
        label: '$label orders, $count',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedDefaultTextStyle(
                  duration: duration,
                  curve: AppMotion.curve,
                  style: AppTextStyles.bodyMedium.copyWith(color: textColor),
                  child: Text(label),
                ),
                const SizedBox(width: AppSpacing.sm),
                AnimatedContainer(
                  key: ValueKey(
                    label == 'Active'
                        ? 'orders-active-count'
                        : 'orders-past-count',
                  ),
                  duration: duration,
                  curve: AppMotion.curve,
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white.withAlpha(64)
                        : AppColors.border,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$count',
                      style: AppTextStyles.label.copyWith(
                        color: isSelected ? Colors.white : AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderHistoryCard extends StatelessWidget {
  final LaundryOrder order;
  final VoidCallback onTap;
  final VoidCallback onTrack;
  final VoidCallback onReorder;

  const _OrderHistoryCard({
    required this.order,
    required this.onTap,
    required this.onTrack,
    required this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    final timeLabel = order.isActive ? 'Pickup' : 'Placed';
    final orderTime = order.isActive ? order.scheduledAt : order.createdAt;
    final statusColor = StatusChip.getStatusColor(order.status);

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base + AppSpacing.xs,
              AppSpacing.base,
              AppSpacing.base,
              AppSpacing.base,
            ),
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
                if (order.isActive) ...[
                  const SizedBox(height: AppSpacing.md),
                  _OrderHistoryProgress(status: order.status),
                ],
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
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.md),
                        child: order.status == OrderStatus.completed
                            ? PrimaryButton(
                                label: 'Reorder',
                                icon: Icons.replay_rounded,
                                onPressed: onReorder,
                              )
                            : SecondaryButton(
                                label: 'Track',
                                icon: Icons.track_changes,
                                onPressed: onTrack,
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            key: ValueKey('order-status-rail-${order.id}'),
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: AppSpacing.xs,
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(AppRadius.card),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderHistoryProgress extends StatelessWidget {
  final OrderStatus status;

  const _OrderHistoryProgress({required this.status});

  @override
  Widget build(BuildContext context) {
    final step = status.stepIndex;
    return Semantics(
      label: 'Order progress: ${step + 1} of 5 stages, ${status.label}',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: List.generate(OrderStatus.values.length, (index) {
                final color = index < step
                    ? AppColors.cobalt
                    : index == step
                    ? StatusChip.getStatusColor(status)
                    : AppColors.border;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index == OrderStatus.values.length - 1
                          ? 0
                          : AppSpacing.xs,
                    ),
                    child: Container(
                      key: ValueKey(
                        'history-status-progress-${OrderStatus.values[index].name}',
                      ),
                      height: AppSpacing.xs,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: AppRadius.tagAll,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${status.label} · Step ${step + 1} of 5',
              style: AppTextStyles.label,
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersEmptyState extends StatelessWidget {
  final bool isActiveTab;
  final VoidCallback onBook;

  const _OrdersEmptyState({required this.isActiveTab, required this.onBook});

  @override
  Widget build(BuildContext context) {
    final title = isActiveTab ? 'No active orders' : 'No orders yet';
    final message = isActiveTab
        ? 'You do not have any orders in progress right now.'
        : 'Start by booking a pickup or drop-off for DC Laundry.';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              image: true,
              label: isActiveTab
                  ? 'Illustration of a laundry basket with bubbles'
                  : 'Illustration of a completed laundry ticket',
              child: Container(
                key: ValueKey(
                  isActiveTab
                      ? 'empty-active-illustration'
                      : 'empty-past-illustration',
                ),
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  color: AppColors.aquaTint,
                  borderRadius: AppRadius.cardAll,
                ),
                child: CustomPaint(
                  painter: _EmptyOrdersPainter(isActiveTab: isActiveTab),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: AppTextStyles.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Book a Pickup',
              icon: Icons.local_shipping_outlined,
              isFullWidth: false,
              onPressed: onBook,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyOrdersPainter extends CustomPainter {
  final bool isActiveTab;

  const _EmptyOrdersPainter({required this.isActiveTab});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate((size.width - 64) / 2, (size.height - 64) / 2);
    final outline = Paint()
      ..color = AppColors.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final aquaFill = Paint()
      ..color = AppColors.aqua.withAlpha(75)
      ..style = PaintingStyle.fill;
    final whiteFill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    if (isActiveTab) {
      final basket = Path()
        ..moveTo(11, 30)
        ..lineTo(53, 30)
        ..lineTo(47, 53)
        ..quadraticBezierTo(32, 59, 17, 53)
        ..close();
      canvas.drawArc(
        const Rect.fromLTWH(17, 9, 30, 34),
        3.2,
        3.0,
        false,
        outline,
      );
      canvas.drawPath(basket, aquaFill);
      canvas.drawPath(basket, outline);
      canvas.drawLine(const Offset(18, 38), const Offset(46, 38), outline);
      canvas.drawLine(const Offset(20, 46), const Offset(44, 46), outline);
      canvas.drawCircle(
        const Offset(10, 15),
        3,
        Paint()..color = AppColors.aqua,
      );
      canvas.drawCircle(
        const Offset(55, 17),
        2.5,
        Paint()..color = AppColors.cobalt,
      );
    } else {
      final ticket = Path()
        ..moveTo(15, 11)
        ..lineTo(49, 11)
        ..lineTo(49, 20)
        ..quadraticBezierTo(43, 24, 49, 29)
        ..lineTo(49, 53)
        ..lineTo(15, 53)
        ..lineTo(15, 29)
        ..quadraticBezierTo(21, 24, 15, 20)
        ..close();
      canvas.drawPath(ticket, whiteFill);
      canvas.drawPath(ticket, outline);
      canvas.drawLine(const Offset(22, 21), const Offset(39, 21), outline);
      canvas.drawLine(const Offset(22, 29), const Offset(35, 29), outline);
      canvas.drawLine(const Offset(22, 37), const Offset(30, 37), outline);
      final check = Paint()
        ..color = AppColors.success
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(
        Path()
          ..moveTo(34, 43)
          ..lineTo(39, 48)
          ..lineTo(48, 37),
        check,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EmptyOrdersPainter oldDelegate) =>
      oldDelegate.isActiveTab != isActiveTab;
}
