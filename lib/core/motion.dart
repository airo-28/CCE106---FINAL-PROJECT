import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Motion tokens and helpers for WashNow.
///
/// Every UI transition stays at or below 400ms (logo intro <= 1500ms) and
/// respects [MediaQuery.disableAnimationsOf].
class AppMotion {
  AppMotion._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 240);
  static const Duration slow = Duration(milliseconds: 350);
  static const Duration staggerStep = Duration(milliseconds: 40);
  static const Duration logoIntro = Duration(milliseconds: 1200);
  static const Curve curve = Curves.easeOutCubic;

  /// Returns true when the platform requests reduced motion.
  static bool reduceMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);
}

/// Subtle press-down scale feedback (0.97) that never blocks taps.
class PressFeedback extends StatefulWidget {
  final Widget child;
  final bool enabled;

  const PressFeedback({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  State<PressFeedback> createState() => _PressFeedbackState();
}

class _PressFeedbackState extends State<PressFeedback> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduce = AppMotion.reduceMotion(context) || !widget.enabled;
    return Listener(
      onPointerDown: reduce ? null : (_) => setState(() => _pressed = true),
      onPointerUp: reduce ? null : (_) => setState(() => _pressed = false),
      onPointerCancel: reduce ? null : (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: AppMotion.fast,
        curve: AppMotion.curve,
        child: widget.child,
      ),
    );
  }
}

/// Animates a list item's entrance once on first build, staggered by [index].
class StaggeredEntrance extends StatefulWidget {
  final int index;
  final Widget child;

  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance> {
  bool _hasAnimated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _hasAnimated = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_hasAnimated || AppMotion.reduceMotion(context)) {
      return widget.child;
    }

    final delayMs = (widget.index.clamp(0, 6)) * AppMotion.staggerStep.inMilliseconds;
    return widget.child
        .animate(delay: Duration(milliseconds: delayMs))
        .fadeIn(duration: AppMotion.normal, curve: AppMotion.curve)
        .slideY(
          begin: 0.04,
          end: 0,
          duration: AppMotion.normal,
          curve: AppMotion.curve,
        );
  }
}

/// Smooth count-up animation for Dashboard KPIs and totals.
class CountUpNumber extends StatelessWidget {
  final double value;
  final String Function(double) builder;
  final TextStyle style;

  const CountUpNumber({
    super.key,
    required this.value,
    required this.builder,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduceMotion(context)) {
      return Text(builder(value), style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: AppMotion.slow,
      curve: AppMotion.curve,
      builder: (_, val, _) => Text(builder(val), style: style),
    );
  }
}

/// Single gentle live pulse for the active "in progress" tracking step.
class LiveStepPulse extends StatelessWidget {
  final Widget child;
  final bool active;

  const LiveStepPulse({
    super.key,
    required this.child,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    if (!active || AppMotion.reduceMotion(context)) {
      return child;
    }
    return child
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(
          begin: 1.0,
          end: 1.08,
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeInOut,
        )
        .fade(
          begin: 0.7,
          end: 1.0,
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeInOut,
        );
  }
}
