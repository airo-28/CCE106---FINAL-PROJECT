import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../providers/orders_provider.dart';
import '../shared/status_chip.dart';
import '../shared/washnow_app_bar.dart';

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
            return const Center(child: CircularProgressIndicator());
          }

          final order = snapshot.data;
          if (order == null) {
            return const Center(
              child: Text('Order not found or no tracking data available.'),
            );
          }

          final currentStepIndex = order.status.stepIndex;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order Header Card
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.orderNo,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: WashNowTheme.primaryBlue,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${order.serviceName} • ${order.effectiveQuantity.toStringAsFixed(1)} ${order.serviceUnit}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          StatusChip(status: order.status),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Stepper Section Card
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: Theme.of(context).colorScheme.copyWith(
                                primary: WashNowTheme.primaryBlue,
                              ),
                        ),
                        child: Stepper(
                          physics: const NeverScrollableScrollPhysics(),
                          currentStep: currentStepIndex,
                          controlsBuilder: (context, details) =>
                              const SizedBox.shrink(),
                          steps: OrderStatus.values.map((status) {
                            final stepIdx = status.stepIndex;
                            final isDone = stepIdx < currentStepIndex;
                            final isCurrent = stepIdx == currentStepIndex;
                            final timestamp = order.statusHistory[status];

                            StepState state = StepState.indexed;
                            if (isDone || (status == OrderStatus.completed && isCurrent)) {
                              state = StepState.complete;
                            } else if (isCurrent) {
                              state = StepState.editing;
                            }

                            return Step(
                              title: Text(
                                status.label,
                                style: TextStyle(
                                  fontWeight: isCurrent
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: isCurrent
                                      ? WashNowTheme.primaryBlue
                                      : (isDone ? Colors.black87 : Colors.grey),
                                ),
                              ),
                              subtitle: timestamp != null
                                  ? Text(
                                      Formatters.dateTime(timestamp),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isCurrent
                                            ? WashNowTheme.primaryBlue
                                            : Colors.grey,
                                      ),
                                    )
                                  : Text(
                                      isCurrent
                                          ? 'In progress...'
                                          : 'Pending step',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                      ),
                                    ),
                              isActive: stepIdx <= currentStepIndex,
                              state: state,
                              content: const SizedBox.shrink(),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Order Details Recap Card
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Order Information',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Divider(height: 20),
                          _buildInfoRow(
                            Icons.calendar_today_outlined,
                            'Scheduled Date',
                            Formatters.dateTime(order.scheduledAt),
                          ),
                          _buildInfoRow(
                            Icons.swap_horiz,
                            'Fulfillment',
                            'Pickup: ${order.pickupMethod == PickupMethod.homePickup ? "Home Pickup" : "Shop Drop-off"} \nReturn: ${order.returnMethod == ReturnMethod.delivery ? "Delivery" : "Shop Pickup"}',
                          ),
                          if (order.address != null)
                            _buildInfoRow(
                              Icons.location_on_outlined,
                              'Address',
                              order.address!.displayFull,
                            ),
                          _buildInfoRow(
                            Icons.payment_outlined,
                            'Payment Method',
                            '${order.paymentMethod == PaymentMethod.gcash ? "GCash" : "Cash"} (${order.isPaid ? "Paid" : "Unpaid"})',
                          ),
                          _buildInfoRow(
                            Icons.scale_outlined,
                            'Quantity',
                            '${order.effectiveQuantity.toStringAsFixed(1)} ${order.serviceUnit} (${order.isEstimated ? "Estimated" : "Final Weighed"})',
                          ),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                order.isEstimated ? 'Estimated Total' : 'Final Total',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                Formatters.peso(order.total),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: WashNowTheme.primaryBlue,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
