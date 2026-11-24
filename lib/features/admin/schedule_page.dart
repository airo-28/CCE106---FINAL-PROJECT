import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../providers/admin_provider.dart';
import '../shared/status_chip.dart';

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
    // Generate 14 days around today (-3 days to +10 days)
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

    // Filter orders scheduled on the selected day
    final dayOrders = admin.allOrders.where((o) {
      return _isSameDay(o.scheduledAt, _selectedDay);
    }).toList();

    // Group by time (hour) and barangay
    // Sort by scheduledAt
    dayOrders.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    final Map<String, List<LaundryOrder>> grouped = {};
    for (final order in dayOrders) {
      final timeStr = DateFormat('h:00 a').format(order.scheduledAt);
      final brgyStr = order.address?.barangay.isNotEmpty == true
          ? 'Brgy. ${order.address!.barangay}'
          : (order.pickupMethod == PickupMethod.dropOffAtShop ? 'At DC Laundry Shop' : 'Tulunan Area');
      final groupKey = '$timeStr • $brgyStr';
      grouped.putIfAbsent(groupKey, () => []).add(order);
    }

    return Scaffold(
      body: Column(
        children: [
          // Horizontal Date Selector
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: SizedBox(
              height: 72,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _days.length,
                itemBuilder: (context, index) {
                  final day = _days[index];
                  final isSelected = _isSameDay(day, _selectedDay);
                  final isToday = _isSameDay(day, DateTime.now());

                  return GestureDetector(
                    onTap: () => setState(() => _selectedDay = day),
                    child: Container(
                      width: 58,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? WashNowTheme.primaryBlue
                            : (isToday ? Colors.blue.shade50 : Colors.white),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? WashNowTheme.primaryBlue
                              : (isToday
                                  ? WashNowTheme.primaryBlue
                                  : Colors.grey.shade300),
                          width: isToday || isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat('EEE').format(day),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.black87,
                            ),
                          ),
                          if (isToday)
                            Container(
                              margin: const EdgeInsets.only(top: 2),
                              width: 4,
                              height: 4,
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.white : WashNowTheme.primaryBlue,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const Divider(height: 1),

          // Header summary for chosen day
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Colors.grey.shade100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('EEEE, MMMM d, y').format(_selectedDay),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${dayOrders.length} scheduled task${dayOrders.length == 1 ? "" : "s"}',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),

          // Schedule List Grouped by Time & Barangay
          Expanded(
            child: grouped.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.event_available,
                            size: 54, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(
                          'No pickups or deliveries for ${DateFormat('MMM d').format(_selectedDay)}',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: grouped.length,
                    itemBuilder: (context, index) {
                      final groupKey = grouped.keys.elementAt(index);
                      final ordersInGroup = grouped[groupKey]!;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                            child: Row(
                              children: [
                                const Icon(Icons.access_time_filled,
                                    size: 16, color: WashNowTheme.primaryBlue),
                                const SizedBox(width: 8),
                                Text(
                                  groupKey,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: WashNowTheme.primaryBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...ordersInGroup.map((order) {
                            final isDelivery =
                                order.returnMethod == ReturnMethod.delivery;
                            return Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isDelivery
                                      ? Colors.orange.shade50
                                      : Colors.blue.shade50,
                                  child: Icon(
                                    isDelivery
                                        ? Icons.delivery_dining_rounded
                                        : Icons.home_work_outlined,
                                    color: isDelivery
                                        ? Colors.orange.shade800
                                        : WashNowTheme.primaryBlue,
                                  ),
                                ),
                                title: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      order.orderNo,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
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
                                      '${order.customerName} (${order.customerMobile})',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w500),
                                    ),
                                    Text(
                                      '${isDelivery ? "Deliver to: " : "Pickup at: "}${order.address?.street ?? "Shop"} ${order.address?.landmark.isNotEmpty == true ? "(${order.address!.landmark})" : ""}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    Text(
                                      '${order.serviceName} • ${Formatters.time(order.scheduledAt)}',
                                      style: const TextStyle(
                                          fontSize: 11, color: Colors.grey),
                                    ),
                                  ],
                                ),
                                trailing: const Icon(Icons.chevron_right),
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
