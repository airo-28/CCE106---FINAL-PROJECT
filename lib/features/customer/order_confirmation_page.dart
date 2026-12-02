import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../providers/orders_provider.dart';
import '../shared/shared.dart';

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
            return const SkeletonCardList(itemCount: 2);
          }

          if (snapshot.hasError) {
            return const EmptyState(
              isError: true,
              icon: Icons.error_outline,
              title: 'Unable to load order',
              message: 'Please check your order history.',
            );
          }

          final order = snapshot.data;
          if (order == null) {
            return const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Order not found',
              message: 'We could not find details for this order.',
            );
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 132,
                    height: 132,
                    child: Lottie.asset(
                      'assets/lottie/success.json',
                      repeat: false,
                      errorBuilder: (_, _, _) => Container(
                        decoration: const BoxDecoration(
                          color: AppColors.successSurface,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          size: 88,
                          color: AppColors.success,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  Text(
                    'Order Placed Successfully',
                    style: AppTextStyles.titleLarge.copyWith(
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Order ${order.orderNo}',
                    style: AppTextStyles.figure.copyWith(
                      color: AppColors.cobalt,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'We have received your laundry order for DC Laundry Tulunan.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption,
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Order Status',
                              style: AppTextStyles.bodyMedium,
                            ),
                            StatusChip(status: order.status),
                          ],
                        ),
                        const LaundryTicketDivider(),
                        _DetailRow(label: 'Service', value: order.serviceName),
                        _DetailRow(
                          label: 'Estimated Quantity',
                          value:
                              '${order.estimatedQuantity.toStringAsFixed(1)} ${order.serviceUnit}',
                        ),
                        _DetailRow(
                          label: 'Pickup / Drop-off',
                          value: order.pickupMethod == PickupMethod.homePickup
                              ? 'Home Pickup'
                              : 'Drop-off at Shop',
                        ),
                        _DetailRow(
                          label: 'Return Method',
                          value: order.returnMethod == ReturnMethod.delivery
                              ? 'Delivery (+${Formatters.peso(order.deliveryFee)})'
                              : 'Pickup at Shop',
                        ),
                        _DetailRow(
                          label: 'Scheduled Date',
                          value: Formatters.dateTime(order.scheduledAt),
                        ),
                        if (order.address != null)
                          _DetailRow(
                            label: 'Address',
                            value: order.address!.displayShort,
                          ),
                        _DetailRow(
                          label: 'Payment',
                          value:
                              '${order.paymentMethod == PaymentMethod.gcash ? "GCash" : "Cash"} • ${order.isPaid ? "Paid" : "Unpaid"}',
                        ),
                        const LaundryTicketDivider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Amount',
                              style: AppTextStyles.titleMedium,
                            ),
                            Text(
                              Formatters.peso(order.total),
                              style: AppTextStyles.figureLarge.copyWith(
                                color: AppColors.cobalt,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  PrimaryButton(
                    label: 'Track Order',
                    icon: Icons.track_changes,
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed(
                        Routes.orderTracking,
                        arguments: order.id,
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SecondaryButton(
                    label: 'Back to Home',
                    onPressed: () {
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        Routes.home,
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTextStyles.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
