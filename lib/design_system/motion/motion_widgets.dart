import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../foundations/app_motion.dart';

/// Mount at the data boundary, not inside scrolling rows or token builders.
final class MotionReveal extends StatelessWidget {
  const MotionReveal({
    required this.child,
    this.offset = Duration.zero,
    super.key,
  });
  final Widget child;
  final Duration offset;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reducedMotion(context)) return child;
    return Animate(
      delay: offset,
      effects: const [
        FadeEffect(
          begin: .8,
          end: 1,
          duration: AppMotion.component,
          curve: AppMotion.curve,
        ),
        MoveEffect(
          begin: Offset(0, 4),
          end: Offset.zero,
          duration: AppMotion.component,
          curve: AppMotion.curve,
        ),
      ],
      child: child,
    );
  }
}

/// Only the visual glyph changes; the actual control stays enabled/disabled
/// by its owner and retains its hit target, focus and semantics.
final class MotionGlyph extends StatelessWidget {
  const MotionGlyph({required this.state, required this.child, super.key});
  final Object state;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reducedMotion(context)) return child;
    return PageTransitionSwitcher(
      duration: AppMotion.component,
      transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
        animation: primary,
        secondaryAnimation: secondary,
        fillColor: Colors.transparent,
        child: child,
      ),
      child: KeyedSubtree(key: ValueKey(state), child: child),
    );
  }
}

/// Draw the first known value immediately. Only subsequent updates interpolate.
final class MotionProgress extends StatelessWidget {
  const MotionProgress({required this.value, required this.builder, super.key});
  final double value;
  final Widget Function(BuildContext, double) builder;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reducedMotion(context)) return builder(context, value);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: AppMotion.progress,
      curve: AppMotion.curve,
      builder: (context, painted, _) => builder(context, painted),
    );
  }
}
