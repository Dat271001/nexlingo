import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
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
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Icon(
                Icons.task_alt,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.space4),
            Text(
              l10n.setupReadyTitle,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              l10n.setupReadyBody,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SetupMetricGrid(
              children: [
                if (cefrLevel?.trim().isNotEmpty ?? false)
                  SetupMetricCard(
                    label: l10n.setupStartingLevel,
                    value: cefrLevel!,
                    icon: Icons.flag_outlined,
                  ),
                if (dailyGoalXp != null && dailyGoalXp! > 0)
                  SetupMetricCard(
                    label: l10n.settingsDailyGoalLabel,
                    value: l10n.dailyGoalXpOption(dailyGoalXp!),
                    icon: Icons.today_outlined,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.space4),
            Text(l10n.onboardingFinishBody),
          ],
        ),
      ),
    );
  }
}
