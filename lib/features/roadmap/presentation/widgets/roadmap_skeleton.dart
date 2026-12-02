import 'package:flutter/material.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'roadmap_path_nodes.dart';

final class RoadmapSkeleton extends StatelessWidget {
  const RoadmapSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.textScalerOf(context).scale(14) > 20;
    final extent = compact ? 64.0 : 80.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < 3; i++)
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: LayoutBuilder(
                  builder: (_, constraints) => Row(
                    textDirection: i.isEven
                        ? TextDirection.ltr
                        : TextDirection.rtl,
                    children: [
                      SizedBox(
                        width: (constraints.maxWidth * .18 - extent / 2).clamp(
                          0,
                          double.infinity,
                        ),
                      ),
                      ClipOval(
                        child: SkeletonBox(width: extent, height: extent),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: i.isEven
                              ? CrossAxisAlignment.start
                              : CrossAxisAlignment.end,
                          children: const [
                            SkeletonBox(width: 56, height: 10),
                            SizedBox(height: 6),
                            SkeletonLine(fraction: .7),
                            SizedBox(height: 6),
                            SkeletonBox(width: 76, height: 10),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: compact ? 80 : 104,
                child: CustomPaint(
                  painter: RoadmapStageCurvePainter(
                    from: i.isEven ? .18 : .82,
                    to: i.isEven ? .82 : .18,
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
