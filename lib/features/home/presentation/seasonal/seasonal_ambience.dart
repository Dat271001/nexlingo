import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/home_season.dart';

/// Paints only through the glass and inside the header's control-free spacer.
final class SeasonalAmbience extends StatefulWidget {
  const SeasonalAmbience({
    required this.season,
    required this.region,
    this.enabled = true,
    super.key,
  });

  final HomeSeason season;
  final Rect region;
  final bool enabled;

  @override
  State<SeasonalAmbience> createState() => _SeasonalAmbienceState();
}

final class _SeasonalAmbienceState extends State<SeasonalAmbience>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _phase = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 32),
  );
  final _scrollables = <ScrollableState>[];
  bool _foreground = true;
  bool _constrained = false;
  bool _motionAllowed = false;
  bool _visible = false;
  bool _checkPending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motionAllowed =
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    for (final scrollable in _scrollables) {
      scrollable.position.removeListener(_checkVisibility);
    }
    _scrollables.clear();
    context.visitAncestorElements((element) {
      if (element is StatefulElement && element.state is ScrollableState) {
        final scrollable = element.state as ScrollableState;
        _scrollables.add(scrollable);
        scrollable.position.addListener(_checkVisibility);
      }
      return true;
    });
    _syncMotion();
    _scheduleVisibility();
  }

  @override
  void didUpdateWidget(covariant SeasonalAmbience oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncMotion();
    _scheduleVisibility();
  }

  void _scheduleVisibility() {
    if (_checkPending) return;
    _checkPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPending = false;
      if (mounted) _checkVisibility();
    });
  }

  void _checkVisibility() {
    if (!mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    var visible = SeasonalAmbiencePainter.paintBounds(
      box.size,
      widget.region,
    ).shift(box.localToGlobal(Offset.zero));
    visible = visible.intersect(Offset.zero & MediaQuery.sizeOf(context));
    for (final scrollable in _scrollables) {
      final viewport = scrollable.context.findRenderObject();
      if (viewport is RenderBox && viewport.attached && viewport.hasSize) {
        visible = visible.intersect(
          viewport.localToGlobal(Offset.zero) & viewport.size,
        );
      }
    }
    _visible = !visible.isEmpty;
    _syncMotion();
  }

  void _syncMotion() {
    final run =
        widget.enabled &&
        _motionAllowed &&
        _foreground &&
        !_constrained &&
        _visible;
    if (run && !_phase.isAnimating) {
      _phase.repeat();
    } else if (!run && _phase.isAnimating) {
      _phase.stop();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _syncMotion();
  }

  @override
  void didChangeMetrics() => _scheduleVisibility();

  @override
  void didHaveMemoryPressure() {
    setState(() => _constrained = true);
    _syncMotion();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final scrollable in _scrollables) {
      scrollable.position.removeListener(_checkVisibility);
    }
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final sceneSize = constraints.biggest;
      final bounds = SeasonalAmbiencePainter.paintBounds(
        sceneSize,
        widget.region,
      );
      return Stack(
        children: [
          Positioned.fromRect(
            rect: bounds,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: widget.enabled && _motionAllowed && !_constrained
                        ? SeasonalAmbiencePainter(
                            season: widget.season,
                            region: widget.region,
                            sceneSize: sceneSize,
                            paintOrigin: bounds.topLeft,
                            phase: _phase,
                          )
                        : null,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

final class SeasonalAmbiencePainter extends CustomPainter {
  SeasonalAmbiencePainter({
    required this.season,
    required this.region,
    required this.phase,
    this.sceneSize,
    this.paintOrigin = Offset.zero,
  }) : super(repaint: phase);

  final HomeSeason season;
  final Rect region;
  final Animation<double> phase;
  final Size? sceneSize;
  final Offset paintOrigin;

  // Conservative clear-glass bounds in the shared 1536 x 1024 artwork.
  // The right pane stops above the indoor plant and lamp.
  static const glass = [
    Rect.fromLTRB(661, 72, 1029, 747),
    Rect.fromLTRB(1100, 41, 1508, 532),
  ];
  static List<Rect> _visiblePanes(Size size, Rect region) {
    final scale = math.max(size.width / 1536, size.height / 1024);
    final dx = size.width - 1536 * scale;
    return [
      for (final pane in glass)
        Rect.fromLTRB(
          pane.left * scale + dx,
          pane.top * scale,
          pane.right * scale + dx,
          pane.bottom * scale,
        ).intersect(region).intersect(Offset.zero & size),
    ].where((pane) => !pane.isEmpty).toList();
  }

  static Rect paintBounds(Size size, Rect region) {
    final panes = _visiblePanes(size, region);
    return panes.isEmpty
        ? Rect.zero
        : panes.reduce((a, b) => a.expandToInclude(b));
  }

  static final _cloud = Path()
    ..moveTo(0, 14)
    ..cubicTo(10, 3, 23, 5, 29, 7)
    ..cubicTo(44, -8, 60, -1, 68, 6)
    ..cubicTo(81, 3, 97, 8, 102, 14)
    ..quadraticBezierTo(60, 20, 0, 14);
  static final _leaf = Path()
    ..moveTo(-4, -6)
    ..quadraticBezierTo(9, -5, 4, 6)
    ..quadraticBezierTo(-7, 4, -4, -6);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || region.isEmpty) return;
    final panes = _visiblePanes(sceneSize ?? size, region);
    if (panes.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(-paintOrigin.dx, -paintOrigin.dy);
    final glassClip = Path();
    for (final pane in panes) {
      glassClip.addRect(pane);
    }
    canvas.clipPath(glassClip, doAntiAlias: false);
    final count = switch (season) {
      HomeSeason.spring => 4,
      HomeSeason.summer => 2,
      HomeSeason.autumn => 4,
      HomeSeason.winter => 12,
    };
    final paint = Paint()
      ..color = switch (season) {
        HomeSeason.spring => const Color(0xB8DA87A2),
        HomeSeason.summer => const Color(0x60FFFFFF),
        HomeSeason.autumn => const Color(0xA6C28C39),
        HomeSeason.winter => const Color(0xE0FFFFFF),
      };
    final snowEdge = Paint()
      ..color = const Color(0x70627D9C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .65;
    for (var i = 0; i < count; i++) {
      // Distribute in visible glass, not the mostly hidden source-image height.
      final pane = panes[i % panes.length];
      final t = (phase.value * (i.isEven ? 2 : 3) + i / count) % 1;
      final x =
          pane.left +
          pane.width * ((i * .618 + .17) % 1) +
          math.sin(t * math.pi * 2) * 4;
      final y = pane.top - 6 + t * (pane.height + 12);
      if (season == HomeSeason.winter) {
        final radius = 1.2 + (i % 3) * .45;
        canvas.drawCircle(Offset(x, y), radius, paint);
        canvas.drawCircle(Offset(x, y), radius, snowEdge);
      } else if (season == HomeSeason.summer) {
        canvas.save();
        canvas.translate(
          pane.left - 48 + t * (pane.width + 48),
          pane.top + pane.height * (.2 + i * .3),
        );
        canvas.scale(.5);
        canvas.drawPath(_cloud, paint);
        canvas.restore();
      } else {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(t * math.pi * 2 + i);
        canvas.scale(.5);
        canvas.drawPath(_leaf, paint);
        canvas.restore();
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SeasonalAmbiencePainter oldDelegate) =>
      oldDelegate.season != season ||
      oldDelegate.region != region ||
      oldDelegate.sceneSize != sceneSize ||
      oldDelegate.paintOrigin != paintOrigin ||
      oldDelegate.phase != phase;
}
