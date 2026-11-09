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
        const SkeletonBox(height: 164),
        for (var stage = 0; stage < 3; stage++) ...[
          const SizedBox(height: AppSpacing.space6),
          const SkeletonBox(height: 48),
          const SizedBox(height: AppSpacing.space3),
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: stage.isOdd ? AppSpacing.space6 : 0,
              end: stage.isEven ? AppSpacing.space6 : 0,
            ),
            child: NexLingoCard(
              borderRadius: BorderRadius.circular(AppRadius.x2Large),
              child: const Padding(
                padding: EdgeInsets.all(AppSpacing.space4),
                child: Row(
                  children: [
                    SkeletonBox(width: 42, height: 42),
                    SizedBox(width: AppSpacing.space3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonLine(fraction: .3),
                          SizedBox(height: AppSpacing.space2),
                          SkeletonBox(height: AppSpacing.space5),
                          SizedBox(height: AppSpacing.space2),
                          SkeletonLine(fraction: .68),
                        ],
                      ),
                    ),
                    SizedBox(width: AppSpacing.space3),
                    SkeletonBox(
                      width: AppSpacing.space16,
                      height: AppSpacing.space8,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.space6),
        const SkeletonBox(height: 140),
      ],
    ),
  );
}
