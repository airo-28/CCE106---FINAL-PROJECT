import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Shared 3-step progress banner for the customer booking flow.
class BookingStepHeader extends StatelessWidget {
  final int currentStep;

  const BookingStepHeader({super.key, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: _StepNode(
              step: 1,
              label: 'Service',
              currentStep: currentStep,
            ),
          ),
          Expanded(child: _StepConnector(done: currentStep > 1)),
          Expanded(
            flex: 3,
            child: _StepNode(
              step: 2,
              label: 'Schedule',
              currentStep: currentStep,
            ),
          ),
          Expanded(child: _StepConnector(done: currentStep > 2)),
          Expanded(
            flex: 3,
            child: _StepNode(
              step: 3,
              label: 'Payment',
              currentStep: currentStep,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepNode extends StatelessWidget {
  final int step;
  final String label;
  final int currentStep;

  const _StepNode({
    required this.step,
    required this.label,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = step < currentStep;
    final isActive = step == currentStep;
    final highlighted = isDone || isActive;

    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: highlighted ? AppColors.cobalt : AppColors.surfaceRaised,
            shape: BoxShape.circle,
            border: Border.all(
              color: highlighted ? AppColors.cobalt : AppColors.border,
            ),
          ),
          child: Center(
            child: isDone
                ? const Icon(Icons.check, size: 14, color: Colors.white)
                : Text(
                    '$step',
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isActive ? Colors.white : AppColors.textMuted,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              color: highlighted ? AppColors.navy : AppColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _StepConnector extends StatelessWidget {
  final bool done;

  const _StepConnector({required this.done});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      color: done ? AppColors.cobalt : AppColors.border,
    );
  }
}
