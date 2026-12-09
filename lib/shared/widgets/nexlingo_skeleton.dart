import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

/// One subtle color pulse per region. No shader, opacity layer or per-row ticker.
final class NexLingoSkeleton extends StatefulWidget {
  const NexLingoSkeleton({
    this.label,
    this.rows = 3,
    this.child,
    this.enabled = true,
    super.key,
  });
  final bool enabled;
  final String? label;
  final int rows;

  /// Optional layout of SkeletonBox/Line shapes sharing this region's pulse.
  final Widget? child;

  @override
  State<NexLingoSkeleton> createState() => _NexLingoSkeletonState();
}

final class _NexLingoSkeletonState extends State<NexLingoSkeleton>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMetrics.skeletonPulse,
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

  @override
  void didUpdateWidget(NexLingoSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _sync();

  void _sync() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final animate =
        widget.enabled &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true) &&
        (lifecycle == null || lifecycle == AppLifecycleState.resumed);
    if (animate && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!animate) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled && widget.child != null) return widget.child!;
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label:
          widget.label ??
          MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
      liveRegion: true,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => _SkeletonColor(
            color: Color.lerp(
              colors.surfaceContainer,
              colors.surface,
              _controller.value * .55,
            )!,
            child: child!,
          ),
          child:
              widget.child ??
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < widget.rows; i++)
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: AppSpacing.space3,
                      ),
                      child: Row(
                        children: [
                          SkeletonBox(width: 48, height: 48),
                          SizedBox(width: AppSpacing.space4),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SkeletonLine(fraction: .6),
                                SizedBox(height: AppSpacing.space3),
                                SkeletonLine(),
                                SizedBox(height: AppSpacing.space2),
                                SkeletonLine(fraction: .8),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
        ),
      ),
    );
  }
}

final class _SkeletonColor extends InheritedWidget {
  const _SkeletonColor({required this.color, required super.child});
  final Color color;
  @override
  bool updateShouldNotify(_SkeletonColor oldWidget) => color != oldWidget.color;
}

final class SkeletonBox extends StatelessWidget {
  const SkeletonBox({required this.height, this.width, super.key});
  final double height;
  final double? width;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color:
            context
                .dependOnInheritedWidgetOfExactType<_SkeletonColor>()
                ?.color ??
            Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
    ),
  );
}

final class SkeletonLine extends StatelessWidget {
  const SkeletonLine({this.fraction = 1, super.key});
  final double fraction;
  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: fraction,
    alignment: AlignmentDirectional.centerStart,
    child: const SkeletonBox(height: AppSpacing.space3),
  );
}
