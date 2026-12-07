import 'package:flutter/material.dart';
import 'package:nexlingo/shared/widgets/nexlingo_loading_dots.dart';

/// Native pull/release semantics with a bounded pull that reveals the indicator.
class NexLingoRefreshIndicator extends StatefulWidget {
  const NexLingoRefreshIndicator({
    required this.child,
    required this.onRefresh,
    this.edgeOffset = 0,
    this.indicatorKey,
    this.notificationPredicate = defaultScrollNotificationPredicate,
    super.key,
  });
  final Widget child;
  final RefreshCallback onRefresh;
  final double edgeOffset;
  final Key? indicatorKey;
  final ScrollNotificationPredicate notificationPredicate;
  @override
  State<NexLingoRefreshIndicator> createState() => _RefreshState();
}

class _RefreshState extends State<NexLingoRefreshIndicator>
    with SingleTickerProviderStateMixin {
  static const _maxPull = 72.0;
  static const _hold = 48.0;
  late final _gap = AnimationController(vsync: this);
  RefreshIndicatorStatus? _status;
  double get _extent => widget.edgeOffset + _maxPull;

  void _settle(double target) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _gap.value = target;
    } else {
      _gap.animateTo(
        target,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _statusChanged(RefreshIndicatorStatus? status) {
    _status = status;
    switch (status) {
      case RefreshIndicatorStatus.snap:
      case RefreshIndicatorStatus.refresh:
        _settle((widget.edgeOffset + _hold) / _extent);
      case RefreshIndicatorStatus.canceled:
      case RefreshIndicatorStatus.done:
        _settle(0);
      case null:
      case RefreshIndicatorStatus.drag:
      case RefreshIndicatorStatus.armed:
        break;
    }
  }

  bool _trackPull(ScrollNotification event) {
    if ((_status != RefreshIndicatorStatus.drag &&
            _status != RefreshIndicatorStatus.armed) ||
        event.metrics.axis != Axis.vertical ||
        !widget.notificationPredicate(event)) {
      return false;
    }
    final delta = switch (event) {
      OverscrollNotification(:final overscroll, dragDetails: != null) =>
        -overscroll,
      ScrollUpdateNotification(:final scrollDelta, dragDetails: != null) =>
        -(scrollDelta ?? 0.0),
      _ => 0.0,
    };
    if (delta != 0) {
      _gap.value = (_gap.value + delta * .45 / _extent).clamp(0.0, 1.0);
    }
    return false;
  }

  @override
  void dispose() {
    _gap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedBuilder(
      animation: _gap,
      child: NotificationListener<ScrollNotification>(
        onNotification: _trackPull,
        child: RefreshIndicator.noSpinner(
          key: widget.indicatorKey,
          onRefresh: widget.onRefresh,
          notificationPredicate: widget.notificationPredicate,
          onStatusChange: _statusChanged,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              physics: const AlwaysScrollableScrollPhysics(
                parent: ClampingScrollPhysics(),
              ),
              overscroll: false,
            ),
            child: widget.child,
          ),
        ),
      ),
      builder: (context, child) {
        final distance = _gap.value * _extent;
        return Stack(
          children: [
            Transform.translate(offset: Offset(0, distance), child: child),
            if (distance > widget.edgeOffset)
              Positioned(
                top: widget.edgeOffset,
                left: 0,
                right: 0,
                height: distance - widget.edgeOffset,
                child: IgnorePointer(
                  child: ClipRect(
                    child: OverflowBox(
                      minHeight: _hold,
                      maxHeight: _hold,
                      child: Center(
                        child: NexLingoLoadingDots(
                          key: const Key('nexlingoRefreshDots'),
                          label: MaterialLocalizations.of(
                            context,
                          ).refreshIndicatorSemanticLabel,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}
