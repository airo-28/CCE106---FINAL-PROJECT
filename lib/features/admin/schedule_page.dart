import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../providers/admin_provider.dart';
import '../shared/shared.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  late DateTime _selectedDay;
  final List<DateTime> _days = [];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDay = DateTime(now.year, now.month, now.day);
    for (int i = -3; i <= 10; i++) {
      _days.add(DateTime(now.year, now.month, now.day + i));
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();

    final dayOrders =
        admin.allOrders
            .where((o) => _isSameDay(o.scheduledAt, _selectedDay))
            .toList()
          ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    final Map<String, List<LaundryOrder>> grouped = {};
    for (final order in dayOrders) {
      final timeStr = DateFormat('h:00 a').format(order.scheduledAt);
      final brgyStr = order.address?.barangay.isNotEmpty == true
          ? 'Brgy. ${order.address!.barangay}'
          : (order.pickupMethod == PickupMethod.dropOffAtShop
                ? 'At DC Laundry Shop'
                : 'Tulunan Area');
      final groupKey = '$timeStr • $brgyStr';
      grouped.putIfAbsent(groupKey, () => []).add(order);
    }

    return Scaffold(
      body: Column(
        children: [
          _ScheduleHero(selectedDay: _selectedDay, taskCount: dayOrders.length),
          Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
            child: SizedBox(
              height: 66,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.base,
                ),
                itemCount: _days.length,
                itemBuilder: (context, index) {
                  final day = _days[index];
                  final isSelected = _isSameDay(day, _selectedDay);
                  final isToday = _isSameDay(day, DateTime.now());

                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: InkWell(
                      borderRadius: AppRadius.controlAll,
                      onTap: () => setState(() => _selectedDay = day),
                      child: Container(
                        width: 56,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.cobalt
                              : (isToday
                                    ? AppColors.cobaltTint
                                    : AppColors.surface),
                          borderRadius: AppRadius.controlAll,
                          border: Border.all(
                            color: isSelected || isToday
                                ? AppColors.cobalt
                                : AppColors.border,
                            width: isSelected || isToday ? 1.5 : 1.0,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              DateFormat('EEE').format(day),
                              style: AppTextStyles.label.copyWith(
                                fontSize: 11,
                                color: isSelected
                                    ? Colors.white70
                                    : AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${day.day}',
                              style: AppTextStyles.figure.copyWith(
                                fontSize: 18,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                            if (isToday)
                              Container(
                                margin: const EdgeInsets.only(top: 2),
                                width: 4,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.cobalt,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: admin.isLoading
                ? const SkeletonCardList(itemCount: 3)
                : admin.errorMessage != null
                ? EmptyState(
                    isError: true,
                    icon: Icons.error_outline,
                    title: 'Unable to load schedule',
                    message: admin.errorMessage!,
                  )
                : grouped.isEmpty
                ? EmptyState(
                    icon: Icons.event_available_outlined,
                    svgIcon: 'empty_orders',
                    title: 'No tasks scheduled',
                    message:
                        'No pickups or deliveries for ${DateFormat('MMM d').format(_selectedDay)}.',
                  )
                : ListView.separated(
                    padding: AppSpacing.page,
                    itemCount: grouped.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.base),
                    itemBuilder: (context, index) {
                      final groupKey = grouped.keys.elementAt(index);
                      final ordersInGroup = grouped[groupKey]!;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: AppColors.cobaltTint,
                                  borderRadius: AppRadius.tagAll,
                                ),
                                child: const Icon(
                                  Icons.access_time_filled,
                                  size: 15,
                                  color: AppColors.cobalt,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  groupKey,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.cobalt,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ...ordersInGroup.map((order) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: _ScheduleTaskCard(
                                order: order,
                                onTap: () {
                                  Navigator.of(context).pushNamed(
                                    Routes.adminOrderDetails,
                                    arguments: order.id,
                                  );
                                },
                              ),
                            );
                          }),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleHero extends StatelessWidget {
  final DateTime selectedDay;
  final int taskCount;

  const _ScheduleHero({required this.selectedDay, required this.taskCount});

  @override
  Widget build(BuildContext context) {
    final taskLabel = '$taskCount scheduled task${taskCount == 1 ? "" : "s"}';
    return BrandHero(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(30),
              borderRadius: AppRadius.controlAll,
              border: Border.all(color: Colors.white.withAlpha(64)),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.event_note_outlined,
              color: Colors.white,
              size: 21,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tulunan operations',
                  style: AppTextStyles.label.copyWith(
                    color: Colors.white.withAlpha(210),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('EEEE, MMMM d, y').format(selectedDay),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  taskLabel,
                  style: AppTextStyles.label.copyWith(
                    color: Colors.white.withAlpha(225),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleTaskCard extends StatelessWidget {
  final LaundryOrder order;
  final VoidCallback onTap;

  const _ScheduleTaskCard({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDelivery = order.returnMethod == ReturnMethod.delivery;
    final typeColor = isDelivery ? AppColors.warning : AppColors.cobalt;
    final typeSurface = isDelivery
        ? AppColors.warningSurface
        : AppColors.cobaltTint;
    final statusColor = StatusChip.getStatusColor(order.status);
    final address = order.address;
    final addressText =
        '${isDelivery ? "Deliver to: " : "Pickup at: "}${address?.street ?? "Shop"}'
        '${address?.landmark.isNotEmpty == true ? " (${address!.landmark})" : ""}';

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base + AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: typeSurface,
                    borderRadius: AppRadius.controlAll,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    isDelivery
                        ? Icons.delivery_dining_rounded
                        : Icons.home_work_outlined,
                    color: typeColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            order.orderNo,
                            style: AppTextStyles.figure.copyWith(fontSize: 14),
                          ),
                          StatusChip(status: order.status),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${order.customerName} (${order.customerMobile})',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        addressText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${order.serviceName} • ${Formatters.time(order.scheduledAt)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.label,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          const Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: AppColors.textMuted,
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
