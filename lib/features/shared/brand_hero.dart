import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Full-bleed navy-to-cobalt hero with the DC Ripple motif: concentric rings
/// and soft aqua bubbles. The motif is painted once (no looping animation), so
/// it is safe with reduced motion enabled.
class BrandHero extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;

  const BrandHero({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.xl,
      AppSpacing.xl,
      AppSpacing.xl,
      AppSpacing.xxl,
    ),
    this.borderRadius = const BorderRadius.only(
      bottomLeft: Radius.circular(AppRadius.card),
      bottomRight: Radius.circular(AppRadius.card),
    ),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppGradients.brand),
        child: Stack(
          children: [
            const Positioned.fill(
              child: IgnorePointer(
                child: ClipRect(
                  child: CustomPaint(painter: _RippleMotifPainter()),
                ),
              ),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

class _RippleMotifPainter extends CustomPainter {
  const _RippleMotifPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = Colors.white.withAlpha(26)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final bubblePaint = Paint()
      ..color = AppColors.aqua.withAlpha(38)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width * 0.86, size.height * 0.3);
    for (final radius in [24.0, 46.0, 68.0]) {
      canvas.drawCircle(center, radius, ringPaint);
    }

    canvas
      ..drawCircle(
        Offset(size.width * 0.13, size.height * 0.24),
        4.5,
        bubblePaint,
      )
      ..drawCircle(
        Offset(size.width * 0.24, size.height * 0.68),
        3,
        bubblePaint,
      )
      ..drawCircle(
        Offset(size.width * 0.9, size.height * 0.82),
        5,
        bubblePaint,
      );
  }

  @override
  bool shouldRepaint(covariant _RippleMotifPainter oldDelegate) => false;
}
