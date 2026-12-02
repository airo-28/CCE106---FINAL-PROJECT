import 'package:flutter/material.dart';
import '../../core/theme.dart';

/// Standard WashNow card with consistent 16px radius, 1px hairline border,
/// and optional tap or selected styling.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool selected;

  const AppCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.card,
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedBorder = borderColor ??
        (selected ? AppColors.cobalt : AppColors.border);
    final resolvedBg = backgroundColor ??
        (selected ? AppColors.cobaltTint : AppColors.surface);

    return Card(
      margin: margin,
      elevation: 0,
      color: resolvedBg,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardAll,
        side: BorderSide(
          color: resolvedBorder,
          width: selected ? 1.5 : 1.0,
        ),
      ),
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              onTap: onTap,
              borderRadius: AppRadius.cardAll,
              child: Padding(padding: padding, child: child),
            ),
    );
  }
}
