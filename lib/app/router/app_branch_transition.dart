import 'package:flutter/widgets.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';

/// Keeps branch Navigators mounted while moving directly between selected tabs.
final class AppBranchTransition extends StatefulWidget {
  const AppBranchTransition({
    required this.currentIndex,
    required this.children,
    super.key,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<AppBranchTransition> createState() => _AppBranchTransitionState();
}

final class _AppBranchTransitionState extends State<AppBranchTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<double> _from;
  late List<double> _to;
  bool _reduceMotion = false;
  TextDirection? _direction;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMetrics.navigationChange,
      value: 1,
    );
    _resetPositions();
  }

  void _resetPositions() {
    _to = List.generate(
      widget.children.length,
      (index) => index == widget.currentIndex ? 0.0 : 1.0,
    );
    _from = List.of(_to);
  }

  double _position(int index) {
    final t = Curves.easeOutCubic.transform(_controller.value);
    return _from[index] + (_to[index] - _from[index]) * t;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    final direction = Directionality.of(context);
    if (_reduceMotion || (_direction != null && _direction != direction)) {
      _controller.value = 1;
      _resetPositions();
    }
    _direction = direction;
  }

  @override
  void didUpdateWidget(AppBranchTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.children.length != widget.children.length || _reduceMotion) {
      _controller.value = 1;
      _resetPositions();
      return;
    }
    if (oldWidget.currentIndex == widget.currentIndex) {
      return;
    }

    final direction =
        (widget.currentIndex > oldWidget.currentIndex ? 1.0 : -1.0) *
        (_direction == TextDirection.rtl ? -1 : 1);
    // Retarget from painted positions, even when another tap interrupts a slide.
    final positions = List.generate(widget.children.length, _position);
    _from = List.of(positions);
    _to = List.of(positions);
    for (var index = 0; index < positions.length; index++) {
      if (index == widget.currentIndex) {
        if (positions[index].abs() >= 1) {
          _from[index] = direction;
        }
        _to[index] = 0;
      } else if (positions[index].abs() < 1) {
        _to[index] = -direction;
      }
    }
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (var index = 0; index < widget.children.length; index++)
            AnimatedBuilder(
              animation: _controller,
              child: TickerMode(
                enabled: index == widget.currentIndex,
                child: ExcludeFocus(
                  excluding: index != widget.currentIndex,
                  child: ExcludeSemantics(
                    excluding: index != widget.currentIndex,
                    child: IgnorePointer(
                      ignoring: index != widget.currentIndex,
                      child: RepaintBoundary(child: widget.children[index]),
                    ),
                  ),
                ),
              ),
              builder: (context, child) {
                final position = _position(index);
                return Offstage(
                  offstage: index != widget.currentIndex && position.abs() >= 1,
                  child: FractionalTranslation(
                    key: ValueKey('appShellBranchSlide-$index'),
                    translation: Offset(position, 0),
                    child: child,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
