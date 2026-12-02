import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/models/laundry_order.dart';

/// Compact status badge using semantic colors and an 8px tag radius.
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

  @override
  Widget build(BuildContext context) {
    final color = getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(22),
        borderRadius: AppRadius.tagAll,
        border: Border.all(color: color.withAlpha(70)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: AppTextStyles.label.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
