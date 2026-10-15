import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../nexlingo_mascot_state.dart';

/// Bounded accents around the existing Rive expressions, not a page animation.
final class MascotReactionMotion extends StatefulWidget {
  const MascotReactionMotion({
    required this.state,
    required this.reactionId,
    required this.active,
    required this.child,
    super.key,
  });
  final NexLingoMascotState state;
  final int reactionId;
  final bool active;
  final Widget child;

  @override
  State<MascotReactionMotion> createState() => _MascotReactionMotionState();
}

final class _MascotReactionMotionState extends State<MascotReactionMotion>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
    value: 1,
  );
  bool _enabled = false;
  int? _played;

  void _sync() {
    _enabled =
        widget.active &&
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context);
    if (!_enabled) {
      _motion.stop();
      _motion.value = 1;
      _played = widget.reactionId;
    } else if (_played != widget.reactionId) {
      _played = widget.reactionId;
      _motion.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant MascotReactionMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _motion,
        child: widget.child,
        builder: (context, child) {
          final t = _enabled ? _motion.value : 1.0;
          final envelope = t >= 1 ? 0.0 : math.sin(math.pi * t);
          final wave = math.sin(math.pi * 4 * t) * envelope;
          final (dy, angle, scale) = switch (widget.state) {
            NexLingoMascotState.greeting => (-4 * envelope, .05 * wave, 1.0),
            NexLingoMascotState.encouraging => (
              3 * wave,
              -.035 * envelope,
              1.0,
            ),
            NexLingoMascotState.celebrating => (
              -12 * wave.abs(),
              .06 * wave,
              1 + .04 * envelope,
            ),
            NexLingoMascotState.success => (
              -8 * envelope,
              0.0,
              1 + .03 * envelope,
            ),
            _ => (0.0, 0.0, 1.0),
          };
          return CustomPaint(
            foregroundPainter:
                widget.state == NexLingoMascotState.celebrating && _enabled
                ? _CelebrationPainter(t, [
                    colors.primary,
                    colors.tertiary,
                    colors.secondary,
                  ])
                : null,
            child: Transform.translate(
              offset: Offset(0, dy),
              child: Transform.rotate(
                angle: angle,
                child: Transform.scale(scale: scale, child: child),
              ),
            ),
          );
        },
      ),
    );
  }
}

final class _CelebrationPainter extends CustomPainter {
  const _CelebrationPainter(this.progress, this.colors);
  final double progress;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final paint = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * (.34 + .14 * progress);
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;
      final point = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      paint.color = colors[i % colors.length].withValues(
        alpha: math.sin(math.pi * progress) * .85,
      );
      canvas.save();
      canvas.translate(point.dx, point.dy);
      canvas.rotate(angle + progress);
      canvas.drawLine(const Offset(-2, -3), const Offset(2, 3), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationPainter oldDelegate) =>
      progress != oldDelegate.progress || colors != oldDelegate.colors;
}
