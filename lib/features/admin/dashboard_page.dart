import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/motion.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/services/inventory_rules.dart';
import '../../providers/admin_provider.dart';
import '../../providers/inventory_provider.dart';
import '../shared/shared.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final inv = context.watch<InventoryProvider>();
    final lowStockItems = inv.lowOrOutItems;

    if (admin.isLoading) {
      return const SkeletonCardList(itemCount: 4);
    }
    if (admin.errorMessage != null) {
      return EmptyState(
        isError: true,
        icon: Icons.error_outline,
        title: 'Unable to load dashboard',
        message: admin.errorMessage!,
      );
    }

    final recentOrders = admin.allOrders.take(5).toList();
    final dailySales = admin.last7DaysSales;
    final peakSales = dailySales.fold<double>(0, (m, v) => v > m ? v : m);
    final chartMaxY = (peakSales * 1.25).clamp(500.0, 100000.0);
    final today = DateTime.now();
    final rangeLabel = switch (admin.selectedRange) {
      AdminDateRange.today => 'Today',
      AdminDateRange.sevenDays => 'Last 7 Days',
      AdminDateRange.thirtyDays => 'Last 30 Days',
    };

    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(milliseconds: 250));
      },
      child: ListView(
        padding: AppSpacing.page,
        children: [
          // Overview Header & Date Range Chips
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              const Text('Overview', style: AppTextStyles.titleMedium),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  ChoiceChip(
                    label: const Text('Today'),
                    selected: admin.selectedRange == AdminDateRange.today,
                    onSelected: (val) {
                      if (val) admin.setDateRange(AdminDateRange.today);
                    },
                  ),
                  ChoiceChip(
                    label: const Text('7 Days'),
                    selected: admin.selectedRange == AdminDateRange.sevenDays,
                    onSelected: (val) {
                      if (val) admin.setDateRange(AdminDateRange.sevenDays);
                    },
                  ),
                  ChoiceChip(
                    label: const Text('30 Days'),
                    selected: admin.selectedRange == AdminDateRange.thirtyDays,
                    onSelected: (val) {
                      if (val) admin.setDateRange(AdminDateRange.thirtyDays);
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.base),

          // Stat Cards Grid
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 520;
              final crossAxisCount = isWide ? 4 : 2;

              return GridView.count(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: isWide ? 1.45 : 1.35,
                children: [
                  _StatCard(
                    title: 'New Orders',
                    count: admin.newOrdersCount,
                    icon: Icons.new_releases_outlined,
                    accent: AppColors.textSecondary,
                  ),
                  _StatCard(
                    title: 'Pickups Today',
                    count: admin.pickupsTodayCount,
                    icon: Icons.local_shipping_outlined,
                    accent: AppColors.cobalt,
                  ),
                  _StatCard(
                    title: 'In Progress',
                    count: admin.inProgressCount,
                    icon: Icons.local_laundry_service_outlined,
                    accent: AppColors.statusWashing,
                  ),
                  _StatCard(
                    title: 'Ready Delivery',
                    count: admin.readyForDeliveryCount,
                    icon: Icons.check_circle_outline,
                    accent: AppColors.warning,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),

          // Total Sales Highlight Card
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.cobaltTint,
                    borderRadius: AppRadius.controlAll,
                  ),
                  child: const Icon(
                    Icons.payments_outlined,
                    color: AppColors.cobalt,
                    size: 26,
                  ),
                ),
                const SizedBox(width: AppSpacing.base),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Sales ($rangeLabel)',
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      CountUpNumber(
                        value: admin.salesInSelectedRange,
                        builder: (val) => Formatters.peso(val),
                        style: AppTextStyles.display.copyWith(
                          color: AppColors.navy,
                          fontSize: 24,
                          fontFeatures: AppTextStyles.tabular,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.base),

          // Sales Trend Chart
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Sales Trend (₱)',
                  trailing: Text('Last 7 days', style: AppTextStyles.label),
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  height: 190,
                  child: LineChart(
                    duration: AppMotion.reduceMotion(context)
                        ? Duration.zero
                        : AppMotion.slow,
                    curve: AppMotion.curve,
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (_) => const FlLine(
                          color: AppColors.border,
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 44,
                            getTitlesWidget: (val, meta) => Text(
                              '₱${val.toInt()}',
                              style: AppTextStyles.label.copyWith(fontSize: 10),
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 1,
                            getTitlesWidget: (val, meta) {
                              final idx = val.toInt();
                              if (idx >= 0 && idx < 7) {
                                final day =
                                    today.subtract(Duration(days: 6 - idx));
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    DateFormat('E').format(day),
                                    style: AppTextStyles.label.copyWith(
                                      fontSize: 11,
                                    ),
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      minX: 0,
                      maxX: 6,
                      minY: 0,
                      maxY: chartMaxY,
                      lineBarsData: [
                        LineChartBarData(
                          spots: List.generate(
                            7,
                            (i) => FlSpot(i.toDouble(), dailySales[i]),
                          ),
                          isCurved: true,
                          color: AppColors.cobalt,
                          barWidth: 2.5,
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppColors.cobalt.withAlpha(24),
                          ),
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Low Stock Supplies Card
          SectionHeader(
            title: 'Low Stock Supplies',
            actionLabel: 'Inventory',
            onAction: () =>
                Navigator.of(context).pushReplacementNamed(Routes.adminInventory),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (lowStockItems.isEmpty)
            AppCard(
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      inv.items.isEmpty
                          ? 'No inventory items added yet.'
                          : 'All supplies are above reorder levels.',
                      style: AppTextStyles.caption,
                    ),
                  ),
                ],
              ),
            )
          else
            AppCard(
              child: Column(
                children: lowStockItems.take(4).map((item) {
                  final status = InventoryRules.stockStatus(item);
                  final isOut = status == StockStatus.out;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: AppTextStyles.bodyMedium,
                          ),
                        ),
                        Text(
                          '${item.currentStock.toStringAsFixed(1)} ${item.unit.label}',
                          style: AppTextStyles.figure.copyWith(
                            fontSize: 13,
                            color: isOut ? AppColors.error : AppColors.warning,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isOut
                                ? AppColors.errorSurface
                                : AppColors.warningSurface,
                            borderRadius: AppRadius.tagAll,
                          ),
                          child: Text(
                            status.label,
                            style: AppTextStyles.label.copyWith(
                              fontSize: 11,
                              color:
                                  isOut ? AppColors.error : AppColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: AppSpacing.xl),

          // Recent Orders
          SectionHeader(
            title: 'Recent Orders',
            actionLabel: 'View all',
            onAction: () =>
                Navigator.of(context).pushReplacementNamed(Routes.adminOrders),
          ),
          const SizedBox(height: AppSpacing.sm),

          if (recentOrders.isEmpty)
            const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No orders yet',
              message: 'New customer and walk-in orders will appear here.',
            )
          else
            ...recentOrders.map((order) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      Routes.adminOrderDetails,
                      arguments: order.id,
                    );
                  },
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  order.orderNo,
                                  style: AppTextStyles.figure.copyWith(
                                    color: AppColors.cobalt,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                StatusChip(status: order.status),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '${order.customerName} • ${order.serviceName} (${order.effectiveQuantity.toStringAsFixed(1)} ${order.serviceUnit})',
                              style: AppTextStyles.caption,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              Formatters.dateTime(order.createdAt),
                              style: AppTextStyles.label,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        Formatters.peso(order.total),
                        style: AppTextStyles.figure,
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: AppSpacing.base),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color accent;

  const _StatCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  style: AppTextStyles.label,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, color: accent, size: 18),
            ],
          ),
          CountUpNumber(
            value: count.toDouble(),
            builder: (val) => '${val.round()}',
            style: AppTextStyles.figureLarge.copyWith(color: accent),
          ),
        ],
      ),
    );
  }
}
