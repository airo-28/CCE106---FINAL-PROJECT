import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/services/inventory_rules.dart';

/// Visual stock level bar for inventory cards and item details.
///
/// The fill is measured against twice the reorder level, so a full bar means
/// comfortably stocked and halfway means at the reorder threshold. A small
/// tick marks the reorder level when one is set.
class StockLevelBar extends StatelessWidget {
  final double currentStock;
  final double reorderLevel;
  final StockStatus status;
  final double height;
  final String? semanticsLabel;

  const StockLevelBar({
    super.key,
    required this.currentStock,
    required this.reorderLevel,
    required this.status,
    this.height = 8,
    this.semanticsLabel,
  });

  Color get _accent {
    switch (status) {
      case StockStatus.ok:
        return AppColors.success;
      case StockStatus.low:
        return AppColors.warning;
      case StockStatus.out:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accent;
    final double fill;
    if (status == StockStatus.out || currentStock <= 0) {
      fill = 0;
    } else {
      final reference = reorderLevel > 0 ? reorderLevel * 2 : currentStock;
      final raw = reference > 0 ? currentStock / reference : 0.0;
      fill = raw.clamp(0.0, 1.0);
    }
    final showThreshold = reorderLevel > 0;

    return Semantics(
      label: semanticsLabel,
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: status == StockStatus.out
                        ? AppColors.errorSurface
                        : AppColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(height / 2),
                    border: status == StockStatus.out
                        ? Border.all(color: AppColors.error.withAlpha(70))
                        : null,
                  ),
                ),
                if (fill > 0)
                  FractionallySizedBox(
                    widthFactor: fill,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: status == StockStatus.ok
                              ? const [
                                  AppColors.statusCompleted,
                                  AppColors.success,
                                ]
                              : [accent.withAlpha(185), accent],
                        ),
                        borderRadius: BorderRadius.circular(height / 2),
                      ),
                    ),
                  ),
                if (showThreshold && width.isFinite)
                  Positioned(
                    left: (width * 0.5 - 1).clamp(0.0, width),
                    top: -2,
                    bottom: -2,
                    child: Container(
                      width: 2,
                      decoration: BoxDecoration(
                        color: AppColors.navy.withAlpha(130),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
