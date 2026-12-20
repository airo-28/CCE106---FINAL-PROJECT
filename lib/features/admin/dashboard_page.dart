import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/motion.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models/inventory_item.dart';
import '../../data/models/laundry_order.dart';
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
    final todaysOrderCount = admin.allOrders.where((o) {
      return o.createdAt.year == today.year &&
          o.createdAt.month == today.month &&
          o.createdAt.day == today.day;
    }).length;

    final statCards = <Widget>[
      _StatCard(
        title: "Today's Orders",
        caption: 'created today',
        value: todaysOrderCount.toDouble(),
        builder: (val) => '${val.round()}',
        icon: Icons.receipt_long_outlined,
        accent: AppColors.cobalt,
      ),
      _StatCard(
        title: 'Revenue',
        caption: rangeLabel,
        value: admin.salesInSelectedRange,
        builder: Formatters.peso,
        icon: Icons.payments_outlined,
        accent: AppColors.success,
      ),
      _StatCard(
        title: 'Pending Orders',
        caption: 'awaiting pickup',
        value: admin.newOrdersCount.toDouble(),
        builder: (val) => '${val.round()}',
        icon: Icons.hourglass_empty_rounded,
        accent: AppColors.warning,
      ),
      _StatCard(
        title: 'Low-Stock Items',
        caption: 'at or below reorder',
        value: lowStockItems.length.toDouble(),
        builder: (val) => '${val.round()}',
        icon: Icons.inventory_2_outlined,
        accent: lowStockItems.isEmpty ? AppColors.success : AppColors.error,
      ),
    ];

    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(milliseconds: 250));
      },
      child: ListView(
        padding: EdgeInsets.zero,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const _DashboardHero(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base,
              AppSpacing.lg,
              AppSpacing.base,
              AppSpacing.base,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                      runSpacing: AppSpacing.sm,
                      children: [
                        _RangeChip(
                          label: 'Today',
                          selected:
                              admin.selectedRange == AdminDateRange.today,
                          onSelected: () =>
                              admin.setDateRange(AdminDateRange.today),
                        ),
                        _RangeChip(
                          label: '7 Days',
                          selected:
                              admin.selectedRange == AdminDateRange.sevenDays,
                          onSelected: () =>
                              admin.setDateRange(AdminDateRange.sevenDays),
                        ),
                        _RangeChip(
                          label: '30 Days',
                          selected:
                              admin.selectedRange == AdminDateRange.thirtyDays,
                          onSelected: () =>
                              admin.setDateRange(AdminDateRange.thirtyDays),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.base),

                // Stat Cards Grid
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 600;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: statCards.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isWide ? 4 : 2,
                        crossAxisSpacing: AppSpacing.md,
                        mainAxisSpacing: AppSpacing.md,
                        mainAxisExtent: 144,
                      ),
                      itemBuilder: (context, index) => statCards[index],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.base),

                // Sales Trend Chart
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'Sales Trend',
                        subtitle: 'Paid sales over the last 7 days',
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (peakSales <= 0)
                        const _DashboardEmptyState(
                          painter: _SalesEmptyPainter(),
                          tint: AppColors.aquaTint,
                          semanticsLabel:
                              'Illustration of a rising sales chart',
                          title: 'No paid sales yet',
                          message:
                              'Paid orders from the last 7 days will appear here.',
                        )
                      else
                        SizedBox(
                          height: 196,
                          child: LineChart(
                            LineChartData(
                              gridData: FlGridData(
                                show: true,
                                drawVerticalLine: false,
                                getDrawingHorizontalLine: (_) => const FlLine(
                                  color: Color(0xFFE8EEF5),
                                  strokeWidth: 1,
                                  dashArray: [4, 4],
                                ),
                              ),
                              titlesData: FlTitlesData(
                                rightTitles: const AxisTitles(
                                  sideTitles:
                                      SideTitles(showTitles: false),
                                ),
                                topTitles: const AxisTitles(
                                  sideTitles:
                                      SideTitles(showTitles: false),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 44,
                                    getTitlesWidget: (val, meta) => Text(
                                      _compactAxisPeso(val),
                                      style: AppTextStyles.label.copyWith(
                                        fontSize: 10,
                                      ),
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
                                        final day = today.subtract(
                                          Duration(days: 6 - idx),
                                        );
                                        final isToday = idx == 6;
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            top: AppSpacing.sm,
                                          ),
                                          child: Text(
                                            DateFormat('E').format(day),
                                            style: AppTextStyles.label
                                                .copyWith(
                                                  fontSize: 11,
                                                  color: isToday
                                                      ? AppColors.cobalt
                                                      : AppColors.textMuted,
                                                  fontWeight: isToday
                                                      ? FontWeight.w600
                                                      : FontWeight.w500,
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
                              lineTouchData: LineTouchData(
                                enabled: true,
                                touchTooltipData: LineTouchTooltipData(
                                  getTooltipColor: (_) => AppColors.navy,
                                  tooltipBorderRadius: AppRadius.tagAll,
                                  tooltipPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  getTooltipItems: (spots) => spots
                                      .map(
                                        (spot) => LineTooltipItem(
                                          Formatters.peso(spot.y),
                                          AppTextStyles.label.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                              lineBarsData: [
                                LineChartBarData(
                                  spots: List.generate(
                                    7,
                                    (i) => FlSpot(i.toDouble(), dailySales[i]),
                                  ),
                                  isCurved: true,
                                  curveSmoothness: 0.3,
                                  preventCurveOverShooting: true,
                                  barWidth: 3,
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppColors.navy,
                                      AppColors.cobalt,
                                      AppColors.aqua,
                                    ],
                                  ),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        AppColors.cobalt.withAlpha(62),
                                        AppColors.aqua.withAlpha(8),
                                      ],
                                    ),
                                  ),
                                  dotData: FlDotData(
                                    show: true,
                                    getDotPainter: (spot, percent, bar, index) =>
                                        FlDotCirclePainter(
                                          radius: 3.5,
                                          color: AppColors.surface,
                                          strokeWidth: 2,
                                          strokeColor: AppColors.cobalt,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            duration: AppMotion.reduceMotion(context)
                                ? Duration.zero
                                : AppMotion.slow,
                            curve: AppMotion.curve,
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
                  onAction: () => Navigator.of(context)
                      .pushReplacementNamed(Routes.adminInventory),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (lowStockItems.isEmpty)
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.base,
                      vertical: AppSpacing.lg,
                    ),
                    child: _DashboardEmptyState(
                      painter: const _StockOkPainter(),
                      tint: inv.items.isEmpty
                          ? AppColors.cobaltTint
                          : AppColors.successSurface,
                      semanticsLabel:
                          'Illustration of a stocked supply crate with a check mark',
                      title: inv.items.isEmpty
                          ? 'No inventory items yet'
                          : 'All supplies are stocked',
                      message: inv.items.isEmpty
                          ? 'Add supplies in Inventory to start tracking stock levels.'
                          : 'All active supplies are above their reorder levels.',
                    ),
                  )
                else
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.base,
                      vertical: AppSpacing.xs,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < lowStockItems.take(4).length; i++)
                          ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                color: Color(0xFFEAF1F6),
                              ),
                            _LowStockRow(item: lowStockItems[i]),
                          ],
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.xl),

                // Recent Orders
                SectionHeader(
                  title: 'Recent Orders',
                  actionLabel: 'View all',
                  onAction: () => Navigator.of(context)
                      .pushReplacementNamed(Routes.adminOrders),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (recentOrders.isEmpty)
                  const AppCard(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.base,
                      vertical: AppSpacing.lg,
                    ),
                    child: _DashboardEmptyState(
                      painter: _EmptyOrdersPainter(),
                      tint: AppColors.cobaltTint,
                      semanticsLabel:
                          'Illustration of a laundry order ticket with bubbles',
                      title: 'No orders yet',
                      message:
                          'New customer and walk-in orders will appear here.',
                    ),
                  )
                else
                  ...recentOrders.asMap().entries.map((entry) {
                    final order = entry.value;
                    return StaggeredEntrance(
                      index: entry.key,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _RecentOrderCard(
                          order: order,
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              Routes.adminOrderDetails,
                              arguments: order.id,
                            );
                          },
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _compactAxisPeso(double value) {
  if (value >= 1000) {
    final thousands = value / 1000;
    final formatted = thousands == thousands.roundToDouble()
        ? thousands.toInt().toString()
        : thousands.toStringAsFixed(1);
    return '₱${formatted}k';
  }
  return '₱${value.toInt()}';
}

class _DashboardHero extends StatelessWidget {
  const _DashboardHero();

  @override
  Widget build(BuildContext context) {
    return const BrandHero(
      key: ValueKey('admin-dashboard-hero'),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Shop overview',
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xCCFFFFFF),
                  ),
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  'DC Laundry',
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  'Tulunan, Cotabato',
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xE6FFFFFF),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.md),
          _HeroBadge(),
        ],
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(28),
        borderRadius: AppRadius.controlAll,
        border: Border.all(color: Colors.white.withAlpha(60)),
      ),
      child: const Center(
        child: Icon(
          Icons.local_laundry_service_outlined,
          color: Colors.white,
          size: 26,
        ),
      ),
    );
  }
}

class _RangeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _RangeChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      selectedColor: AppColors.cobalt,
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: selected ? AppColors.cobalt : AppColors.border,
      ),
      labelStyle: AppTextStyles.label.copyWith(
        fontSize: 12,
        color: selected ? Colors.white : AppColors.textSecondary,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
      onSelected: (val) {
        if (val) onSelected();
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String caption;
  final double value;
  final String Function(double) builder;
  final IconData icon;
  final Color accent;

  const _StatCard({
    required this.title,
    required this.caption,
    required this.value,
    required this.builder,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent.withAlpha(24),
              borderRadius: AppRadius.controlAll,
            ),
            child: Icon(icon, size: 19, color: accent),
          ),
          const Spacer(),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: CountUpNumber(
              value: value,
              builder: builder,
              style: AppTextStyles.figureLarge.copyWith(
                color: accent,
                fontSize: 22,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _LowStockRow extends StatelessWidget {
  final InventoryItem item;

  const _LowStockRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final status = InventoryRules.stockStatus(item);
    final isOut = status == StockStatus.out;
    final accent = isOut ? AppColors.error : AppColors.warning;
    final surface = isOut ? AppColors.errorSurface : AppColors.warningSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: surface,
              borderRadius: AppRadius.controlAll,
            ),
            alignment: Alignment.center,
            child: AppSvgIcon(
              AppSvgIcon.forInventoryCategory(item.category),
              size: 18,
              color: accent,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.currentStock.toStringAsFixed(1)} ${item.unit.label} • Reorder ≤ ${item.reorderLevel.toStringAsFixed(1)} ${item.unit.label}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          StockStatusBadge(status: status),
        ],
      ),
    );
  }
}

