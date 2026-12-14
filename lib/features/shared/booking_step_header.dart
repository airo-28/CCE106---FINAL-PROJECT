import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Shared three-step progress bar for the customer booking flow.
class BookingStepHeader extends StatelessWidget {
  final int currentStep;

  const BookingStepHeader({super.key, required this.currentStep});

  static const _stageNames = ['Service', 'Pickup', 'Payment'];
  static const _stageTitles = [
    'Select service',
    'Pickup & delivery',
    'Checkout & payment',
  ];

  @override
  Widget build(BuildContext context) {
    final step = currentStep.clamp(1, _stageNames.length).toInt();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Step $step of 3', style: AppTextStyles.label),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  _stageTitles[step - 1],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            label: 'Booking progress, step $step of 3',
            child: Row(
              children: List.generate(_stageNames.length, (index) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index == _stageNames.length - 1
                          ? 0
                          : AppSpacing.sm,
                    ),
                    child: Container(
                      key: ValueKey('booking-progress-step-${index + 1}'),
                      height: AppSpacing.xs,
                      decoration: BoxDecoration(
                        color: index < step
                            ? AppColors.cobalt
                            : AppColors.border,
                        borderRadius: AppRadius.tagAll,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: List.generate(_stageNames.length, (index) {
              final isCurrent = index == step - 1;
              return Expanded(
                child: Text(
                  _stageNames[index],
                  textAlign: index == 0
                      ? TextAlign.left
                      : index == _stageNames.length - 1
                      ? TextAlign.right
                      : TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(
                    color: isCurrent ? AppColors.cobalt : AppColors.textMuted,
                    fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
