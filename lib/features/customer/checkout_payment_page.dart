import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/motion.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_draft_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/services_provider.dart';
import '../shared/mock_gcash_sheet.dart';
import '../shared/shared.dart';

class CheckoutPaymentPage extends StatefulWidget {
  const CheckoutPaymentPage({super.key});

  @override
  State<CheckoutPaymentPage> createState() => _CheckoutPaymentPageState();
}

class _CheckoutPaymentPageState extends State<CheckoutPaymentPage> {
  bool _isSubmitting = false;

  Future<void> _handlePlaceOrder() async {
    if (_isSubmitting) return;
    final draft = context.read<OrderDraftProvider>();
    final user = context.read<AuthProvider>().currentUser;
    final ordersProv = context.read<OrdersProvider>();

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to place an order')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final orderNo = await ordersProv.nextOrderNumber();
      if (!mounted) return;

      bool isPaid = false;
      if (draft.paymentMethod == PaymentMethod.gcash) {
        final paidSuccess = await MockGCashSheet.show(
          context,
          amount: draft.total,
          orderNo: orderNo,
        );

        if (paidSuccess != true) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'GCash payment was cancelled. Order has not been placed.',
              ),
              backgroundColor: AppColors.warning,
            ),
          );
          return;
        }
        isPaid = true;
      }

      final order = draft.buildOrder(
        orderNo: orderNo,
        user: user,
        isPaid: isPaid,
      );

      final created = await ordersProv.placeOrder(order);
      draft.reset();

      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        Routes.orderConfirmation,
        (route) => route.settings.name == Routes.home || route.isFirst,
        arguments: created.id,
      );
    } catch (e) {
      if (!mounted) return;
      final isPermissionDenied = e.toString().contains('permission-denied');
      if (isPermissionDenied) {
        try {
          final servicesProv = context.read<ServicesProvider>();
          await servicesProv.refresh();
          final selectedId = draft.selectedService?.id;
          if (selectedId != null) {
            final updated = servicesProv.services
                .where((s) => s.id == selectedId)
                .firstOrNull;
            if (updated != null) {
              draft.setService(updated);
            }
          }
        } catch (_) {}
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isPermissionDenied
                ? 'Prices changed, please review and try again'
                : 'Failed to place order: $e',
          ),
          backgroundColor: AppColors.error,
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
      appBar: const WashNowAppBar(title: 'Checkout & Payment'),
      body: SafeArea(
        child: Column(
          children: [
            const BookingStepHeader(currentStep: 3),
            Expanded(
              child: SingleChildScrollView(
                padding: AppSpacing.page,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Order Summary Card
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.aquaTint,
                                  borderRadius: AppRadius.tagAll,
                                ),
                                child: const Icon(
                                  Icons.receipt_long_outlined,
                                  size: 20,
                                  color: AppColors.cobalt,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              const Text(
                                'Order receipt',
                                style: AppTextStyles.titleMedium,
                              ),
                            ],
                          ),
                          const LaundryTicketDivider(),
                          _SummaryRow(
                            label:
                                draft.selectedService?.name ??
                                'Laundry Service',
                            value:
                                '${Formatters.peso(draft.selectedService?.rate ?? 0)} / ${draft.selectedService?.unitLabel ?? "kg"}',
                            emphasizeLabel: true,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _SummaryRow(
                            label: 'Estimated Quantity',
                            value:
                                '${draft.estimatedQuantity.toStringAsFixed(1)} ${draft.selectedService?.unitLabel ?? "kg"}',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _SummaryRow(
                            label: 'Subtotal',
                            value: Formatters.peso(draft.subtotal),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _SummaryRow(
                            label:
                                'Delivery Fee (${draft.returnMethod == ReturnMethod.delivery ? "Standard" : "Self-Pickup"})',
                            value: Formatters.peso(draft.deliveryFee),
                          ),
                          const LaundryTicketDivider(),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppSpacing.md,
                            runSpacing: AppSpacing.xs,
                            children: [
                              const Text(
                                'Estimated Total',
                                style: AppTextStyles.titleMedium,
                              ),
                              Text(
                                Formatters.peso(draft.total),
                                style: AppTextStyles.figureLarge.copyWith(
                                  color: AppColors.cobalt,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),

                    // Schedule & Fulfillment Card
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Schedule & Fulfillment',
                            style: AppTextStyles.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _RecapRow(
                            icon: Icons.event_outlined,
                            text: draft.scheduledAt != null
                                ? Formatters.dateTime(draft.scheduledAt!)
                                : 'Not set',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _RecapRow(
                            icon: Icons.swap_horiz,
                            text:
                                'Pickup: ${draft.pickupMethod == PickupMethod.homePickup ? "Home Pickup" : "Drop-off at Shop"} • Return: ${draft.returnMethod == ReturnMethod.delivery ? "Delivery" : "Shop Pickup"}',
                          ),
                          if (draft.needsAddress &&
                              draft.selectedAddress != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            _RecapRow(
                              icon: Icons.location_on_outlined,
                              text: draft.selectedAddress!.displayFull,
                            ),
                          ],
                          if (draft.specialInstructions.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.sm),
                            _RecapRow(
                              icon: Icons.notes_outlined,
                              text: 'Note: ${draft.specialInstructions}',
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    const SectionHeader(title: 'Payment Method'),
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      padding: EdgeInsets.zero,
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
                              style: AppTextStyles.bodyMedium,
                            ),
                            subtitle: const Text(
                              'Pay instantly via Mock GCash checkout',
                              style: AppTextStyles.label,
                            ),
                            secondary: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.gcashBlue,
                                borderRadius: AppRadius.tagAll,
                              ),
                              child: const Text(
                                'GCash',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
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
                              style: AppTextStyles.bodyMedium,
                            ),
                            subtitle: const Text(
                              'Pay cash upon laundry handoff',
                              style: AppTextStyles.label,
                            ),
                            secondary: const Icon(
                              Icons.payments_outlined,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),

                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      backgroundColor: AppColors.warningSurface,
                      borderColor: AppColors.warning.withAlpha(80),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 20,
                            color: AppColors.warning,
                          ),
                          SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              'Final amount is confirmed after your laundry is weighed.',
                              style: AppTextStyles.caption,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Place Order Bar
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Estimated total',
                            style: AppTextStyles.label,
                          ),
                          CountUpNumber(
                            value: draft.total,
                            builder: Formatters.peso,
                            style: AppTextStyles.figureLarge.copyWith(
                              color: AppColors.cobalt,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    PrimaryButton(
                      label: draft.paymentMethod == PaymentMethod.gcash
                          ? 'Pay with GCash'
                          : 'Place Order',
                      isFullWidth: false,
                      isLoading: _isSubmitting,
                      onPressed: _handlePlaceOrder,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasizeLabel;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasizeLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: emphasizeLabel
                ? AppTextStyles.bodyMedium
                : AppTextStyles.caption,
          ),
        ),
        Text(value, style: AppTextStyles.figure.copyWith(fontSize: 14)),
      ],
    );
  }
}

class _RecapRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _RecapRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.textMuted),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(text, style: AppTextStyles.caption)),
      ],
    );
  }
}
