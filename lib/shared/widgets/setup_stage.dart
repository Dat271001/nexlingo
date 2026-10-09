import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/constraints/shared_constraints.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';

/// Scrolls content independently of the action, or embeds in an existing scroll.
final class SetupStage extends StatelessWidget {
  const SetupStage({
    required this.child,
    this.header,
    this.footer,
    this.scrollKey,
    this.scrollController,
    super.key,
  });

  final Widget child;
  final Widget? header, footer;
  final Key? scrollKey;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [?header, child],
      );
      final action = footer == null
          ? null
          : Material(
              color: Theme.of(context).colorScheme.surface,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: footer,
              ),
            );
      return Align(
        alignment: Alignment.topCenter,
        heightFactor: constraints.hasBoundedHeight ? null : 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: SharedConstraints.readableContentMaxWidth,
          ),
          child: constraints.hasBoundedHeight
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        key: scrollKey,
                        controller: scrollController,
                        child: content,
                      ),
                    ),
                    ?action,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [content, ?action],
                ),
        ),
      );
    },
  );
}

final class OnboardingStepHeader extends StatelessWidget {
  const OnboardingStepHeader({required this.step, super.key})
    : assert(step >= 1 && step <= 5);
  final int step;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = [
      l10n.setupStepGoals,
      l10n.setupStepPlacement,
      l10n.setupStepRoadmap,
      l10n.setupStepDailyGoal,
      l10n.setupStepReady,
    ];
    final theme = Theme.of(context);
    return Semantics(
      label: l10n.setupStepProgress(step, labels.length, labels[step - 1]),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.setupStepProgress(step, labels.length, labels[step - 1]),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            Row(
              children: [
                for (var i = 1; i <= labels.length; i++) ...[
                  if (i > 1) const SizedBox(width: AppSpacing.space2),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: i <= step ? 1 : 0,
                      color: theme.colorScheme.primary,
                      backgroundColor: theme.colorScheme.outlineVariant,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class SetupHero extends StatelessWidget {
  const SetupHero({
    required this.title,
    required this.subtitle,
    this.mascot = NexLingoMascotState.idle,
    this.titleKey,
    super.key,
  });
  final String title, subtitle;
  final Key? titleKey;
  final NexLingoMascotState mascot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        NexLingoMascot(state: mascot, size: AppMetrics.coachMascot + 16),
        const SizedBox(width: AppSpacing.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, key: titleKey, style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.space1),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
