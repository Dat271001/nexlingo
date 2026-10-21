import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class RoadmapSkeleton extends StatelessWidget {
  const RoadmapSkeleton({super.key});

  @override
  Widget build(BuildContext context) => NexLingoSkeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SkeletonBox(height: 160),
        for (var week = 0; week < 3; week++) ...[
          const SizedBox(height: AppSpacing.space6),
          const SkeletonLine(fraction: .4),
          const SizedBox(height: AppSpacing.space3),
          NexLingoCard(
            borderRadius: BorderRadius.circular(AppRadius.x2Large),
            child: const Padding(
              padding: EdgeInsets.all(AppSpacing.space4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonLine(fraction: .25),
                        SizedBox(height: AppSpacing.space2),
                        SkeletonBox(height: AppSpacing.space5),
                        SizedBox(height: AppSpacing.space2),
                        SkeletonLine(fraction: .7),
                      ],
                    ),
                  ),
                  SizedBox(width: AppSpacing.space3),
                  SkeletonBox(
                    width: AppSpacing.space20,
                    height: AppSpacing.space8,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
