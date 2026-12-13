import 'package:flutter/material.dart';
import '../../core/motion.dart';
import '../../core/theme.dart';
import 'app_svg_icon.dart';
import 'primary_button.dart';

/// Clean empty or error state with optional primary action.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String? svgIcon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isError;

  const EmptyState({
    super.key,
    required this.icon,
    this.svgIcon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isError ? AppColors.error : AppColors.cobalt;
    final bg = isError ? AppColors.errorSurface : AppColors.cobaltTint;

    final content = Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: AppRadius.cardAll,
                  border: Border.all(color: accent.withAlpha(40)),
                ),
                child: svgIcon != null
                    ? Center(
                        child: AppSvgIcon(svgIcon!, size: 32, color: accent),
                      )
                    : Icon(icon, size: 32, color: accent),
              ),
              const SizedBox(height: AppSpacing.base),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  isFullWidth: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (AppMotion.reduceMotion(context)) return content;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: AppMotion.normal,
      curve: AppMotion.curve,
      builder: (_, val, child) => Opacity(
        opacity: val,
        child: Transform.translate(
          offset: Offset(0, (1 - val) * 8),
          child: child,
        ),
      ),
      child: content,
    );
  }
}