class _RecentOrderCard extends StatelessWidget {
  final LaundryOrder order;
  final VoidCallback onTap;

  const _RecentOrderCard({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          Text(
                            order.orderNo,
                            style: AppTextStyles.figure.copyWith(
                              color: AppColors.cobalt,
                            ),
                          ),
                          if (order.isWalkIn)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.cobaltTint,
                                borderRadius: AppRadius.tagAll,
                              ),
                              child: Text(
                                'Walk-in',
                                style: AppTextStyles.label.copyWith(
                                  fontSize: 11,
                                  color: AppColors.cobalt,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    StatusChip(status: order.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        '${order.customerName} • ${order.serviceName} (${order.effectiveQuantity.toStringAsFixed(1)} ${order.serviceUnit})',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      Formatters.peso(order.total),
                      style: AppTextStyles.figure,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  Formatters.dateTime(order.createdAt),
                  style: AppTextStyles.label,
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

class _DashboardEmptyState extends StatelessWidget {
  final CustomPainter painter;
  final Color tint;
  final String semanticsLabel;
  final String title;
  final String message;

  const _DashboardEmptyState({
    required this.painter,
    required this.tint,
    required this.semanticsLabel,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          image: true,
          label: semanticsLabel,
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: AppRadius.cardAll,
            ),
            child: Center(
              child: CustomPaint(size: const Size.square(64), painter: painter),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.titleMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 260),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
        ),
      ],
    );
  }
}

class _EmptyOrdersPainter extends CustomPainter {
  const _EmptyOrdersPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64, size.height / 64);
    final outline = Paint()
      ..color = AppColors.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final whiteFill = Paint()..color = Colors.white;
    final aquaFill = Paint()..color = AppColors.aqua.withAlpha(85);
    final ring = Paint()
      ..color = AppColors.cobalt.withAlpha(38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (final radius in [7.0, 12.0, 17.0]) {
      canvas.drawCircle(const Offset(49, 15), radius, ring);
    }

    final ticket = RRect.fromRectAndRadius(
      const Rect.fromLTWH(12, 10, 34, 46),
      const Radius.circular(6),
    );
    canvas.drawRRect(ticket, whiteFill);
    canvas.drawRRect(ticket, outline);
    canvas.drawCircle(
      const Offset(20, 20),
      2.2,
      Paint()..color = AppColors.cobalt,
    );
    canvas.drawLine(const Offset(26, 20), const Offset(39, 20), outline);
    canvas.drawLine(const Offset(18, 29), const Offset(40, 29), outline);
    canvas.drawLine(const Offset(18, 36), const Offset(34, 36), outline);
    canvas.drawLine(const Offset(18, 43), const Offset(28, 43), outline);
    canvas.drawCircle(const Offset(49, 47), 6, aquaFill);
    canvas.drawCircle(const Offset(49, 47), 6, outline);
    canvas.drawCircle(
      const Offset(9, 47),
      2.4,
      Paint()..color = AppColors.aqua,
    );
    canvas.drawCircle(
      const Offset(48, 33),
      2,
      Paint()..color = AppColors.cobalt.withAlpha(140),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EmptyOrdersPainter oldDelegate) => false;
}

class _SalesEmptyPainter extends CustomPainter {
  const _SalesEmptyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64, size.height / 64);
    final ring = Paint()
      ..color = AppColors.cobalt.withAlpha(38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (final radius in [6.0, 11.0]) {
      canvas.drawCircle(const Offset(14, 14), radius, ring);
    }

    final axis = Paint()
      ..color = AppColors.navy.withAlpha(190)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(10, 52), const Offset(55, 52), axis);

    final linePath = Path()
      ..moveTo(15, 43)
      ..lineTo(26, 33)
      ..lineTo(36, 37)
      ..lineTo(48, 20);
    final areaPath = Path.from(linePath)
      ..lineTo(48, 52)
      ..lineTo(15, 52)
      ..close();
    canvas.drawPath(
      areaPath,
      Paint()
        ..color = AppColors.aqua.withAlpha(55)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      linePath,
      Paint()
        ..color = AppColors.cobalt
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final pointPaint = Paint()..color = Colors.white;
    final strokePaint = Paint()
      ..color = AppColors.cobalt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    for (final point in const [
      Offset(15, 43),
      Offset(26, 33),
      Offset(36, 37),
      Offset(48, 20),
    ]) {
      canvas.drawCircle(point, 3, pointPaint);
      canvas.drawCircle(point, 3, strokePaint);
    }
    canvas.drawCircle(
      const Offset(52, 12),
      2.2,
      Paint()..color = AppColors.aqua,
    );
    canvas.drawCircle(
      const Offset(24, 18),
      1.8,
      Paint()..color = AppColors.cobalt.withAlpha(120),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SalesEmptyPainter oldDelegate) => false;
}

class _StockOkPainter extends CustomPainter {
  const _StockOkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64, size.height / 64);
    final outline = Paint()
      ..color = AppColors.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final ring = Paint()
      ..color = AppColors.cobalt.withAlpha(38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (final radius in [7.0, 12.0]) {
      canvas.drawCircle(const Offset(50, 14), radius, ring);
    }

    final box = RRect.fromRectAndRadius(
      const Rect.fromLTWH(11, 24, 38, 28),
      const Radius.circular(6),
    );
    canvas.drawRRect(box, Paint()..color = Colors.white);
    canvas.drawRRect(box, outline);
    canvas.drawLine(const Offset(11, 34), const Offset(49, 34), outline);
    canvas.drawLine(const Offset(11, 42), const Offset(49, 42), outline);
    canvas.drawLine(const Offset(20, 24), const Offset(24, 16), outline);
    canvas.drawLine(const Offset(24, 16), const Offset(36, 16), outline);
    canvas.drawLine(const Offset(36, 16), const Offset(40, 24), outline);

    canvas.drawCircle(
      const Offset(47, 45),
      10,
      Paint()..color = AppColors.success,
    );
    final check = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(42.5, 45)
        ..lineTo(45.8, 48.3)
        ..lineTo(51.5, 41.8),
      check,
    );
    canvas.drawCircle(
      const Offset(9, 17),
      2.4,
      Paint()..color = AppColors.aqua,
    );
    canvas.drawCircle(
      const Offset(18, 11),
      1.6,
      Paint()..color = AppColors.cobalt.withAlpha(140),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _StockOkPainter oldDelegate) => false;
}
