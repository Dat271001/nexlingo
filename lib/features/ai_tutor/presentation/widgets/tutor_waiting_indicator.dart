import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

/// Repaints only three dots, never the message list, while awaiting first text.
class TutorWaitingIndicator extends StatefulWidget {
  const TutorWaitingIndicator({required this.label, super.key});
  final String label;
  @override
  State<TutorWaitingIndicator> createState() => _TutorWaitingIndicatorState();
}

class _TutorWaitingIndicatorState extends State<TutorWaitingIndicator>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    final life = WidgetsBinding.instance.lifecycleState;
    if (!MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled &&
        (life == null || life == AppLifecycleState.resumed)) {
      if (!_animation.isAnimating) _animation.repeat();
    } else {
      _animation.stop();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _sync();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    liveRegion: true,
    child: ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
        child: RepaintBoundary(
          child: CustomPaint(
            size: const Size(36, 20),
            painter: _Dots(_animation, Theme.of(context).colorScheme.primary),
          ),
        ),
      ),
    ),
  );
}

class _Dots extends CustomPainter {
  _Dots(this.animation, this.color) : super(repaint: animation);
  final Animation<double> animation;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 3; i++) {
      final phase =
          (math.sin((animation.value - i * .15) * math.pi * 2) + 1) / 2;
      canvas.drawCircle(
        Offset(6 + i * 12, 11 - phase * 3),
        3,
        Paint()..color = color.withValues(alpha: .35 + phase * .65),
      );
    }
  }

  @override
  bool shouldRepaint(_Dots oldDelegate) =>
      oldDelegate.color != color || oldDelegate.animation != animation;
}
