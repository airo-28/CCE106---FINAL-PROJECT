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

    final dayOrders = admin.allOrders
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
          // Horizontal Date Selector
          Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: SizedBox(
              height: 72,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.base),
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
                        width: 58,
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
                            width: isToday || isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              DateFormat('EEE').format(day),
                              style: AppTextStyles.label.copyWith(
                                color: isSelected
                                    ? Colors.white70
                                    : AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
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

          // Day Summary Bar
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.base,
              vertical: AppSpacing.sm,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surfaceRaised,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('EEEE, MMMM d, y').format(_selectedDay),
                  style: AppTextStyles.bodyMedium,
                ),
                Text(
                  '${dayOrders.length} scheduled task${dayOrders.length == 1 ? "" : "s"}',
                  style: AppTextStyles.label,
                ),
              ],
            ),
          ),

          // Grouped Tasks List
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
                                  const Icon(
                                    Icons.access_time_filled,
                                    size: 16,
                                    color: AppColors.cobalt,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Text(
                                    groupKey,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: AppColors.cobalt,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              ...ordersInGroup.map((order) {
                                final isDelivery =
                                    order.returnMethod == ReturnMethod.delivery;
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  child: AppCard(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: AppSpacing.xs,
                                    ),
                                    onTap: () {
                                      Navigator.of(context).pushNamed(
                                        Routes.adminOrderDetails,
                                        arguments: order.id,
                                      );
                                    },
                                    child: ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.sm,
                                      ),
                                      leading: CircleAvatar(
                                        backgroundColor: isDelivery
                                            ? AppColors.warningSurface
                                            : AppColors.cobaltTint,
                                        child: Icon(
                                          isDelivery
                                              ? Icons.delivery_dining_rounded
                                              : Icons.home_work_outlined,
                                          color: isDelivery
                                              ? AppColors.warning
                                              : AppColors.cobalt,
                                        ),
                                      ),
                                      title: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            order.orderNo,
                                            style: AppTextStyles.figure
                                                .copyWith(fontSize: 14),
                                          ),
                                          StatusChip(status: order.status),
                                        ],
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const SizedBox(height: AppSpacing.xs),
                                          Text(
                                            '${order.customerName} (${order.customerMobile})',
                                            style: AppTextStyles.bodyMedium,
                                          ),
                                          Text(
                                            '${isDelivery ? "Deliver to: " : "Pickup at: "}${order.address?.street ?? "Shop"}${order.address?.landmark.isNotEmpty == true ? " (${order.address!.landmark})" : ""}',
                                            style: AppTextStyles.caption,
                                          ),
                                          Text(
                                            '${order.serviceName} • ${Formatters.time(order.scheduledAt)}',
                                            style: AppTextStyles.label,
                                          ),
                                        ],
                                      ),
                                      trailing: const Icon(
                                        Icons.chevron_right,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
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
