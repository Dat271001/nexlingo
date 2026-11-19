import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

enum ProgressSkeletonKind {
  ability,
  abilityDetail,
  activity,
  skills,
  skillGrid,
  milestones,
  milestoneDetail,
  chart,
}

/// Coordinates one shared, lightweight shimmer sweep across all visible
/// Progress skeletons. Automatically pauses under reduced motion, offscreen
/// routes, disabled tickers, or backgrounded app states.
final class ProgressShimmerScope extends StatefulWidget {
  const ProgressShimmerScope({
    required this.child,
    this.enabled = true,
    super.key,
  });

  final Widget child;
  final bool enabled;

  static Animation<double>? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_ProgressShimmerDriver>()
      ?.notifier;

  @override
  State<ProgressShimmerScope> createState() => _ProgressShimmerScopeState();
}

final class _ProgressShimmerScopeState extends State<ProgressShimmerScope>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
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
  void didUpdateWidget(ProgressShimmerScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _sync();

  void _sync() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final shouldAnimate =
        widget.enabled &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true) &&
        (lifecycle == null || lifecycle == AppLifecycleState.resumed);
    if (shouldAnimate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldAnimate && _controller.isAnimating) {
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
  Widget build(BuildContext context) =>
      _ProgressShimmerDriver(notifier: _controller, child: widget.child);
}

final class _ProgressShimmerDriver
    extends InheritedNotifier<Animation<double>> {
  const _ProgressShimmerDriver({
    required Animation<double> super.notifier,
    required super.child,
  });
}

/// Geometry-matched Progress skeletons synchronized via [ProgressShimmerScope].
class ProgressSkeleton extends StatelessWidget {
  const ProgressSkeleton({this.kind = ProgressSkeletonKind.ability, super.key});

  final ProgressSkeletonKind kind;

  double get _phase => switch (kind) {
    ProgressSkeletonKind.ability || ProgressSkeletonKind.abilityDetail => 0.0,
    ProgressSkeletonKind.activity || ProgressSkeletonKind.chart => 0.12,
    ProgressSkeletonKind.skills || ProgressSkeletonKind.skillGrid => 0.24,
    ProgressSkeletonKind.milestones ||
    ProgressSkeletonKind.milestoneDetail => 0.36,
  };

  @override
  Widget build(BuildContext context) {
    final hasSharedScope =
        context.getInheritedWidgetOfExactType<_ProgressShimmerDriver>() != null;

    Widget wrapSkeleton(Widget child) => TickerMode(
      enabled: !hasSharedScope,
      child: NexLingoSkeleton(
        key: ValueKey('progressSkeleton-${kind.name}'),
        child: _ShimmerPhase(phase: _phase, child: child),
      ),
    );

    return switch (kind) {
      ProgressSkeletonKind.ability => Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.space4,
          bottom: AppSpacing.space3,
        ),
        child: wrapSkeleton(const _HeroSkeleton(showMilestoneFooter: true)),
      ),
      ProgressSkeletonKind.abilityDetail => Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.space4,
          bottom: AppSpacing.space3,
        ),
        child: wrapSkeleton(const _HeroSkeleton(showMilestoneFooter: false)),
      ),
      ProgressSkeletonKind.activity => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.space3),
        child: wrapSkeleton(const _ActivitySkeleton()),
      ),
      ProgressSkeletonKind.skills => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.space3),
        child: wrapSkeleton(const _SkillsPreviewSkeleton()),
      ),
      ProgressSkeletonKind.milestones => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.space3),
        child: wrapSkeleton(const _MilestonePreviewSkeleton()),
      ),
      ProgressSkeletonKind.skillGrid => wrapSkeleton(
        const _SkillGridSkeleton(),
      ),
      ProgressSkeletonKind.milestoneDetail => wrapSkeleton(
        const _MilestoneDetailSkeleton(),
      ),
      ProgressSkeletonKind.chart => wrapSkeleton(const _ChartDetailSkeleton()),
    };
  }
}

final class _ShimmerPhase extends InheritedWidget {
  const _ShimmerPhase({required this.phase, required super.child});
  final double phase;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShimmerPhase>()?.phase ?? 0;

  @override
  bool updateShouldNotify(_ShimmerPhase oldWidget) => oldWidget.phase != phase;
}

final class _ShimmerBlock extends StatelessWidget {
  const _ShimmerBlock({
    required this.height,
    this.width = double.infinity,
    this.radius = AppRadius.small,
    this.shape = BoxShape.rectangle,
    super.key,
  });

