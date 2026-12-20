import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../providers/admin_provider.dart';
import '../../providers/inventory_provider.dart';
import '../shared/shared.dart';

class SalesReportPage extends StatefulWidget {
  const SalesReportPage({super.key});

  @override
  State<SalesReportPage> createState() => _SalesReportPageState();
}

class _SalesReportPageState extends State<SalesReportPage> {
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dateRange = DateTimeRange(
      start: now.subtract(const Duration(days: 14)),
      end: now,
    );
  }

  String _formatShortRange(DateTimeRange range) {
    final start = range.start;
    final end = range.end;
    if (start.year == end.year) {
      return '${DateFormat('MMM d').format(start)} – ${DateFormat('MMM d, y').format(end)}';
    }
    return '${DateFormat('MMM d, y').format(start)} – ${DateFormat('MMM d, y').format(end)}';
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: now.add(const Duration(days: 1)),
      initialDateRange: _dateRange,
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
    }
  }

  Future<void> _exportPdfReport(
    List<LaundryOrder> paidOrders,
    Map<String, double> serviceTotals,
    double totalGcash,
    double totalCash,
    double grandTotal,
    List<_SupplyUsageSummary> suppliesUsed,
  ) async {
    final range = _dateRange;
    if (range == null) return;
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'WashNow — DC Laundry',
                        style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        'Tulunan, Cotabato, Philippines',
                        style: const pw.TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  pw.Text(
                    'SALES REPORT',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              'Date Range: ${Formatters.date(range.start)} to ${Formatters.date(range.end)}',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
            ),
            pw.SizedBox(height: 16),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey300),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  pw.Column(
                    children: [
                      pw.Text(
                        'Total Paid Orders',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.Text(
                        '${paidOrders.length}',
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Text(
                        'GCash Revenue',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.Text(
                        Formatters.peso(totalGcash),
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Text(
                        'Cash Revenue',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.Text(
                        Formatters.peso(totalCash),
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Text(
                        'Grand Total Sales',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.Text(
                        Formatters.peso(grandTotal),
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Text(
              'Revenue by Service',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headers: ['Service Name', 'Total Sales (PHP)'],
              data: serviceTotals.entries
                  .map((e) => [e.key, Formatters.peso(e.value)])
                  .toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.grey200,
              ),
              cellAlignment: pw.Alignment.centerLeft,
            ),
            pw.SizedBox(height: 20),
            pw.Text(
              'Paid Orders Transaction Details',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headers: [
                'Order #',
                'Customer',
                'Service',
                'Date',
                'Payment',
                'Amount',
              ],
              data: paidOrders.map((o) {
                return [
                  o.orderNo,
                  o.customerName,
                  o.serviceName,
                  Formatters.date(o.createdAt),
                  o.paymentMethod == PaymentMethod.gcash ? 'GCash' : 'Cash',
                  Formatters.peso(o.total),
                ];
              }).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.grey200,
              ),
              cellAlignment: pw.Alignment.centerLeft,
            ),
            if (suppliesUsed.isNotEmpty) ...[
              pw.SizedBox(height: 20),
              pw.Text(
                'Supplies Used',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.TableHelper.fromTextArray(
                headers: ['Supply Item', 'Quantity Used', 'Est. Cost (PHP)'],
                data: suppliesUsed
                    .map(
                      (s) => [
                        s.name,
                        '${s.quantityUsed.toStringAsFixed(1)} ${s.unit}',
                        s.estimatedCost != null
                            ? Formatters.peso(s.estimatedCost!)
                            : '—',
                      ],
                    )
                    .toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.grey200,
                ),
                cellAlignment: pw.Alignment.centerLeft,
              ),
            ],
            pw.SizedBox(height: 24),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                'Generated via WashNow App • DC Laundry Tulunan',
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: PdfColors.grey600,
                ),
              ),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'WashNow_Sales_Report_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final inv = context.watch<InventoryProvider>();

    if (admin.isLoading) {
      return const SkeletonCardList(itemCount: 4);
    }
    if (admin.errorMessage != null) {
      return EmptyState(
        isError: true,
        icon: Icons.error_outline,
        title: 'Unable to load sales report',
        message: admin.errorMessage!,
      );
    }

    final paidOrders = admin.allOrders.where((o) {
      if (!o.isPaid) return false;
      if (_dateRange == null) return true;
      final start = DateTime(
        _dateRange!.start.year,
        _dateRange!.start.month,
        _dateRange!.start.day,
      );
      final end = DateTime(
        _dateRange!.end.year,
        _dateRange!.end.month,
        _dateRange!.end.day,
        23,
        59,
        59,
      );
      return !o.createdAt.isBefore(start) && !o.createdAt.isAfter(end);
    }).toList();

    final Map<String, double> serviceTotals = {};
    double totalGcash = 0;
    double totalCash = 0;

    for (final order in paidOrders) {
      serviceTotals[order.serviceName] =
          (serviceTotals[order.serviceName] ?? 0.0) + order.total;
      if (order.paymentMethod == PaymentMethod.gcash) {
        totalGcash += order.total;
      } else {
        totalCash += order.total;
      }
    }

    final grandTotal = totalGcash + totalCash;

    final Map<String, double> usageByItem = {};
    for (final m in inv.movements) {
      if (m.type != StockMovementType.usage) continue;
      if (_dateRange != null) {
        final start = DateTime(
          _dateRange!.start.year,
          _dateRange!.start.month,
          _dateRange!.start.day,
        );
        final end = DateTime(
          _dateRange!.end.year,
          _dateRange!.end.month,
          _dateRange!.end.day,
          23,
          59,
          59,
        );
        if (m.createdAt.isBefore(start) || m.createdAt.isAfter(end)) continue;
      }
      final used = m.quantityChange < 0 ? -m.quantityChange : m.quantityChange;
      usageByItem[m.itemId] = (usageByItem[m.itemId] ?? 0.0) + used;
    }

    final itemsById = inv.itemsById;
    final suppliesUsed = usageByItem.entries.map((e) {
      final item = itemsById[e.key];
      final cost = item?.unitCost != null ? item!.unitCost! * e.value : null;
      return _SupplyUsageSummary(
        name: item?.name ?? 'Removed supply',
        unit: item?.unit.label ?? '',
        quantityUsed: e.value,
        estimatedCost: cost,
      );
    }).toList();

    final maxServiceTotal = serviceTotals.values.fold<double>(
      0,
      (max, value) => value > max ? value : max,
    );
    final chartMaxY = maxServiceTotal <= 0
        ? 500.0
        : (maxServiceTotal * 1.3).clamp(500.0, double.infinity);

    return Scaffold(
      body: ListView(
        padding: AppSpacing.page,
        children: [
          // Date Range & Export Bar
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.cobaltTint,
                        borderRadius: AppRadius.controlAll,
                      ),
                      child: const Icon(
                        Icons.date_range_outlined,
                        size: 17,
                        color: AppColors.cobalt,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Report Period',
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SecondaryButton(
                      icon: Icons.date_range_outlined,
                      isFullWidth: false,
                      label: _dateRange != null
                          ? _formatShortRange(_dateRange!)
                          : 'Select Date Range',
                      onPressed: _pickDateRange,
                    ),
                    PrimaryButton(
                      icon: Icons.picture_as_pdf_outlined,
                      label: 'Export PDF',
                      backgroundColor: AppColors.success,
                      isFullWidth: false,
                      onPressed: () => _exportPdfReport(
                        paidOrders,
                        serviceTotals,
                        totalGcash,
                        totalCash,
                        grandTotal,
                        suppliesUsed,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.base),

          // GCash & Cash Breakdown Cards
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: 'GCash Revenue',
                    value: Formatters.peso(totalGcash),
                    subtitle:
                        '${paidOrders.where((o) => o.paymentMethod == PaymentMethod.gcash).length} orders',
                    color: AppColors.gcashBlue,
                    icon: Icons.account_balance_wallet_outlined,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _SummaryCard(
                    title: 'Cash Revenue',
                    value: Formatters.peso(totalCash),
                    subtitle:
                        '${paidOrders.where((o) => o.paymentMethod == PaymentMethod.cash).length} orders',
                    color: AppColors.success,
                    icon: Icons.payments_outlined,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Grand Total Card
          BrandHero(
            borderRadius: AppRadius.cardAll,
            padding: const EdgeInsets.all(AppSpacing.base),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Sales (Selected Range)',
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white.withAlpha(225),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Verified paid transactions',
                        style: AppTextStyles.label.copyWith(
                          color: Colors.white.withAlpha(190),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Flexible(
                  flex: 2,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      Formatters.peso(grandTotal),
                      style: AppTextStyles.figureLarge.copyWith(
                        color: Colors.white,
                        fontSize: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.base),

          // Revenue by Service Bar Chart
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Revenue by Service',
                  subtitle: 'Breakdown across laundry service types',
                ),
                const SizedBox(height: AppSpacing.lg),
                if (serviceTotals.isEmpty)
                  const EmptyState(
                    icon: Icons.bar_chart_outlined,
                    title: 'No paid orders',
                    message: 'No paid orders found in this date range.',
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final neededWidth = serviceTotals.length * 72.0;
                      final chartWidth = neededWidth > constraints.maxWidth
                          ? neededWidth
                          : constraints.maxWidth;
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(
                          width: chartWidth,
                          height: 200,
                          child: BarChart(
                            duration: AppMotion.reduceMotion(context)
                                ? Duration.zero
                                : AppMotion.slow,
                            curve: AppMotion.curve,
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,
                              maxY: chartMaxY,
                              barTouchData: BarTouchData(
                                enabled: true,
                                touchTooltipData: BarTouchTooltipData(
                                  getTooltipColor: (_) => AppColors.navy,
                                  getTooltipItem: (_, _, rod, _) =>
                                      BarTooltipItem(
                                        Formatters.peso(rod.toY),
                                        AppTextStyles.label.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                ),
                              ),
                              titlesData: FlTitlesData(
                                show: true,
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (val, meta) {
                                      final index = val.toInt();
                                      if (index >= 0 &&
                                          index < serviceTotals.length) {
                                        final name = serviceTotals.keys
                                            .elementAt(index);
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            top: AppSpacing.sm,
                                          ),
                                          child: SizedBox(
                                            width: 58,
                                            child: Text(
                                              name.split(' ').first,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                              style: AppTextStyles.label
                                                  .copyWith(fontSize: 10),
                                            ),
                                          ),
                                        );
                                      }
                                      return const SizedBox.shrink();
                                    },
                                  ),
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
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                              ),
                              gridData: FlGridData(
                                show: true,
                                drawVerticalLine: false,
                                getDrawingHorizontalLine: (_) => const FlLine(
                                  color: AppColors.border,
                                  strokeWidth: 1,
                                  dashArray: [4, 4],
                                ),
                              ),
                              borderData: FlBorderData(show: false),
                              barGroups: serviceTotals.entries
                                  .toList()
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                    return BarChartGroupData(
                                      x: entry.key,
                                      barRods: [
                                        BarChartRodData(
                                          toY: entry.value.value,
                                          gradient: const LinearGradient(
                                            begin: Alignment.bottomCenter,
                                            end: Alignment.topCenter,
                                            colors: [
                                              AppColors.navy,
                                              AppColors.cobalt,
                                            ],
                                          ),
                                          width: 22,
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(8),
                                              ),
                                        ),
                                      ],
                                    );
                                  })
                                  .toList(),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Paid Orders Section
          SectionHeader(
            title: 'Paid Orders (${paidOrders.length})',
            trailing: const Text(
              'DC Laundry Tulunan',
              style: AppTextStyles.label,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (paidOrders.isEmpty)
            const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No paid transactions',
              message: 'Paid orders in this date range will appear here.',
            )
          else
            ...paidOrders.map((order) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _PaidOrderCard(order: order),
              );
            }),
          const SizedBox(height: AppSpacing.base),
          const SectionHeader(title: 'Supplies Used'),
          const SizedBox(height: AppSpacing.sm),
          if (suppliesUsed.isEmpty)
            const EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No supply usage recorded',
              message: 'Supplies deducted when orders move to Washing will appear here.',
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: List.generate(suppliesUsed.length, (index) {
                  final s = suppliesUsed[index];
                  return Column(
                    children: [
                      if (index > 0)
                        const Divider(height: 1, color: AppColors.border),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm + 2,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.cobaltTint,
                                borderRadius: AppRadius.controlAll,
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.inventory_2_outlined,
                                size: 18,
                                color: AppColors.cobalt,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${s.quantityUsed.toStringAsFixed(1)} ${s.unit}',
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                              ),
                            ),
                            if (s.estimatedCost != null) ...[
                              const SizedBox(width: AppSpacing.sm),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 100,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    Formatters.peso(s.estimatedCost!),
                                    style: AppTextStyles.figure.copyWith(
                                      fontSize: 13,
                                      color: AppColors.cobalt,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          const SizedBox(height: AppSpacing.base),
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

class _SupplyUsageSummary {
  final String name;
  final String unit;
  final double quantityUsed;
  final double? estimatedCost;

  const _SupplyUsageSummary({
    required this.name,
    required this.unit,
    required this.quantityUsed,
    this.estimatedCost,
  });
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withAlpha(24),
                  borderRadius: AppRadius.controlAll,
                ),
                child: Icon(icon, size: 17, color: color),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTextStyles.figureLarge.copyWith(
                fontSize: 18,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label,
          ),
        ],
      ),
    );
  }
}

class _PaidOrderCard extends StatelessWidget {
  final LaundryOrder order;

  const _PaidOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final isGcash = order.paymentMethod == PaymentMethod.gcash;
    final payColor = isGcash ? AppColors.gcashBlue : AppColors.success;
    final paySurface = isGcash
        ? AppColors.cobaltTint
        : AppColors.successSurface;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base + AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        order.orderNo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.figure.copyWith(
                          fontSize: 14,
                          color: AppColors.cobalt,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: paySurface,
                        borderRadius: AppRadius.tagAll,
                        border: Border.all(color: payColor.withAlpha(60)),
                      ),
                      child: Text(
                        isGcash ? 'GCash' : 'Cash',
                        style: AppTextStyles.label.copyWith(
                          fontSize: 11,
                          color: payColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  order.customerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  order.serviceName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule,
                      size: 13,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        Formatters.date(order.createdAt),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 120),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          Formatters.peso(order.total),
                          style: AppTextStyles.figure,
                        ),
                      ),
                    ),
                  ],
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
                color: payColor,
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
