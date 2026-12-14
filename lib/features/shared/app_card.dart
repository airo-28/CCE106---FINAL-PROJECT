import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Standard WashNow card with a soft tinted shadow and optional selection.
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
    final resolvedBorder =
        borderColor ?? (selected ? AppColors.cobalt : AppColors.border);
    final resolvedBg =
        backgroundColor ?? (selected ? AppColors.aquaTint : AppColors.surface);

    return Card(
      margin: margin,
      elevation: 1,
      color: resolvedBg,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shadowColor: AppShadows.tint,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardAll,
        side: BorderSide(
          color:
              borderColor ??
              (selected ? resolvedBorder : const Color(0xFFEAF1F6)),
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
