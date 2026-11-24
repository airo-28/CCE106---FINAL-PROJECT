import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_draft_provider.dart';
import '../../providers/orders_provider.dart';
import '../shared/mock_gcash_sheet.dart';
import '../shared/washnow_app_bar.dart';

class CheckoutPaymentPage extends StatefulWidget {
  const CheckoutPaymentPage({super.key});

  @override
  State<CheckoutPaymentPage> createState() => _CheckoutPaymentPageState();
}

class _CheckoutPaymentPageState extends State<CheckoutPaymentPage> {
  bool _isSubmitting = false;

  Future<void> _handlePlaceOrder() async {
    final draft = context.read<OrderDraftProvider>();
    final user = context.read<AuthProvider>().currentUser;
    final ordersProv = context.read<OrdersProvider>();

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to place an order')),
      );
      return;
    }

    bool isPaid = false;

    // Handle Mock GCash Checkout
    if (draft.paymentMethod == PaymentMethod.gcash) {
      final orderNo = await ordersProv.nextOrderNumber();
      if (!mounted) return;

      final paidSuccess = await MockGCashSheet.show(
        context,
        amount: draft.total,
        orderNo: orderNo,
      );

      if (paidSuccess != true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('GCash payment was cancelled. Order has not been placed.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
      isPaid = true;
    }

    setState(() => _isSubmitting = true);

    try {
      final nextNo = await ordersProv.nextOrderNumber();
      final order = draft.buildOrder(
        orderNo: nextNo,
        user: user,
        isPaid: isPaid,
      );

      final created = await ordersProv.placeOrder(order);
      draft.reset();

      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        Routes.orderConfirmation,
        arguments: created.id,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to place order: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = context.watch<OrderDraftProvider>();

    return Scaffold(
      appBar: const WashNowAppBar(title: 'Checkout & Payment (3 of 3)'),
      body: SafeArea(
        child: Column(
          children: [
            // Stepper indicator banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              color: Colors.white,
              child: Row(
                children: [
                  _buildStepIndicator(1, 'Service', true),
                  _buildStepLine(true),
                  _buildStepIndicator(2, 'Schedule', true),
                  _buildStepLine(true),
                  _buildStepIndicator(3, 'Payment', true),
                ],
              ),
            ),
            const Divider(height: 1),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Order Summary Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Order Summary',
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
                                  draft.selectedService?.name ?? 'Laundry Service',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  '${Formatters.peso(draft.selectedService?.rate ?? 0)} / ${draft.selectedService?.unitLabel ?? "kg"}',
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Estimated Quantity',
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                                Text(
                                  '${draft.estimatedQuantity.toStringAsFixed(1)} ${draft.selectedService?.unitLabel ?? "kg"}',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Subtotal',
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                                Text(
                                  Formatters.peso(draft.subtotal),
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Delivery Fee (${draft.returnMethod == ReturnMethod.delivery ? "Standard" : "Self-Pickup"})',
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                                Text(
                                  Formatters.peso(draft.deliveryFee),
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Estimated Total',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  Formatters.peso(draft.total),
                                  style: const TextStyle(
                                    fontSize: 22,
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

                    // Schedule & Delivery Recap Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Schedule & Fulfillment',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(Icons.event, size: 20, color: Colors.grey),
                                const SizedBox(width: 8),
                                Text(
                                  draft.scheduledAt != null
                                      ? Formatters.dateTime(draft.scheduledAt!)
                                      : 'Not set',
                                  style: const TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.swap_horiz, size: 20, color: Colors.grey),
                                const SizedBox(width: 8),
                                Text(
                                  'Pickup: ${draft.pickupMethod == PickupMethod.homePickup ? "Home Pickup" : "Drop-off at Shop"} • Return: ${draft.returnMethod == ReturnMethod.delivery ? "Delivery" : "Shop Pickup"}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                            if (draft.needsAddress && draft.selectedAddress != null) ...[
                              const SizedBox(height: 8),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.location_on, size: 20, color: Colors.grey),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      draft.selectedAddress!.displayFull,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (draft.specialInstructions.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.notes, size: 20, color: Colors.grey),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Note: ${draft.specialInstructions}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontStyle: FontStyle.italic,
                                      ),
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

                    // Payment Method Section
                    const Text(
                      'Payment Method',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Column(
                        children: [
                          RadioListTile<PaymentMethod>(
                            value: PaymentMethod.gcash,
                            groupValue: draft.paymentMethod,
                            onChanged: (val) {
                              if (val != null) draft.setPaymentMethod(val);
                            },
                            title: const Text(
                              'GCash (E-Wallet)',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: const Text('Pay instantly via Mock GCash checkout'),
                            secondary: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF005CEE),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'GCash',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                          const Divider(height: 1),
                          RadioListTile<PaymentMethod>(
                            value: PaymentMethod.cash,
                            groupValue: draft.paymentMethod,
                            onChanged: (val) {
                              if (val != null) draft.setPaymentMethod(val);
                            },
                            title: const Text(
                              'Cash on Pickup / Delivery',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: const Text('Pay cash upon laundry handoff'),
                            secondary: const Icon(Icons.payments_outlined),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Note on weighing
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber.shade300),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.amber.shade900),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Final amount is confirmed after your laundry is weighed.',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Place Order Action Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(15),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _handlePlaceOrder,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            draft.paymentMethod == PaymentMethod.gcash
                                ? 'Proceed to GCash (${Formatters.peso(draft.total)})'
                                : 'Place Order (${Formatters.peso(draft.total)})',
                            style: const TextStyle(fontSize: 16),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator(int step, String label, bool active) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor:
              active ? WashNowTheme.primaryBlue : Colors.grey.shade300,
          child: Text(
            '$step',
            style: TextStyle(
              fontSize: 12,
              color: active ? Colors.white : Colors.grey.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            color: active ? WashNowTheme.primaryBlue : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(bool done) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        color: done ? WashNowTheme.primaryBlue : Colors.grey.shade300,
      ),
    );
  }
}
