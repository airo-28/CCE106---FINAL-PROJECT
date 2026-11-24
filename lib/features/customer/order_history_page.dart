import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_draft_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/services_provider.dart';
import '../shared/status_chip.dart';
import '../shared/washnow_app_bar.dart';

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final int _navIndex = 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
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

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final ordersProv = context.watch<OrdersProvider>();

    return Scaffold(
      appBar: WashNowAppBar(
        title: 'My Orders',
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Active Orders'),
            Tab(text: 'Past Orders'),
          ],
        ),
      ),
      body: StreamBuilder<List<LaundryOrder>>(
        stream: user != null
            ? ordersProv.watchCustomerOrders(user.id)
            : const Stream.empty(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final allOrders = snapshot.data ?? [];
          final activeOrders = allOrders.where((o) => o.isActive).toList();
          final pastOrders = allOrders.where((o) => !o.isActive).toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildOrdersList(activeOrders, isActiveTab: true),
              _buildOrdersList(pastOrders, isActiveTab: false),
            ],
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: _onNavigationItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersList(List<LaundryOrder> orders, {required bool isActiveTab}) {
    if (orders.isEmpty) {
      return _buildEmptyState(isActiveTab);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Navigator.of(context).pushNamed(
                Routes.orderTracking,
                arguments: order.id,
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        order.orderNo,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: WashNowTheme.primaryBlue,
                        ),
                      ),
                      StatusChip(status: order.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${order.serviceName} • ${order.effectiveQuantity.toStringAsFixed(1)} ${order.serviceUnit}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        Formatters.dateTime(order.createdAt),
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.isEstimated ? 'Estimated' : 'Final Total',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          Text(
                            Formatters.peso(order.total),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          if (order.status == OrderStatus.completed)
                            ElevatedButton.icon(
                              icon: const Icon(Icons.replay_rounded, size: 16),
                              label: const Text('Reorder'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                textStyle: const TextStyle(fontSize: 13),
                              ),
                              onPressed: () => _handleReorder(order),
                            )
                          else
                            OutlinedButton.icon(
                              icon: const Icon(Icons.track_changes, size: 16),
                              label: const Text('Track'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                textStyle: const TextStyle(fontSize: 13),
                              ),
                              onPressed: () {
                                Navigator.of(context).pushNamed(
                                  Routes.orderTracking,
                                  arguments: order.id,
                                );
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(bool isActiveTab) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: WashNowTheme.primaryBlue.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.local_laundry_service_outlined,
                size: 54,
                color: WashNowTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isActiveTab ? 'No active orders' : 'No orders yet',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              isActiveTab
                  ? 'You do not have any orders in progress right now.'
                  : 'Start by booking a pickup or drop-off for DC Laundry.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Book a Pickup'),
              onPressed: () {
                final draft = context.read<OrderDraftProvider>();
                draft.reset();
                final services = context.read<ServicesProvider>().activeServices;
                if (services.isNotEmpty) {
                  draft.setService(services.first);
                }
                Navigator.of(context).pushNamed(Routes.selectService);
              },
            ),
          ],
        ),
      ),
    );
  }
}
