import 'package:flutter/material.dart';

/// Shell presentation only: existing feature PopScopes still own safe exits.
final class LearningFocusController extends ChangeNotifier {
  final _owners = <Object>{};
  bool _disposed = false;
  bool get focused => _owners.isNotEmpty;
  void update(Object owner, bool active) {
    if (_disposed) return;
    final changed = active ? _owners.add(owner) : _owners.remove(owner);
    if (changed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _owners.clear();
    super.dispose();
  }
}

final class LearningFocusScope extends InheritedWidget {
  const LearningFocusScope({
    required this.controller,
    required super.child,
    super.key,
  });
  final LearningFocusController controller;
  @override
  bool updateShouldNotify(LearningFocusScope oldWidget) =>
      controller != oldWidget.controller;
}

final class FocusedLearningSurface extends StatefulWidget {
  const FocusedLearningSurface({
    required this.child,
    this.active = true,
    super.key,
  });
  final Widget child;
  final bool active;
  @override
  State<FocusedLearningSurface> createState() => _FocusedLearningSurfaceState();
}

final class _FocusedLearningSurfaceState extends State<FocusedLearningSurface> {
  final _owner = Object();
  LearningFocusController? _controller;
  bool _visible = true;
  int _generation = 0;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = context
        .dependOnInheritedWidgetOfExactType<LearningFocusScope>()
        ?.controller;
    if (_controller != next) _release();
    _controller = next;
    _visible = TickerMode.valuesOf(context).enabled;
    _publish();
  }

  @override
  void didUpdateWidget(FocusedLearningSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    _publish();
  }

  void _publish() {
    final generation = ++_generation;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && generation == _generation) {
        _controller?.update(_owner, widget.active && _visible);
      }
    });
  }

  void _release() {
    final controller = _controller;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => controller?.update(_owner, false),
    );
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
