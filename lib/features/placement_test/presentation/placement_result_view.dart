import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:nexlingo/shared/widgets/nexlingo_layered_content.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/setup_metric_card.dart';
import 'package:nexlingo/shared/widgets/setup_stage.dart';

final class PlacementResultView extends StatelessWidget {
  const PlacementResultView({
    required this.result,
    required this.onContinue,
    this.loading = false,
    super.key,
  });
  final PlacementResult? result;
  final VoidCallback onContinue;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final value = result;
    final skills = [
      (
        l10n.goalSurveyFocusSkillVocabulary,
        value?.vocabScore,
        Icons.menu_book_outlined,
      ),
      (l10n.goalSurveyFocusSkillGrammar, value?.grammarScore, Icons.spellcheck),
      (
        l10n.goalSurveyFocusSkillReading,
        value?.readingScore,
        Icons.article_outlined,
      ),
      (
        l10n.goalSurveyFocusSkillListening,
        value?.listeningScore,
        Icons.headphones_outlined,
      ),
      (
        l10n.goalSurveyFocusSkillPronunciation,
        value?.pronunciationScore,
        Icons.mic_none,
      ),
    ].where((skill) => skill.$2 != null);
    return SetupStage(
      header: const OnboardingStepHeader(step: 2),
      footer: NexLingoPrimaryButton(
        buttonKey: const Key('placementContinueToGoalButton'),
        onPressed: onContinue,
        loading: loading,
        icon: Icons.arrow_forward,
        label: l10n.placementContinueGoal,
      ),
      child: NexLingoLayeredContent(
        brandedHeader: true,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.setupAssessmentComplete,
              key: const Key('placementHeaderTitle'),
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              value?.message ?? l10n.setupResultBody,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SetupMetricGrid(
              children: [
                SetupMetricCard(
                  label: l10n.setupStartingLevel,
                  value: value?.cefrLevel ?? l10n.statusUnknown,
                  icon: Icons.flag_outlined,
                  valueKey: const Key('placementCefrLevelText'),
                ),
                if (value?.totalQuestions != null &&
                    value?.correctAnswers != null)
                  SetupMetricCard(
                    label: l10n.setupCorrectAnswers,
                    value: '${value!.correctAnswers}/${value.totalQuestions}',
                    icon: Icons.task_alt,
                  ),
              ],
            ),
            if (value?.cefrDescription?.trim().isNotEmpty ?? false) ...[
              const SizedBox(height: AppSpacing.space3),
              Text(value!.cefrDescription!),
            ],
            if (skills.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space6),
              Text(l10n.setupSkillOverview, style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.space3),
              SetupMetricGrid(
                children: [
                  for (final skill in skills)
                    SetupMetricCard(
                      label: skill.$1,
                      value: '${skill.$2}',
                      icon: skill.$3,
                    ),
                ],
              ),
            ],
            for (final section in [
              (l10n.placementStrengths, value?.strengths),
              (l10n.placementWeaknesses, value?.weaknesses),
            ])
              if (section.$2?.isNotEmpty ?? false) ...[
                const SizedBox(height: AppSpacing.space6),
                Text(section.$1, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.space2),
                for (final item in section.$2!)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.space2),
                    child: Text(item),
                  ),
              ],
          ],
        ),
      ),
    );
  }
}
