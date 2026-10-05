import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class RoadmapSkeleton extends StatelessWidget {
  const RoadmapSkeleton({super.key});
  @override
  Widget build(BuildContext context) => NexLingoSkeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(
                    height: AppSpacing.space6,
                    width: AppSpacing.space20,
                  ),
                  SizedBox(height: AppSpacing.space2),
                  SkeletonLine(fraction: .9),
                ],
              ),
            ),
            SizedBox(width: AppSpacing.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SkeletonLine(fraction: .8),
                  SizedBox(height: AppSpacing.space2),
                  SkeletonBox(
                    height: AppSpacing.space6,
                    width: AppSpacing.space10,
                  ),
                ],
              ),
            ),
          ],
        ),
        for (var week = 0; week < 3; week++) ...[
          const SizedBox(height: AppSpacing.space8),
          const SkeletonLine(fraction: .4),
          const SizedBox(height: AppSpacing.space4),
          _ModuleSkeleton(expanded: week == 0),
        ],
      ],
    ),
  );
}

final class _ModuleSkeleton extends StatelessWidget {
  const _ModuleSkeleton({required this.expanded});
  final bool expanded;

  @override
  Widget build(BuildContext context) => NexLingoCard(
    borderRadius: BorderRadius.circular(AppRadius.x2Large),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(
                width: AppMetrics.touchTarget,
                height: AppMetrics.touchTarget,
              ),
              SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(
                      height: AppSpacing.space5,
                      width: double.infinity,
                    ),
                    SizedBox(height: AppSpacing.space2),
                    SkeletonLine(fraction: .7),
                    SizedBox(height: AppSpacing.space2),
                    SkeletonLine(fraction: .4),
                  ],
                ),
              ),
            ],
          ),
          if (expanded) ...[
            const SizedBox(height: AppSpacing.space4),
            const SkeletonBox(height: AppSpacing.space1),
            const SizedBox(height: AppSpacing.space2),
            const SizedBox(
              height: AppMetrics.touchTarget,
              child: Row(
                children: [
                  Expanded(child: SkeletonLine(fraction: .6)),
                  SizedBox(width: AppSpacing.space3),
                  SkeletonBox(
                    width: AppSpacing.space20,
                    height: AppSpacing.space8,
                  ),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: AppSpacing.space2),
            const SkeletonLine(fraction: .3),
          ],
        ],
      ),
    ),
  );
}
