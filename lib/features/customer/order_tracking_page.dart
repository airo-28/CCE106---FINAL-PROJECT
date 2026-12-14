import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../providers/orders_provider.dart';
import '../shared/shared.dart';

class OrderTrackingPage extends StatelessWidget {
  final String orderId;

  const OrderTrackingPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final ordersProv = context.watch<OrdersProvider>();

    return Scaffold(
      appBar: const WashNowAppBar(title: 'Order Tracking'),
      body: StreamBuilder<LaundryOrder?>(
        stream: ordersProv.watchOrder(orderId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SkeletonCardList(itemCount: 3);
          }

          if (snapshot.hasError) {
            return const EmptyState(
              isError: true,
              icon: Icons.error_outline,
              title: 'Unable to load tracking',
              message: 'Please try again in a moment.',
            );
          }

          final order = snapshot.data;
          if (order == null) {
            return const EmptyState(
              icon: Icons.track_changes_outlined,
              title: 'Order not found',
              message: 'No tracking data is available for this order.',
            );
          }

          final currentStepIndex = order.status.stepIndex;
          final lastUpdatedAt = _lastUpdatedAt(order);

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.base,
                AppSpacing.base,
                AppSpacing.base,
                AppSpacing.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Current status leads the tracking view.
                  _CurrentStatusCard(
                    order: order,
                    lastUpdatedAt: lastUpdatedAt,
                  ),
                  const SizedBox(height: AppSpacing.base),

                  // Tracking Timeline
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.base,
                      horizontal: AppSpacing.sm,
                    ),
                    child: Column(
                      children: List.generate(OrderStatus.values.length, (
                        index,
                      ) {
                        final status = OrderStatus.values[index];
                        final statusColor = StatusChip.getStatusColor(status);
                        final stageIcon = _iconForStage(status);
                        final stepIdx = status.stepIndex;
                        final isDone = stepIdx < currentStepIndex;
                        final isCurrent = stepIdx == currentStepIndex;
                        final timestamp = order.statusHistory[status];
                        final isLast = index == OrderStatus.values.length - 1;

                        return SizedBox(
                          height: isLast ? 52 : 68,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 36,
                                height: isLast ? 52 : 68,
                                child: Stack(
                                  alignment: Alignment.topCenter,
                                  clipBehavior: Clip.none,
                                  children: [
                                    if (!isLast)
                                      Positioned(
                                        top: 28,
                                        bottom: 0,
                                        child: Container(
                                          key: ValueKey(
                                            'tracking-status-connector-${status.name}',
                                          ),
                                          width: 2,
                                          decoration: BoxDecoration(
                                            color: isDone
                                                ? AppColors.cobalt
                                                : AppColors.border,
                                            borderRadius: BorderRadius.circular(
                                              1,
                                            ),
                                          ),
                                        ),
                                      ),
                                    LiveStepPulse(
                                      active: isCurrent,
                                      child: Container(
                                        key: ValueKey(
                                          'tracking-status-marker-${status.name}',
                                        ),
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: isDone
                                              ? AppColors.cobalt
                                              : (isCurrent
                                                    ? AppColors.aquaTint
                                                    : AppColors.surface),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isDone
                                                ? AppColors.cobalt
                                                : (isCurrent
                                                      ? AppColors.aqua
                                                      : AppColors.border),
                                            width: isCurrent ? 2 : 1,
                                          ),
                                        ),
                                        child: isDone
                                            ? const Icon(
                                                Icons.check,
                                                size: 16,
                                                color: Colors.white,
                                              )
                                            : Icon(
                                                stageIcon,
                                                size: 15,
                                                color: isCurrent
                                                    ? statusColor
                                                    : AppColors.textMuted,
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        status.label,
                                        style: AppTextStyles.bodyMedium
                                            .copyWith(
                                              fontWeight: isCurrent
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                              color: isCurrent || isDone
                                                  ? AppColors.textPrimary
                                                  : AppColors.textMuted,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        isDone
                                            ? timestamp != null
                                                  ? Formatters.dateTime(
                                                      timestamp,
                                                    )
                                                  : 'Completed'
                                            : isCurrent
                                            ? 'In progress'
                                            : 'Pending',
                                        style: AppTextStyles.label.copyWith(
                                          color: isCurrent
                                              ? AppColors.textSecondary
                                              : AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),

                  // Order Information Recap Card
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Order Information',
                          style: AppTextStyles.titleMedium,
                        ),
                        const LaundryTicketDivider(),
                        _InfoRow(
                          icon: Icons.receipt_long_outlined,
                          label: 'Order number',
                          value: order.orderNo,
                        ),
                        _InfoRow(
                          icon: Icons.local_laundry_service_outlined,
                          label: 'Service',
                          value: order.serviceName,
                        ),
                        _InfoRow(
                          icon: Icons.calendar_today_outlined,
                          label: 'Scheduled Date',
                          value: Formatters.dateTime(order.scheduledAt),
                        ),
                        _InfoRow(
                          icon: Icons.swap_horiz,
                          label: 'Fulfillment',
                          value:
                              'Pickup: ${order.pickupMethod == PickupMethod.homePickup ? "Home Pickup" : "Shop Drop-off"}\nReturn: ${order.returnMethod == ReturnMethod.delivery ? "Delivery" : "Shop Pickup"}',
                        ),
                        if (order.address != null)
                          _InfoRow(
                            icon: Icons.location_on_outlined,
                            label: 'Address',
                            value: order.address!.displayFull,
                          ),
                        _InfoRow(
                          icon: Icons.payment_outlined,
                          label: 'Payment Method',
                          value:
                              '${order.paymentMethod == PaymentMethod.gcash ? "GCash" : "Cash"} (${order.isPaid ? "Paid" : "Unpaid"})',
                        ),
                        _InfoRow(
                          icon: Icons.scale_outlined,
                          label: 'Quantity',
                          value:
                              '${order.effectiveQuantity.toStringAsFixed(1)} ${order.serviceUnit} (${order.isEstimated ? "Estimated" : "Final Weighed"})',
                        ),
                        const LaundryTicketDivider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                order.isEstimated
                                    ? 'Estimated Total'
                                    : 'Final Total',
                                style: AppTextStyles.titleMedium,
                              ),
                            ),
                            Text(
                              Formatters.peso(order.total),
                              style: AppTextStyles.figureLarge.copyWith(
                                color: AppColors.cobalt,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CurrentStatusCard extends StatelessWidget {
  final LaundryOrder order;
  final DateTime lastUpdatedAt;

  const _CurrentStatusCard({required this.order, required this.lastUpdatedAt});

  @override
  Widget build(BuildContext context) {
    final statusColor = StatusChip.getStatusColor(order.status);

    return AppCard(
      key: const ValueKey('tracking-current-status-card'),
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base + AppSpacing.xs,
              AppSpacing.base,
              AppSpacing.base,
              AppSpacing.base,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(22),
                    borderRadius: AppRadius.controlAll,
                  ),
                  child: Center(
                    child: AppSvgIcon(
                      AppSvgIcon.forStatus(order.status),
                      size: 24,
                      color: statusColor,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Current status', style: AppTextStyles.label),
                      const SizedBox(height: AppSpacing.xs),
                      Text(order.status.label, style: AppTextStyles.titleLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        _statusDescription(order),
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 14,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              'Last updated: ${Formatters.dateTime(lastUpdatedAt)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.label,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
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

DateTime _lastUpdatedAt(LaundryOrder order) {
  final currentStatusTime = order.statusHistory[order.status];
  if (currentStatusTime != null) return currentStatusTime;

  return order.statusHistory.values.fold<DateTime?>(
        null,
        (latest, timestamp) =>
            latest == null || timestamp.isAfter(latest) ? timestamp : latest,
      ) ??
      order.createdAt;
}

String _statusDescription(LaundryOrder order) {
  switch (order.status) {
    case OrderStatus.orderPlaced:
      return 'We have received your order and are preparing it for pickup';
    case OrderStatus.pickedUp:
      return 'Your laundry has been picked up and is on its way to the shop';
    case OrderStatus.washing:
      return 'Your laundry is being washed at DC Laundry';
    case OrderStatus.readyForDelivery:
      return order.returnMethod == ReturnMethod.delivery
          ? 'Your laundry is clean and ready for delivery'
          : 'Your laundry is clean and ready for shop pickup';
    case OrderStatus.completed:
      return 'This laundry order is complete';
  }
}

IconData _iconForStage(OrderStatus status) {
  switch (status) {
    case OrderStatus.orderPlaced:
      return Icons.receipt_long_outlined;
    case OrderStatus.pickedUp:
      return Icons.shopping_bag_outlined;
    case OrderStatus.washing:
      return Icons.local_laundry_service_outlined;
    case OrderStatus.readyForDelivery:
      return Icons.inventory_2_outlined;
    case OrderStatus.completed:
      return Icons.check;
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textMuted),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.label),
                const SizedBox(height: 2),
                Text(value, style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
