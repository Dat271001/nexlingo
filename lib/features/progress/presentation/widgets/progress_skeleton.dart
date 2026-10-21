import 'package:flutter/material.dart';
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
            NexLingoCard(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    SkeletonLine(fraction: .5),
                    SizedBox(height: 24),
                    SkeletonBox(height: 40, width: 120),
                    SizedBox(height: 16),
                    SkeletonLine(fraction: .6),
                    SizedBox(height: 24),
                    SkeletonBox(height: 72),
                    SizedBox(height: 16),
                    SkeletonBox(height: 48),
                  ],
                ),
              ),
            ),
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