  final double height;
  final double width;
  final double radius;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final base = dark
        ? colors.surfaceContainerHighest.withValues(alpha: .55)
        : colors.surfaceContainer;
    final highlight = dark
        ? Color.alphaBlend(colors.primary.withValues(alpha: .16), base)
        : Color.alphaBlend(colors.surface.withValues(alpha: .82), base);

    final animation = ProgressShimmerScope.maybeOf(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final isRunning =
        animation != null &&
        !reducedMotion &&
        (animation is! AnimationController || animation.isAnimating);

    Gradient? gradient;
    if (isRunning) {
      final phase = _ShimmerPhase.of(context);
      final shifted = (animation.value - phase) % 1.0;
      final center = -1.4 + 3.8 * shifted;
      gradient = LinearGradient(
        begin: Alignment(center - 0.9, -0.25),
        end: Alignment(center + 0.9, 0.25),
        colors: [base, highlight, base],
        stops: const [0.0, 0.5, 1.0],
      );
    }

    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: shape,
          color: base,
          gradient: gradient,
          borderRadius: shape == BoxShape.circle
              ? null
              : BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

final class _ShimmerLine extends StatelessWidget {
  const _ShimmerLine({this.fraction = 1, this.height = 12});

  final double fraction;
  final double height;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: fraction,
    alignment: AlignmentDirectional.centerStart,
    child: _ShimmerBlock(height: height, radius: AppRadius.pill),
  );
}

final class _ShimmerRing extends StatelessWidget {
  const _ShimmerRing({required this.diameter});

  final double diameter;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return SizedBox.square(
      dimension: diameter,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _ShimmerBlock(
            height: diameter,
            width: diameter,
            shape: BoxShape.circle,
          ),
          DecoratedBox(
            decoration: BoxDecoration(color: surface, shape: BoxShape.circle),
            child: SizedBox.square(dimension: diameter - 20),
          ),
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ShimmerBlock(height: 9, width: 28, radius: AppRadius.pill),
              SizedBox(height: 6),
              _ShimmerBlock(height: 28, width: 44, radius: AppRadius.small),
            ],
          ),
        ],
      ),
    );
  }
}

final class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton({required this.showMilestoneFooter});

  final bool showMilestoneFooter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = context.appColors;
    final dark = theme.brightness == Brightness.dark;

    return NexLingoCard(
      borderRadius: BorderRadius.circular(AppRadius.xLarge),
      border: BorderSide(
        color: appColors.selectedBorder.withValues(alpha: dark ? .28 : .35),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final stacked =
                    constraints.maxWidth < 310 ||
                    MediaQuery.textScalerOf(context).scale(14) > 19;
                final ring = _ShimmerRing(
                  diameter: showMilestoneFooter ? 108 : 100,
                );
                final info = Column(
                  crossAxisAlignment: stacked
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    const _ShimmerBlock(
                      height: 12,
                      width: 112,
                      radius: AppRadius.pill,
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    const _ShimmerBlock(
                      height: 26,
                      width: 132,
                      radius: AppRadius.small,
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    const _ShimmerBlock(
                      height: 11,
                      width: 88,
                      radius: AppRadius.pill,
                    ),
                    if (showMilestoneFooter) ...[
                      const SizedBox(height: AppSpacing.space3),
                      const _ShimmerBlock(
                        height: 22,
                        width: 124,
                        radius: AppRadius.pill,
                      ),
                    ],
                  ],
                );
                if (stacked) {
                  return Column(
                    children: [
                      ring,
                      const SizedBox(height: AppSpacing.space3),
                      info,
                    ],
                  );
                }
                return Row(
                  children: [
                    ring,
                    const SizedBox(width: AppSpacing.space4),
                    Expanded(child: info),
                  ],
                );
              },
            ),
            if (showMilestoneFooter) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.space3,
                ),
                child: Divider(
                  height: 1,
                  color: colors.outlineVariant.withValues(alpha: .55),
                ),
              ),
              const _ShimmerLine(fraction: .72, height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

final class _SectionHeaderSkeleton extends StatelessWidget {
  const _SectionHeaderSkeleton();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          _ShimmerBlock(height: 32, width: 32, radius: AppRadius.small),
          SizedBox(width: AppSpacing.space3),
          Expanded(child: _ShimmerLine(fraction: .55, height: 15)),
          SizedBox(width: AppSpacing.space2),
          _ShimmerBlock(height: 26, width: 26, shape: BoxShape.circle),
        ],
      ),
      SizedBox(height: 8),
      _ShimmerLine(fraction: .68, height: 11),
    ],
  );
}

final class _ActivitySkeleton extends StatelessWidget {
  const _ActivitySkeleton();

