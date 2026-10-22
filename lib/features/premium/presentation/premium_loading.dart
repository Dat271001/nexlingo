import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

/// Mirrors the plan selectors and benefits with one shared skeleton animation.
final class PremiumLoading extends StatelessWidget {
  const PremiumLoading({required this.planCount, super.key});
  final int planCount;

  @override
  Widget build(BuildContext context) => NexLingoSkeleton(
    key: const Key('billingCatalogLoading'),
    label: context.l10n.billingLoading,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final stacked =
            planCount == 1 ||
            constraints.maxWidth < 280 ||
            MediaQuery.textScalerOf(context).scale(14) > 18;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (stacked)
              Column(
                children: [
                  for (var i = 0; i < planCount; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.space2),
                    _PlanPlaceholder(
                      stacked: true,
                      key: ValueKey('billingPlanLoading-$i'),
                    ),
                  ],
                ],
              )
            else
              Row(
                children: [
                  for (var i = 0; i < planCount; i++) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.space2),
                    Expanded(
                      child: _PlanPlaceholder(
                        stacked: false,
                        key: ValueKey('billingPlanLoading-$i'),
                      ),
                    ),
                  ],
                ],
              ),
            const SizedBox(height: AppSpacing.space6),
            const SkeletonLine(fraction: .6),
            const SizedBox(height: AppSpacing.space4),
            Row(
              children: [
                const Expanded(flex: 3, child: SizedBox()),
                for (var i = 0; i < planCount; i++)
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.space2),
                      child: SkeletonBox(height: 16),
                    ),
                  ),
              ],
            ),
            for (var i = 0; i < 6; i++)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.space4,
                ),
                child: Row(
                  children: [
                    const Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonLine(fraction: .8),
                          SizedBox(height: AppSpacing.space2),
                          SkeletonLine(fraction: .6),
                        ],
                      ),
                    ),
                    for (var j = 0; j < planCount; j++)
                      const Expanded(
                        child: Center(
                          child: SkeletonBox(width: 16, height: 16),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
}

final class _PlanPlaceholder extends StatelessWidget {
  const _PlanPlaceholder({required this.stacked, super.key});
  final bool stacked;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadius.large),
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space2,
        vertical: AppSpacing.space3,
      ),
      child: Column(
        children: [
          if (!stacked) ...[
            const SkeletonBox(width: 48, height: 16),
            const SizedBox(height: AppSpacing.space2),
          ],
          if (stacked)
            const Row(
              children: [
                SkeletonBox(width: 24, height: 24),
                SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonLine(fraction: .4),
                      SizedBox(height: AppSpacing.space2),
                      SkeletonLine(fraction: .7),
                    ],
                  ),
                ),
              ],
            )
          else ...[
            const SkeletonBox(width: 24, height: 24),
            const SizedBox(height: AppSpacing.space2),
            const SkeletonLine(fraction: .65),
            const SizedBox(height: AppSpacing.space2),
            const SkeletonLine(fraction: .85),
            const SizedBox(height: AppSpacing.space1),
            const SkeletonLine(fraction: .6),
          ],
          const SizedBox(height: AppSpacing.space3),
          const SkeletonBox(width: 64, height: 20),
          const SizedBox(height: AppSpacing.space2),
          const SkeletonBox(width: 40, height: 12),
        ],
      ),
    ),
  );
}
