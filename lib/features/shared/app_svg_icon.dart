import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';

/// Renders a unified-stroke custom SVG icon from `assets/icons/`.
class AppSvgIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;

  const AppSvgIcon(
    this.name, {
    super.key,
    this.size = 20,
    this.color,
  });

  static String forService(String iconKey) {
    switch (iconKey) {
      case 'iron':
        return 'wash_iron';
      case 'dry_cleaning':
        return 'dry_clean';
      case 'local_laundry_service':
      default:
        return 'wash_fold';
    }
  }

  static String forStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.orderPlaced:
        return 'status_placed';
      case OrderStatus.pickedUp:
        return 'status_picked_up';
      case OrderStatus.washing:
        return 'status_washing';
      case OrderStatus.readyForDelivery:
        return 'status_ready';
      case OrderStatus.completed:
        return 'status_completed';
    }
  }

  static String forInventoryCategory(InventoryCategory category) {
    switch (category) {
      case InventoryCategory.detergent:
        return 'inv_detergent';
      case InventoryCategory.fabricConditioner:
        return 'inv_conditioner';
      case InventoryCategory.fragrance:
        return 'inv_fragrance';
      case InventoryCategory.bleachStain:
        return 'inv_bleach';
      case InventoryCategory.packaging:
        return 'inv_packaging';
      case InventoryCategory.other:
        return 'inv_other';
    }
  }

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color ?? AppColors.textSecondary;
    return SvgPicture.asset(
      'assets/icons/$name.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(resolvedColor, BlendMode.srcIn),
    );
  }
}