  static const _barHeights = <double>[20, 34, 14, 42, 26, 38, 22];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    return NexLingoCard(
      borderRadius: BorderRadius.circular(AppRadius.xLarge),
      border: BorderSide(color: colors.outlineVariant.withValues(alpha: .7)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SectionHeaderSkeleton(),
            const SizedBox(height: AppSpacing.space3),
            const Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ShimmerLine(fraction: .65, height: 18),
                      SizedBox(height: 6),
                      _ShimmerLine(fraction: .85, height: 11),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.space4),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _ShimmerBlock(
                        height: 18,
                        width: 58,
                        radius: AppRadius.pill,
                      ),
                      SizedBox(height: 6),
                      _ShimmerBlock(
                        height: 11,
                        width: 72,
                        radius: AppRadius.pill,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space4),
            DecoratedBox(
              decoration: BoxDecoration(
                color: appColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final h in _barHeights)
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              height: 46,
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: _ShimmerBlock(
                                  width: 14,
                                  height: h,
                                  radius: AppRadius.pill,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.space2),
                            const _ShimmerBlock(
                              width: 18,
                              height: 10,
                              radius: AppRadius.pill,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _SkillsPreviewSkeleton extends StatelessWidget {
  const _SkillsPreviewSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return NexLingoCard(
      borderRadius: BorderRadius.circular(AppRadius.xLarge),
      border: BorderSide(color: colors.outlineVariant.withValues(alpha: .7)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SectionHeaderSkeleton(),
            const SizedBox(height: AppSpacing.space3),
            for (var i = 0; i < 6; i++) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.space2,
                  ),
                  child: Divider(
                    height: 1,
                    color: colors.outlineVariant.withValues(alpha: .45),
                  ),
                ),
              const Row(
                children: [
                  _ShimmerBlock(height: 16, width: 16, radius: 5),
                  SizedBox(width: AppSpacing.space2),
                  Expanded(child: _ShimmerLine(fraction: .52, height: 13)),
                  SizedBox(width: AppSpacing.space2),
                  _ShimmerBlock(height: 13, width: 58, radius: AppRadius.pill),
                ],
              ),
              const SizedBox(height: 7),
              const _ShimmerBlock(height: 5, radius: AppRadius.pill),
            ],
            Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.space4,
                bottom: AppSpacing.space2,
              ),
              child: Divider(
                height: 1,
                color: colors.outlineVariant.withValues(alpha: .45),
              ),
            ),
            const Align(
              alignment: AlignmentDirectional.centerEnd,
              child: _ShimmerBlock(
                height: 11,
                width: 136,
                radius: AppRadius.pill,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _MilestonePreviewSkeleton extends StatelessWidget {
  const _MilestonePreviewSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    return NexLingoCard(
      borderRadius: BorderRadius.circular(AppRadius.xLarge),
      border: BorderSide(color: colors.outlineVariant.withValues(alpha: .7)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SectionHeaderSkeleton(),
            const SizedBox(height: AppSpacing.space3),
            DecoratedBox(
              decoration: BoxDecoration(
                color: appColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space3),
                child: Row(
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const SizedBox(width: AppSpacing.space3),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ShimmerLine(fraction: .68, height: 20),
                            SizedBox(height: 6),
                            _ShimmerLine(fraction: .55, height: 10),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            const _ShimmerBlock(height: 6, radius: AppRadius.pill),
          ],
        ),
      ),
    );
  }
}

final class _SkillGridSkeleton extends StatelessWidget {
  const _SkillGridSkeleton();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns =
          constraints.maxWidth < 340 ||
              MediaQuery.textScalerOf(context).scale(14) > 20
          ? 1
          : 2;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (var i = 0; i < 6; i++)
            SizedBox(
              width: (constraints.maxWidth - (columns - 1) * 12) / columns,
              child: NexLingoCard(
                borderRadius: BorderRadius.circular(AppRadius.large),
                child: const Padding(
                  padding: EdgeInsets.all(AppSpacing.space4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _ShimmerBlock(height: 18, width: 18, radius: 5),
                          SizedBox(width: AppSpacing.space2),
                          Expanded(
                            child: _ShimmerLine(fraction: .68, height: 13),
                          ),
                          _ShimmerBlock(
                            height: 18,
                            width: 28,
                            radius: AppRadius.small,
                          ),
                        ],
                      ),
                      SizedBox(height: AppSpacing.space4),
                      _ShimmerBlock(
                        height: 24,
                        width: 96,
                        radius: AppRadius.small,
                      ),
                      SizedBox(height: AppSpacing.space2),
                      _ShimmerBlock(height: 5, radius: AppRadius.pill),
                      SizedBox(height: AppSpacing.space3),
                      _ShimmerLine(fraction: .62, height: 11),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

final class _MilestoneDetailSkeleton extends StatelessWidget {
  const _MilestoneDetailSkeleton();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < 4; i++) ...[
        if (i == 1) ...[
          const SizedBox(height: 24),
          const _ShimmerLine(fraction: .48, height: 14),
          const SizedBox(height: 16),
        ],
        NexLingoCard(
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
          child: const Padding(
            padding: EdgeInsets.all(AppSpacing.space5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerLine(fraction: .55, height: 14),
                SizedBox(height: 10),
                _ShimmerLine(fraction: .8, height: 12),
                SizedBox(height: 20),
                _ShimmerLine(fraction: .35, height: 13),
                SizedBox(height: 10),
                _ShimmerBlock(height: 6, radius: AppRadius.pill),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    ],
  );
}

final class _ChartDetailSkeleton extends StatelessWidget {
  const _ChartDetailSkeleton();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const _ShimmerBlock(height: 48, radius: AppRadius.pill),
      const SizedBox(height: 16),
      NexLingoCard(
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: _ShimmerLine(fraction: .58, height: 14)),
                  _ShimmerBlock(height: 24, width: 92, radius: AppRadius.pill),
                ],
              ),
              const SizedBox(height: 24),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: context.appColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                child: SizedBox(
                  height: 240,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final h in const <double>[
                          56,
                          110,
                          44,
                          164,
                          88,
                          132,
                          72,
                        ])
                          Expanded(
                            child: Center(
                              child: _ShimmerBlock(
                                width: 18,
                                height: h,
                                radius: 7,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _ShimmerBlock(height: 11, width: 76, radius: AppRadius.pill),
                  _ShimmerBlock(height: 11, width: 76, radius: AppRadius.pill),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      const _DayDetailsSkeleton(),
    ],
  );
}

final class _DayDetailsSkeleton extends StatelessWidget {
  const _DayDetailsSkeleton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    double lineHeight(TextStyle style) =>
        scaler.scale(style.fontSize!) * (style.height ?? 1);
    final labelHeight = lineHeight(theme.textTheme.labelSmall!);
    final dateHeight = lineHeight(theme.textTheme.labelLarge!);
    final bodyHeight = lineHeight(theme.textTheme.bodySmall!);
    return NexLingoCard(
      key: const Key('progressDayDetailsSkeleton'),
      borderRadius: BorderRadius.circular(AppRadius.xLarge),
      border: BorderSide(
        color: theme.colorScheme.outlineVariant.withValues(alpha: .5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const _ShimmerBlock(
                  key: Key('progressPreviousDaySkeleton'),
                  height: AppMetrics.touchTarget,
                  width: AppMetrics.touchTarget,
                  shape: BoxShape.circle,
                ),
                const SizedBox(width: AppSpacing.space2),
                Expanded(
                  child: Column(
                    children: [
                      SizedBox(
                        height: labelHeight,
                        child: const Center(
                          child: FractionallySizedBox(
                            widthFactor: .55,
                            child: _ShimmerLine(),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space1),
                      SizedBox(
                        height: dateHeight,
                        child: const Center(child: _ShimmerLine()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.space2),
                const _ShimmerBlock(
                  key: Key('progressNextDaySkeleton'),
                  height: AppMetrics.touchTarget,
                  width: AppMetrics.touchTarget,
                  shape: BoxShape.circle,
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.space4),
              child: Divider(height: 1),
            ),
            Center(
              child: FractionallySizedBox(
                widthFactor: .4,
                child: _ShimmerBlock(
                  height: lineHeight(theme.textTheme.headlineMedium!),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const _ShimmerBlock(height: 18, width: 18),
                const SizedBox(width: AppSpacing.space2),
                Flexible(
                  child: FractionallySizedBox(
                    widthFactor: .55,
                    child: SizedBox(
                      height: bodyHeight,
                      child: const Center(child: _ShimmerLine()),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space5),
            DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: .04),
                borderRadius: BorderRadius.circular(AppRadius.large),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: LayoutBuilder(
                  builder: (context, constraints) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: dateHeight,
                        child: const Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: _ShimmerLine(fraction: .65),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space1),
                      for (
                        var i = 0;
                        i <
                            (scaler.scale(12) > 18 && constraints.maxWidth < 300
                                ? 3
                                : 2);
                        i++
                      )
                        SizedBox(
                          height: bodyHeight,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: _ShimmerLine(fraction: i == 0 ? 1 : .8),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space4),
            const _ShimmerBlock(
              key: Key('progressStudyTodaySkeleton'),
              height: AppMetrics.buttonHeight,
              radius: AppRadius.large,
            ),
          ],
        ),
      ),
    );
  }
}
