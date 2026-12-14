import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/motion.dart';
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
                  const _AnimatedSuccessCheckmark(),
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
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.sm,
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
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.xs,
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
                      Navigator.of(
                        context,
                      ).pushNamedAndRemoveUntil(Routes.home, (route) => false);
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

class _AnimatedSuccessCheckmark extends StatelessWidget {
  const _AnimatedSuccessCheckmark();

  @override
  Widget build(BuildContext context) {
    final reduceMotion = AppMotion.reduceMotion(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: reduceMotion ? 1 : 0, end: 1),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 380),
      curve: AppMotion.curve,
      builder: (context, progress, _) => CustomPaint(
        key: const ValueKey('order-success-mark'),
        size: const Size.square(132),
        painter: _SuccessCheckmarkPainter(progress: progress),
      ),
    );
  }
}

class _SuccessCheckmarkPainter extends CustomPainter {
  final double progress;

  const _SuccessCheckmarkPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    _paintRipple(canvas, center, progress: progress, delay: 0);
    _paintRipple(canvas, center, progress: progress, delay: 0.22);

    canvas.drawCircle(center, 34, Paint()..color = AppColors.success);

    final checkPath = Path()
      ..moveTo(center.dx - 14, center.dy + 1)
      ..lineTo(center.dx - 4, center.dy + 11)
      ..lineTo(center.dx + 16, center.dy - 12);
    final checkMetric = checkPath.computeMetrics().first;
    final visibleCheck = checkMetric.extractPath(
      0,
      checkMetric.length * progress.clamp(0, 1),
    );
    canvas.drawPath(
      visibleCheck,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _paintRipple(
    Canvas canvas,
    Offset center, {
    required double progress,
    required double delay,
  }) {
    final ringProgress = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
    final radius = 39 + (24 * ringProgress);
    final alpha = (48 * (1 - ringProgress)).round();
    if (alpha == 0) return;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.success.withAlpha(alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _SuccessCheckmarkPainter oldDelegate) =>
      oldDelegate.progress != progress;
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
