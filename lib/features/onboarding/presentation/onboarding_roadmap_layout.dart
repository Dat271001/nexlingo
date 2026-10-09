import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_layered_content.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/setup_metric_card.dart';
import 'package:nexlingo/shared/widgets/setup_stage.dart';

/// Stable frame shared by roadmap generation, fetching and review.
final class OnboardingRoadmapLayout extends StatelessWidget {
  const OnboardingRoadmapLayout({
    required this.child,
    this.onContinue,
    super.key,
  });

  final Widget child;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SetupStage(
      scrollKey: const Key('onboardingRoadmapScroll'),
      header: const OnboardingStepHeader(step: 3),
      footer: NexLingoPrimaryButton(
        buttonKey: const Key('roadmapContinueButton'),
        label: l10n.continueToNext,
        icon: Icons.arrow_forward,
        onPressed: onContinue,
      ),
      child: NexLingoLayeredContent(
        brandedHeader: true,
        header: Column(
          key: const Key('onboardingRoadmapHeader'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.onboardingRoadmapTitle,
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(l10n.setupRoadmapBody, style: theme.textTheme.bodyLarge),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            child,
            const SizedBox(height: AppSpacing.space6),
            Text(
              l10n.setupRoadmapNext,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class OnboardingRoadmapSkeleton extends StatelessWidget {
  const OnboardingRoadmapSkeleton({this.label, super.key});
  final String? label;

  @override
  Widget build(BuildContext context) => NexLingoSkeleton(
    label: label ?? context.l10n.onboardingRoadmapWaitingTitle,
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SetupMetricGrid(
          children: [SkeletonBox(height: 150), SkeletonBox(height: 150)],
        ),
        SizedBox(height: AppSpacing.space6),
        SkeletonLine(fraction: .55),
        SizedBox(height: AppSpacing.space3),
        SkeletonBox(height: 180),
        SizedBox(height: AppSpacing.space3),
        SkeletonBox(height: 88),
      ],
    ),
  );
}
