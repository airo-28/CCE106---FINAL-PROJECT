import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../providers/admin_provider.dart';
import '../shared/status_chip.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();

    if (admin.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final recentOrders = admin.allOrders.take(5).toList();

    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(milliseconds: 300));
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Filter Chips Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Overview',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Wrap(
                spacing: 8,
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
          const SizedBox(height: 16),

          // Stat Cards Grid
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 500;
              final crossAxisCount = isWide ? 4 : 2;

              return GridView.count(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: isWide ? 1.4 : 1.3,
                children: [
                  _buildStatCard(
                    title: 'New Orders',
                    value: '${admin.newOrdersCount}',
                    icon: Icons.new_releases_outlined,
                    color: Colors.blueGrey,
                  ),
                  _buildStatCard(
                    title: 'Pickups Today',
                    value: '${admin.pickupsTodayCount}',
                    icon: Icons.local_shipping_outlined,
                    color: WashNowTheme.primaryBlue,
                  ),
                  _buildStatCard(
                    title: 'In Progress',
                    value: '${admin.inProgressCount}',
                    icon: Icons.local_laundry_service_outlined,
                    color: WashNowTheme.accentAqua,
                  ),
                  _buildStatCard(
                    title: 'Ready Delivery',
                    value: '${admin.readyForDeliveryCount}',
                    icon: Icons.check_circle_outline,
                    color: Colors.orange,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),

          // Total Sales Card
          Card(
            margin: EdgeInsets.zero,
            color: Colors.blue.shade900,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(40),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.payments, color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Sales (${admin.selectedRange == AdminDateRange.today ? "Today" : admin.selectedRange == AdminDateRange.sevenDays ? "Last 7 Days" : "Last 30 Days"})',
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          Formatters.peso(admin.salesInSelectedRange),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Sales Trend Line Chart (fl_chart)
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Sales Trend (₱)',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Last 7 Days',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 180,
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: true, drawVerticalLine: false),
                        titlesData: FlTitlesData(
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              getTitlesWidget: (val, meta) {
                                return Text(
                                  '₱${val.toInt()}',
                                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                                );
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: 1,
                              getTitlesWidget: (val, meta) {
                                const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                                final idx = val.toInt();
                                if (idx >= 0 && idx < days.length) {
                                  return Text(
                                    days[idx],
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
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
                        maxY: 1200,
                        lineBarsData: [
                          LineChartBarData(
                            spots: const [
                              FlSpot(0, 350),
                              FlSpot(1, 520),
                              FlSpot(2, 430),
                              FlSpot(3, 780),
                              FlSpot(4, 650),
                              FlSpot(5, 920),
                              FlSpot(6, 1100),
                            ],
                            isCurved: true,
                            color: WashNowTheme.primaryBlue,
                            barWidth: 3,
                            belowBarData: BarAreaData(
                              show: true,
                              color: WashNowTheme.primaryBlue.withAlpha(40),
                            ),
                            dotData: const FlDotData(show: true),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Recent Orders Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Orders',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pushReplacementNamed(Routes.adminOrders);
                },
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Recent Orders List
          ...recentOrders.map((order) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.orderNo,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: WashNowTheme.primaryBlue,
                      ),
                    ),
                    StatusChip(status: order.status),
                  ],
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      '${order.customerName} • ${order.serviceName} (${order.effectiveQuantity.toStringAsFixed(1)} ${order.serviceUnit})',
                    ),
                    Text(
                      Formatters.dateTime(order.createdAt),
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
                trailing: Text(
                  Formatters.peso(order.total),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                onTap: () {
                  Navigator.of(context).pushNamed(
                    Routes.adminOrderDetails,
                    arguments: order.id,
                  );
                },
              ),
            );
          }),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
