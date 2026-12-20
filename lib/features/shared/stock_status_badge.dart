import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/services/inventory_rules.dart';

/// Compact stock level badge used by admin inventory and dashboard cards.
class StockStatusBadge extends StatelessWidget {
  final StockStatus status;
  final bool showIcon;

  const StockStatusBadge({
    super.key,
    required this.status,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, IconData icon) = switch (status) {
      StockStatus.ok => (
        AppColors.successSurface,
        AppColors.success,
        Icons.check_circle_outline,
      ),
      StockStatus.low => (
        AppColors.warningSurface,
        AppColors.warning,
        Icons.warning_amber_rounded,
      ),
      StockStatus.out => (
        AppColors.errorSurface,
        AppColors.error,
        Icons.error_outline,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.tagAll,
        border: Border.all(color: fg.withAlpha(70)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            status.label,
            style: AppTextStyles.label.copyWith(
              fontSize: 11,
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
