import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../data/models/laundry_order.dart';
import 'app_svg_icon.dart';

/// Compact status badge using accessible status colors and the shared tag radius.
class StatusChip extends StatelessWidget {
  final OrderStatus status;

  const StatusChip({super.key, required this.status});

  static Color getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.orderPlaced:
        return AppColors.statusOrderPlaced;
      case OrderStatus.pickedUp:
        return AppColors.statusPickedUp;
      case OrderStatus.washing:
        return AppColors.statusWashing;
      case OrderStatus.readyForDelivery:
        return AppColors.statusReadyForDelivery;
      case OrderStatus.completed:
        return AppColors.statusCompleted;
    }
  }

  static Color getStatusTextColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.orderPlaced:
        return AppColors.statusOrderPlacedText;
      case OrderStatus.pickedUp:
        return AppColors.statusPickedUpText;
      case OrderStatus.washing:
        return AppColors.statusWashingText;
      case OrderStatus.readyForDelivery:
        return AppColors.statusReadyForDeliveryText;
      case OrderStatus.completed:
        return AppColors.statusCompletedText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = getStatusColor(status);
    final duration = AppMotion.reduceMotion(context)
        ? Duration.zero
        : AppMotion.normal;
    return AnimatedContainer(
      duration: duration,
      curve: AppMotion.curve,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(22),
        borderRadius: AppRadius.tagAll,
        border: Border.all(color: color.withAlpha(70)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSvgIcon(AppSvgIcon.forStatus(status), size: 13, color: color),
            const SizedBox(width: 6),
            Text(
              status.label,
              style: AppTextStyles.label.copyWith(
                color: getStatusTextColor(status),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
