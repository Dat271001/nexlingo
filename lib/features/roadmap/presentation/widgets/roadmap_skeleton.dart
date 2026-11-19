import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

final class RoadmapSkeleton extends StatelessWidget {
  const RoadmapSkeleton({super.key});

  @override
  Widget build(BuildContext context) => NexLingoSkeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SkeletonLine(fraction: .5),
        const SizedBox(height: AppSpacing.space5),
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.space5),
            child: Row(
              children: [
                SizedBox(width: i.isOdd ? 48 : 24),
                const ClipOval(child: SkeletonBox(width: 50, height: 50)),
                const SizedBox(width: AppSpacing.space5),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonLine(fraction: .8),
                      SizedBox(height: AppSpacing.space3),
                      SkeletonLine(fraction: .45),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
