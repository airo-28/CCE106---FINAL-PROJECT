import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../data/services/business_rules.dart';
import '../../providers/admin_provider.dart';
import '../../providers/orders_provider.dart';
import '../shared/status_chip.dart';

class OrderDetailsPage extends StatefulWidget {
  final String orderId;

  const OrderDetailsPage({super.key, required this.orderId});

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  final _weightController = TextEditingController();
  bool _weightInitialized = false;

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveWeight(LaundryOrder order) async {
    final parsed = double.tryParse(_weightController.text);
    if (parsed == null || parsed <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid weight')),
      );
      return;
    }

    await context.read<AdminProvider>().updateOrderWeight(order.id, parsed);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Weight updated to ${parsed.toStringAsFixed(1)} ${order.serviceUnit}. Total recalculated: ${Formatters.peso(BusinessRules.total(order.serviceRate, parsed, order.returnMethod))}',
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _handleMoveStatus(LaundryOrder order) async {
    final next = order.status.next;
    if (next == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order is already Completed')),
      );
      return;
    }

    // Completing an unpaid order asks admin for confirmation first
    if (next == OrderStatus.completed && !order.isPaid) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange),
              SizedBox(width: 8),
              Text('Unpaid Order Notice'),
            ],
          ),
          content: Text(
            'This order (${order.orderNo}) has NOT been marked as paid (${Formatters.peso(order.total)} due). Do you still want to mark it as Completed?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Complete Anyway'),
            ),
          ],
        ),
      );

      if (confirm != true) return;
    }

    if (!mounted) return;

    try {
      await context.read<AdminProvider>().updateOrderStatus(order.id, next);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status updated to ${next.label}'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleMarkAsPaid(LaundryOrder order) async {
    await context.read<AdminProvider>().markOrderPaid(order.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Order marked as PAID'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ordersProv = context.watch<OrdersProvider>();

    return StreamBuilder<LaundryOrder?>(
      stream: ordersProv.watchOrder(widget.orderId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final order = snapshot.data;
        if (order == null) {
          return const Center(child: Text('Order not found'));
        }

        if (!_weightInitialized) {
          _weightController.text = order.effectiveQuantity.toStringAsFixed(1);
          _weightInitialized = true;
        }

        final nextStatus = order.status.next;

        return Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Card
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
                            Text(
                              order.orderNo,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: WashNowTheme.primaryBlue,
                              ),
                            ),
                            StatusChip(status: order.status),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.person, size: 18, color: Colors.grey),
                            const SizedBox(width: 8),
                            Text(
                              order.customerName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.phone, size: 18, color: Colors.grey),
                            const SizedBox(width: 8),
                            Text(
                              order.customerMobile,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                        if (order.address != null) ...[
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.location_on, size: 18, color: Colors.grey),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  order.address!.displayFull,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Order Details & Final Quantity Weighing Card
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Service & Weight Adjustment',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              order.serviceName,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${Formatters.peso(order.serviceRate)} / ${order.serviceUnit}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Weighed Quantity Field + Save
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _weightController,
                                keyboardType: const TextInputType.numberWithOptions(
                                    decimal: true),
                                decoration: InputDecoration(
                                  labelText: 'Final Weighed Quantity',
                                  suffixText: order.serviceUnit,
                                  prefixIcon: const Icon(Icons.scale),
                                ),
                                validator: (v) =>
                                    Validators.positiveNumber(v, 'Weight'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                              ),
                              onPressed: () => _handleSaveWeight(order),
                              child: const Text('Save Weight'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Subtotal (${order.effectiveQuantity.toStringAsFixed(1)} ${order.serviceUnit}):',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            Text(
                              Formatters.peso(order.subtotal),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Delivery Fee:',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            Text(
                              Formatters.peso(order.deliveryFee),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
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
                const SizedBox(height: 16),

                // Payment Status & Mark as Paid Action Card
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
                            const Text(
                              'Payment Status',
                              style: TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              order.isPaid
                                  ? 'PAID (${order.paymentMethod == PaymentMethod.gcash ? "GCash" : "Cash"})'
                                  : 'UNPAID (${order.paymentMethod == PaymentMethod.gcash ? "GCash" : "Cash"})',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: order.isPaid ? Colors.green : Colors.red,
                              ),
                            ),
                          ],
                        ),
                        if (!order.isPaid)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                            ),
                            icon: const Icon(Icons.check_circle_outline, size: 18),
                            label: const Text('Mark as Paid'),
                            onPressed: () => _handleMarkAsPaid(order),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Status Update Stepper & Single Button
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Update Order Status',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Orders can only advance forward one step at a time.',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 16),

                        // Stepper visual
                        Stepper(
                          physics: const NeverScrollableScrollPhysics(),
                          currentStep: order.status.stepIndex,
                          controlsBuilder: (context, details) =>
                              const SizedBox.shrink(),
                          steps: OrderStatus.values.map((s) {
                            final idx = s.stepIndex;
                            final isDone = idx < order.status.stepIndex;
                            final isCurrent = idx == order.status.stepIndex;
                            return Step(
                              title: Text(
                                s.label,
                                style: TextStyle(
                                  fontWeight: isCurrent
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isCurrent
                                      ? WashNowTheme.primaryBlue
                                      : (isDone ? Colors.black87 : Colors.grey),
                                ),
                              ),
                              subtitle: order.statusHistory[s] != null
                                  ? Text(
                                      Formatters.dateTime(
                                          order.statusHistory[s]!),
                                      style: const TextStyle(fontSize: 11),
                                    )
                                  : null,
                              isActive: idx <= order.status.stepIndex,
                              state: isDone
                                  ? StepState.complete
                                  : (isCurrent
                                      ? StepState.editing
                                      : StepState.indexed),
                              content: const SizedBox.shrink(),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),

                        // Single "Move to next status" button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              backgroundColor: nextStatus != null
                                  ? WashNowTheme.primaryBlue
                                  : Colors.grey,
                            ),
                            icon: const Icon(Icons.arrow_forward),
                            label: Text(
                              nextStatus != null
                                  ? 'Move to next status: "${nextStatus.label}"'
                                  : 'Order Completed (Final Status)',
                              style: const TextStyle(fontSize: 15),
                            ),
                            onPressed: nextStatus != null
                                ? () => _handleMoveStatus(order)
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }
}
