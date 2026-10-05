import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_layered_content.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/setup_metric_card.dart';
import 'package:nexlingo/shared/widgets/setup_stage.dart';

final class OnboardingReadyView extends StatelessWidget {
  const OnboardingReadyView({
    required this.onContinue,
    required this.loading,
    required this.needsStatusRefresh,
    this.cefrLevel,
    this.dailyGoalXp,
    super.key,
  });
  final VoidCallback onContinue;
  final bool loading, needsStatusRefresh;
  final String? cefrLevel;
  final int? dailyGoalXp;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hasLevel = cefrLevel?.trim().isNotEmpty ?? false;
    final hasGoal = dailyGoalXp != null && dailyGoalXp! > 0;
    return SetupStage(
      key: const Key('accountSetupCongratulations'),
      header: const OnboardingStepHeader(step: 5),
      footer: NexLingoPrimaryButton(
        buttonKey: const Key('accountSetupStartLearningButton'),
        label: needsStatusRefresh
            ? l10n.onboardingRecoveryCheckAgain
            : l10n.setupReadyAction,
        loading: loading,
        icon: Icons.arrow_forward,
        onPressed: onContinue,
      ),
      child: NexLingoLayeredContent(
        brandedHeader: true,
        header: Row(
          children: [
            Icon(
              Icons.task_alt,
              size: AppMetrics.iconSmall,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: AppSpacing.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.setupReadyTitle, style: theme.textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.space1),
                  Text(l10n.setupReadyBody, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasLevel || hasGoal)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (hasLevel)
                      Expanded(
                        child: SetupMetricCard(
                          label: l10n.setupStartingLevel,
                          value: cefrLevel!,
                          icon: Icons.flag_outlined,
                        ),
                      ),
                    if (hasLevel && hasGoal)
                      const SizedBox(width: AppSpacing.space3),
                    if (hasGoal)
                      Expanded(
                        child: SetupMetricCard(
                          label: l10n.settingsDailyGoalLabel,
                          value: l10n.dailyGoalXpOption(dailyGoalXp!),
                          icon: Icons.today_outlined,
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.space4),
            Text(l10n.onboardingFinishBody),
          ],
        ),
      ),
    );
  }
}
