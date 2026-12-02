import 'package:flutter/material.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import 'primary_button.dart';
import 'ticket_divider.dart';

class MockGCashSheet extends StatelessWidget {
  final double amount;
  final String orderNo;

  const MockGCashSheet({
    super.key,
    required this.amount,
    required this.orderNo,
  });

  static Future<bool?> show(
    BuildContext context, {
    required double amount,
    required String orderNo,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MockGCashSheet(amount: amount, orderNo: orderNo),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.sheetTop,
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.xl,
        right: AppSpacing.xl,
        top: AppSpacing.base,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.gcashBlue,
                  borderRadius: AppRadius.controlAll,
                ),
                child: const Center(
                  child: Text(
                    'G',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mock GCash Checkout',
                      style: AppTextStyles.titleMedium,
                    ),
                    Text(
                      'Test payment gateway',
                      style: AppTextStyles.label,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacing.xxl),
          Container(
            padding: AppSpacing.card,
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              borderRadius: AppRadius.controlAll,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Merchant', style: AppTextStyles.caption),
                    Text('DC Laundry (Tulunan)', style: AppTextStyles.bodyMedium),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Order no.', style: AppTextStyles.caption),
                    Text(orderNo, style: AppTextStyles.bodyMedium),
                  ],
                ),
                const LaundryTicketDivider(verticalPadding: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Amount to pay', style: AppTextStyles.bodyMedium),
                    Text(
                      Formatters.peso(amount),
                      style: AppTextStyles.figureLarge.copyWith(
                        color: AppColors.gcashBlue,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          const Text(
            'Simulated sandbox checkout. No real funds will be charged.',
            style: AppTextStyles.label,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: 'Pay ${Formatters.peso(amount)}',
            backgroundColor: AppColors.gcashBlue,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: AppSpacing.sm),
          SecondaryButton(
            label: 'Cancel Payment',
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}
