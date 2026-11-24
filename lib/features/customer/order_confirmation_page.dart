import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../providers/orders_provider.dart';
import '../shared/status_chip.dart';
import '../shared/washnow_app_bar.dart';

class OrderConfirmationPage extends StatelessWidget {
  final String orderId;

  const OrderConfirmationPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final ordersProv = context.watch<OrdersProvider>();

    return Scaffold(
      appBar: const WashNowAppBar(title: 'Order Confirmation'),
      body: FutureBuilder<LaundryOrder?>(
        future: ordersProv.getOrder(orderId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final order = snapshot.data;
          if (order == null) {
            return const Center(child: Text('Order details not found'));
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Lottie success animation with fallback
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: Lottie.asset(
                      'assets/lottie/success.json',
                      repeat: false,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          decoration: const BoxDecoration(
                            color: Color(0xFFE8F5E9),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_circle_rounded,
                            size: 100,
                            color: Color(0xFF4CAF50),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Order Placed Successfully!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Order ${order.orderNo}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: WashNowTheme.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'We have received your laundry order for DC Laundry Tulunan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),

                  // Order Details Card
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
                                'Order Status',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              StatusChip(status: order.status),
                            ],
                          ),
                          const Divider(height: 20),
                          _buildDetailRow('Service', order.serviceName),
                          _buildDetailRow(
                            'Estimated Quantity',
                            '${order.estimatedQuantity.toStringAsFixed(1)} ${order.serviceUnit}',
                          ),
                          _buildDetailRow(
                            'Pickup / Drop-off',
                            order.pickupMethod == PickupMethod.homePickup
                                ? 'Home Pickup'
                                : 'Drop-off at Shop',
                          ),
                          _buildDetailRow(
                            'Return Method',
                            order.returnMethod == ReturnMethod.delivery
                                ? 'Delivery (+${Formatters.peso(order.deliveryFee)})'
                                : 'Pickup at Shop',
                          ),
                          _buildDetailRow(
                            'Scheduled Date & Time',
                            Formatters.dateTime(order.scheduledAt),
                          ),
                          if (order.address != null)
                            _buildDetailRow(
                              'Address',
                              order.address!.displayShort,
                            ),
                          _buildDetailRow(
                            'Payment',
                            '${order.paymentMethod == PaymentMethod.gcash ? "GCash" : "Cash"} • ${order.isPaid ? "Paid" : "Unpaid"}',
                          ),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Amount',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                Formatters.peso(order.total),
                                style: const TextStyle(
                                  fontSize: 18,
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
                  const SizedBox(height: 32),

                  // Action Buttons: Track Order & Back to Home
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.track_changes),
                      label: const Text('Track Order'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        Navigator.of(context).pushReplacementNamed(
                          Routes.orderTracking,
                          arguments: order.id,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          Routes.home,
                          (route) => false,
                        );
                      },
                      child: const Text('Back to Home'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
        ],
      ),
    );
  }
}
