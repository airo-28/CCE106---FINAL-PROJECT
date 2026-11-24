import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/models/laundry_order.dart';

class StatusChip extends StatelessWidget {
  final OrderStatus status;

  const StatusChip({super.key, required this.status});

  static Color getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.orderPlaced:
        return WashNowTheme.statusOrderPlaced;
      case OrderStatus.pickedUp:
        return WashNowTheme.statusPickedUp;
      case OrderStatus.washing:
        return WashNowTheme.statusWashing;
      case OrderStatus.readyForDelivery:
        return WashNowTheme.statusReadyForDelivery;
      case OrderStatus.completed:
        return WashNowTheme.statusCompleted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
