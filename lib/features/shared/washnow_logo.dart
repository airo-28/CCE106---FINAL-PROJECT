import 'package:flutter/material.dart';
import '../../core/theme.dart';

/// Displays the DC Laundry / WashNow logo (`assets/branding/logo.png`)
/// with a rounded badge container and graceful fallback if missing.
class WashNowLogo extends StatelessWidget {
  final double size;
  final double padding;
  final String assetPath;
  final String? heroTag;
  final double borderRadius;

  const WashNowLogo({
    super.key,
    this.size = 64,
    this.padding = 6,
    this.assetPath = 'assets/branding/logo.png',
    this.heroTag,
    this.borderRadius = AppRadius.card,
  });

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => Center(
          child: Icon(
            Icons.local_laundry_service_rounded,
            size: (size - padding * 2) * 0.65,
            color: AppColors.cobalt,
          ),
        ),
      ),
    );

    if (heroTag == null) return badge;
    return Hero(tag: heroTag!, child: badge);
  }
}
