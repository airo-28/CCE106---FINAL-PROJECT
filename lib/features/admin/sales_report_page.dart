import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../providers/admin_provider.dart';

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
  ) async {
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
              'Date Range: ${Formatters.date(_dateRange!.start)} to ${Formatters.date(_dateRange!.end)}',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
            ),
            pw.SizedBox(height: 16),

            // Summary Totals Table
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
                      pw.Text('Total Paid Orders',
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.Text('${paidOrders.length}',
                          style: pw.TextStyle(
                              fontSize: 14, fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Text('GCash Revenue',
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.Text(Formatters.peso(totalGcash),
                          style: pw.TextStyle(
                              fontSize: 14, fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Text('Cash Revenue',
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.Text(Formatters.peso(totalCash),
                          style: pw.TextStyle(
                              fontSize: 14, fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Text('Grand Total Sales',
                          style: const pw.TextStyle(fontSize: 10)),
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

            // Services Breakdown Table
            pw.Text('Revenue by Service',
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headers: ['Service Name', 'Total Sales (PHP)'],
              data: serviceTotals.entries
                  .map((e) => [e.key, Formatters.peso(e.value)])
                  .toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headerDecoration:
                  const pw.BoxDecoration(color: PdfColors.grey200),
              cellAlignment: pw.Alignment.centerLeft,
            ),
            pw.SizedBox(height: 20),

            // Paid Orders Table
            pw.Text('Paid Orders Transaction Details',
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headers: ['Order #', 'Customer', 'Service', 'Date', 'Payment', 'Amount'],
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
              headerDecoration:
                  const pw.BoxDecoration(color: PdfColors.grey200),
              cellAlignment: pw.Alignment.centerLeft,
            ),
            pw.SizedBox(height: 24),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                'Generated via WashNow App • DC Laundry Tulunan',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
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

    // Filter paid orders within date range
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

    // Group sales by service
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

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Date Range Filter Card + Export Button
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.date_range),
                      label: Text(
                        _dateRange != null
                            ? '${Formatters.date(_dateRange!.start)} – ${Formatters.date(_dateRange!.end)}'
                            : 'Select Date Range',
                      ),
                      onPressed: _pickDateRange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                    ),
                    icon: const Icon(Icons.picture_as_pdf, size: 18),
                    label: const Text('Export PDF'),
                    onPressed: () => _exportPdfReport(
                      paidOrders,
                      serviceTotals,
                      totalGcash,
                      totalCash,
                      grandTotal,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Total Sales Summary Cards
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  title: 'GCash Revenue',
                  value: Formatters.peso(totalGcash),
                  subtitle: '${paidOrders.where((o) => o.paymentMethod == PaymentMethod.gcash).length} orders',
                  color: const Color(0xFF005CEE),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  title: 'Cash Revenue',
                  value: Formatters.peso(totalCash),
                  subtitle: '${paidOrders.where((o) => o.paymentMethod == PaymentMethod.cash).length} orders',
                  color: Colors.green.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Card(
            margin: EdgeInsets.zero,
            color: Colors.blue.shade900,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Sales (Selected Range)',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      Text(
                        'All verified paid transactions',
                        style: TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ],
                  ),
                  Text(
                    Formatters.peso(grandTotal),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Bar Chart: Sales by Service (fl_chart)
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Revenue by Service',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Breakdown across laundry service types',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 180,
                    child: serviceTotals.isEmpty
                        ? const Center(
                            child: Text('No paid orders in this date range.'))
                        : BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,
                              maxY: (serviceTotals.values.fold<double>(
                                          0, (max, v) => v > max ? v : max) *
                                      1.3)
                                  .clamp(500.0, 10000.0),
                              barTouchData: BarTouchData(enabled: true),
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
                                          padding:
                                              const EdgeInsets.only(top: 8),
                                          child: Text(
                                            name.split(' ').first,
                                            style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600),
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
                                    reservedSize: 46,
                                    getTitlesWidget: (val, meta) {
                                      return Text(
                                        '₱${val.toInt()}',
                                        style: const TextStyle(
                                            fontSize: 10, color: Colors.grey),
                                      );
                                    },
                                  ),
                                ),
                                topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false)),
                                rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false)),
                              ),
                              gridData: const FlGridData(
                                  show: true, drawVerticalLine: false),
                              borderData: FlBorderData(show: false),
                              barGroups: serviceTotals.entries
                                  .toList()
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                final idx = entry.key;
                                final val = entry.value.value;
                                return BarChartGroupData(
                                  x: idx,
                                  barRods: [
                                    BarChartRodData(
                                      toY: val,
                                      color: WashNowTheme.primaryBlue,
                                      width: 22,
                                      borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(6)),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Paid Orders Table Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Paid Orders (${paidOrders.length})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                'DC Laundry Tulunan',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Paid Orders Table Card
          Card(
            margin: EdgeInsets.zero,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 16,
                columns: const [
                  DataColumn(label: Text('Order #')),
                  DataColumn(label: Text('Customer')),
                  DataColumn(label: Text('Service')),
                  DataColumn(label: Text('Payment')),
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Amount', textAlign: TextAlign.right)),
                ],
                rows: paidOrders.map((order) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          order.orderNo,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: WashNowTheme.primaryBlue,
                          ),
                        ),
                      ),
                      DataCell(Text(order.customerName)),
                      DataCell(Text(order.serviceName)),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: order.paymentMethod == PaymentMethod.gcash
                                ? Colors.blue.shade50
                                : Colors.green.shade50,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            order.paymentMethod == PaymentMethod.gcash
                                ? 'GCash'
                                : 'Cash',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: order.paymentMethod == PaymentMethod.gcash
                                  ? Colors.blue.shade800
                                  : Colors.green.shade800,
                            ),
                          ),
                        ),
                      ),
                      DataCell(Text(Formatters.date(order.createdAt))),
                      DataCell(
                        Text(
                          Formatters.peso(order.total),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
