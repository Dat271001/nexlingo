import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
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

/// Layout-matched placeholders share one animation per section.
class ProgressSkeleton extends StatelessWidget {
  const ProgressSkeleton({this.kind = ProgressSkeletonKind.ability, super.key});
  final ProgressSkeletonKind kind;

  @override
  Widget build(BuildContext context) {
    if (kind == ProgressSkeletonKind.milestoneDetail) {
      return NexLingoSkeleton(
        key: ValueKey('progressSkeleton-${kind.name}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < 4; i++) ...[
              if (i == 1) ...[
                const SizedBox(height: 24),
                const SkeletonLine(fraction: .5),
                const SizedBox(height: 16),
              ],
              const NexLingoCard(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonLine(fraction: .55),
                      SizedBox(height: 12),
                      SkeletonLine(fraction: .8),
                      SizedBox(height: 24),
                      SkeletonLine(fraction: .35),
                      SizedBox(height: 12),
                      SkeletonBox(height: 6),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      );
    }
    if (kind == ProgressSkeletonKind.skillGrid) {
      return NexLingoSkeleton(
        key: ValueKey('progressSkeleton-${kind.name}'),
        child: LayoutBuilder(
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
                    width:
                        (constraints.maxWidth - (columns - 1) * 12) / columns,
                    child: const NexLingoCard(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SkeletonLine(fraction: .65),
                            SizedBox(height: 20),
                            SkeletonBox(height: 30, width: 100),
                            SizedBox(height: 12),
                            SkeletonLine(),
                            SizedBox(height: 20),
                            SkeletonLine(fraction: .3),
                            SizedBox(height: 12),
                            SkeletonLine(fraction: .8),
                          ],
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
    if (kind == ProgressSkeletonKind.abilityDetail) {
      return const Padding(
        padding: EdgeInsets.only(top: 16),
        child: NexLingoSkeleton(
          child: NexLingoCard(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  FractionallySizedBox(widthFactor: .5, child: SkeletonLine()),
                  SizedBox(height: 20),
                  SkeletonBox(height: 32, width: 180),
                  SizedBox(height: 12),
                  FractionallySizedBox(widthFactor: .35, child: SkeletonLine()),
                ],
              ),
            ),
          ),
        ),
      );
    }
    if (kind == ProgressSkeletonKind.chart) {
      return const NexLingoSkeleton(
        child: Column(
          children: [
            SkeletonBox(height: 40),
            SizedBox(height: 16),
            NexLingoCard(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    SkeletonLine(fraction: .7),
                    SizedBox(height: 24),
                    SkeletonBox(height: 240),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: SkeletonLine(fraction: .65)),
                        Expanded(child: SkeletonLine(fraction: .65)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            _DayDetailsSkeleton(),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: NexLingoSkeleton(
        key: ValueKey('progressSkeleton-${kind.name}'),
        child: NexLingoCard(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SkeletonLine(fraction: .6),
                const SizedBox(height: 20),
                if (kind == ProgressSkeletonKind.skills) ...[
                  for (var i = 0; i < 3; i++) ...[
                    const SkeletonBox(height: 36),
                    if (i < 2) const SizedBox(height: 16),
                  ],
                ] else ...[
                  Row(
                    children: [
                      const Expanded(child: SkeletonBox(height: 64)),
                      const SizedBox(width: 20),
                      Expanded(
                        child: SkeletonBox(
                          height: kind == ProgressSkeletonKind.activity
                              ? 80
                              : 64,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const SkeletonLine(),
                  if (kind == ProgressSkeletonKind.ability) ...[
                    const SizedBox(height: 24),
                    const SkeletonLine(fraction: .75),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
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
                const ClipOval(
                  child: SkeletonBox(
                    key: Key('progressPreviousDaySkeleton'),
                    height: AppMetrics.touchTarget,
                    width: AppMetrics.touchTarget,
                  ),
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
                            child: SkeletonLine(),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space1),
                      SizedBox(
                        height: dateHeight,
                        child: const Center(child: SkeletonLine()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.space2),
                const ClipOval(
                  child: SkeletonBox(
                    key: Key('progressNextDaySkeleton'),
                    height: AppMetrics.touchTarget,
                    width: AppMetrics.touchTarget,
                  ),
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
                child: SkeletonBox(
                  height: lineHeight(theme.textTheme.headlineMedium!),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SkeletonBox(height: 18, width: 18),
                const SizedBox(width: AppSpacing.space2),
                Flexible(
                  child: FractionallySizedBox(
                    widthFactor: .55,
                    child: SizedBox(
                      height: bodyHeight,
                      child: const Center(child: SkeletonLine()),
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
                          child: SkeletonLine(fraction: .65),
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
                            child: SkeletonLine(fraction: i == 0 ? 1 : .8),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space4),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.large),
              child: const SkeletonBox(
                key: Key('progressStudyTodaySkeleton'),
                height: AppMetrics.buttonHeight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
