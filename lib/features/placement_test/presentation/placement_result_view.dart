import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/placement_test/domain/entities/assessment_skill_result.dart';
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
        value?.skills['VOCABULARY']?.score ?? value?.vocabScore,
        Icons.menu_book_outlined,
        value?.skills['VOCABULARY'],
      ),
      (
        l10n.goalSurveyFocusSkillGrammar,
        value?.skills['GRAMMAR']?.score ?? value?.grammarScore,
        Icons.spellcheck,
        value?.skills['GRAMMAR'],
      ),
      (
        l10n.goalSurveyFocusSkillReading,
        value?.skills['READING']?.score ?? value?.readingScore,
        Icons.article_outlined,
        value?.skills['READING'],
      ),
      (
        l10n.goalSurveyFocusSkillListening,
        value?.skills['LISTENING']?.score ?? value?.listeningScore,
        Icons.headphones_outlined,
        value?.skills['LISTENING'],
      ),
      (
        l10n.goalSurveyFocusSkillPronunciation,
        value?.skills['PRONUNCIATION']?.score ?? value?.pronunciationScore,
        Icons.mic_none,
        value?.skills['PRONUNCIATION'],
      ),
    ].where((skill) => skill.$2 != null || skill.$4?.cefr != null).toList();
    final disclaimer = value?.assessmentDisclaimer?.trim();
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
                  label: value?.isBayesian == true
                      ? l10n.assessmentEstimatedProficiency
                      : l10n.setupStartingLevel,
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.school_outlined,
                    size: 18,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Expanded(
                    child: Text(
                      value!.cefrDescription!,
                      key: const Key('placementLevelDescription'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (skills.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space6),
              Text(l10n.setupSkillOverview, style: theme.textTheme.titleMedium),
              Text(l10n.assessmentSkillScore, style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.space3),
              _SkillOverview(skills: skills),
            ],
            if ((disclaimer?.isNotEmpty ?? false) ||
                value?.isBayesian == true) ...[
              const SizedBox(height: AppSpacing.space4),
              Text(
                disclaimer?.isNotEmpty == true
                    ? disclaimer!
                    : l10n.assessmentEstimateDisclaimer,
                key: const Key('assessmentDisclaimer'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (value != null &&
                (value.strengths.isNotEmpty ||
                    value.weaknesses.isNotEmpty)) ...[
              const SizedBox(height: AppSpacing.space6),
              Text(
                l10n.placementFeedbackOverview,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.space3),
              _FeedbackTable(
                strengths: value.strengths,
                focus: value.weaknesses,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _SkillOverview extends StatelessWidget {
  const _SkillOverview({required this.skills});
  final List<(String, int?, IconData, AssessmentSkillResult?)> skills;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final scaledLabel = MediaQuery.textScalerOf(context).scale(12);
        final detailed = skills.any((skill) => skill.$4?.cefr != null);
        final columns = detailed
            ? (constraints.maxWidth / scaledLabel < 24 ? 1 : 2)
            : (constraints.maxWidth / scaledLabel < 20 ? 2 : 3);
        return Column(
          key: const Key('placementSkillOverview'),
          children: [
            for (var start = 0; start < skills.length; start += columns) ...[
              if (start > 0) const SizedBox(height: AppSpacing.space2),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var column = 0; column < columns; column++) ...[
                      if (column > 0) const SizedBox(width: AppSpacing.space2),
                      Expanded(
                        child: start + column >= skills.length
                            ? const SizedBox.shrink()
                            : Container(
                                key: ValueKey(
                                  'placementSkill-${start + column}',
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.space1,
                                  vertical: AppSpacing.space3,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primaryContainer
                                      .withValues(alpha: .3),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.small,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Icon(
                                      skills[start + column].$3,
                                      size: 20,
                                      color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(height: AppSpacing.space2),
                                    if (skills[start + column].$2 != null)
                                      Text(
                                        '${skills[start + column].$2}/100',
                                        style: theme.textTheme.titleLarge,
                                      ),
                                    const SizedBox(height: AppSpacing.space1),
                                    Text(
                                      skills[start + column].$1,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                    if (skills[start + column].$4?.cefr
                                        case final cefr?) ...[
                                      const SizedBox(height: AppSpacing.space2),
                                      Text(
                                        cefr,
                                        style: theme.textTheme.labelLarge,
                                      ),
                                    ],
                                    if (skills[start + column]
                                            .$4
                                            ?.estimatedProbability
                                        case final probability?) ...[
                                      const SizedBox(height: AppSpacing.space1),
                                      Text(
                                        context.l10n
                                            .assessmentEstimatedProbability(
                                              (probability * 100).round(),
                                            ),
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

final class _FeedbackTable extends StatelessWidget {
  const _FeedbackTable({required this.strengths, required this.focus});
  final List<String> strengths, focus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final sections = [
      if (strengths.isNotEmpty) (l.placementStrengths, strengths, 'strengths'),
      if (focus.isNotEmpty) (l.placementFocusAreas, focus, 'focus'),
    ];
    Widget heading(String title) => Padding(
      padding: const EdgeInsets.all(AppSpacing.space3),
      child: Text(
        title,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
    Widget content(List<String> items, String id) => Padding(
      key: ValueKey('placementFeedback-$id'),
      padding: const EdgeInsets.all(AppSpacing.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.space3),
            Text(
              items[i],
              style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
            ),
          ],
        ],
      ),
    );
    final headerDecoration = BoxDecoration(
      color: theme.colorScheme.primaryContainer.withValues(alpha: .3),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked =
            constraints.maxWidth / MediaQuery.textScalerOf(context).scale(12) <
            16;
        return Table(
          key: const Key('placementFeedbackTable'),
          border: TableBorder.all(color: theme.colorScheme.outlineVariant),
          defaultVerticalAlignment: TableCellVerticalAlignment.top,
          children: stacked
              ? [
                  for (final section in sections) ...[
                    TableRow(
                      decoration: headerDecoration,
                      children: [heading(section.$1)],
                    ),
                    TableRow(children: [content(section.$2, section.$3)]),
                  ],
                ]
              : [
                  TableRow(
                    decoration: headerDecoration,
                    children: [
                      for (final section in sections) heading(section.$1),
                    ],
                  ),
                  TableRow(
                    children: [
                      for (final section in sections)
                        content(section.$2, section.$3),
                    ],
                  ),
                ],
        );
      },
    );
  }
}
