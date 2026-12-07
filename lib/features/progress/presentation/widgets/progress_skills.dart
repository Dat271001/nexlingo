import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/learner_profile.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/shared/widgets/nexlingo_bottom_sheet.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';
import '../progress_presentation.dart';

const progressSkills = [
  LearnerSkillType.vocabulary,
  LearnerSkillType.pronunciation,
  LearnerSkillType.speaking,
  LearnerSkillType.listening,
  LearnerSkillType.reading,
  LearnerSkillType.grammar,
];

IconData progressSkillIcon(LearnerSkillType skill) => switch (skill) {
  LearnerSkillType.vocabulary => CupertinoIcons.square_stack,
  LearnerSkillType.pronunciation => CupertinoIcons.mic,
  LearnerSkillType.speaking => CupertinoIcons.chat_bubble,
  LearnerSkillType.reading => CupertinoIcons.doc_text,
  LearnerSkillType.listening => CupertinoIcons.headphones,
  LearnerSkillType.grammar => CupertinoIcons.textformat_abc,
  LearnerSkillType.writing => CupertinoIcons.pencil,
  LearnerSkillType.unknown => CupertinoIcons.question_circle,
};

String? progressSkillRoute(LearnerSkillType skill) => switch (skill) {
  LearnerSkillType.vocabulary => AppRoutes.progressVocabulary,
  LearnerSkillType.pronunciation => AppRoutes.progressPronunciation,
  LearnerSkillType.speaking => AppRoutes.speakingHistory,
  LearnerSkillType.writing => null,
  _ => null,
};

final class ProgressSkills extends StatelessWidget {
  const ProgressSkills({required this.profile, super.key});
  final LearnerProfile profile;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns =
          constraints.maxWidth < 340 ||
              MediaQuery.textScalerOf(context).scale(14) > 20
          ? 1
          : 2;
      return Column(
        children: [
          for (var i = 0; i < progressSkills.length; i += columns)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space3),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (
                      var j = i;
                      j < i + columns && j < progressSkills.length;
                      j++
                    ) ...[
                      if (j > i) const SizedBox(width: AppSpacing.space3),
                      Expanded(
                        child: _SkillTile(
                          type: progressSkills[j],
                          skill: profile.skills
                              .where((s) => s.skill == progressSkills[j])
                              .firstOrNull,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}

final class _SkillTile extends StatelessWidget {
  const _SkillTile({required this.type, this.skill});
  final LearnerSkillType type;
  final LearnerSkill? skill;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    final appColors = context.appColors;
    final score = progressScore(skill?.mastery);
    final practiced = skill?.source == LearnerEvidenceSource.practice;
    final accent = theme.colorScheme.primary;
    final trendColor = switch (skill?.trend) {
      LearnerTrend.up => appColors.success,
      LearnerTrend.down => theme.colorScheme.error,
      _ => accent,
    };
    return NexLingoCard(
      key: Key('progressSkill-${type.name}'),
      color: Color.alphaBlend(
        accent.withValues(alpha: .035),
        theme.colorScheme.surface,
      ),
      border: BorderSide(
        color: theme.colorScheme.outlineVariant.withValues(alpha: .75),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.large),
        onTap: () => showNexLingoBottomSheet<void>(
          context: context,
          builder: (sheetContext) => _SkillDetails(
            type: type,
            skill: skill,
            onOpen: progressSkillRoute(type) == null
                ? null
                : () {
                    Navigator.pop(sheetContext);
                    context.push(progressSkillRoute(type)!);
                  },
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: ExcludeSemantics(
                      child: Icon(
                        progressSkillIcon(type),
                        size: 17,
                        color: accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Expanded(
                    child: Text(
                      progressSkillName(context, type),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: appColors.title,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (skill?.cefrLevel case final level?) ...[
                    const SizedBox(width: 6),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: .10),
                        borderRadius: BorderRadius.circular(AppRadius.small),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        child: Text(
                          level,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.space3),
              if (score != null) ...[
                Text(
                  '${progressNumber(context, score)} / 100',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: appColors.title,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.space2),
                LinearProgressIndicator(
                  value: score / 100,
                  minHeight: 5,
                  color: accent,
                  backgroundColor: appColors.progressSoft.withValues(
                    alpha: .45,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ] else
                Text(
                  l.progressNoData,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: appColors.muted,
                  ),
                ),
              const SizedBox(height: AppSpacing.space3),
              if (skill != null)
                Text(
                  _source(context, skill!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: appColors.muted,
                  ),
                ),
              if (practiced && skill!.trend != LearnerTrend.unknown) ...[
                const SizedBox(height: AppSpacing.space2),
                Row(
                  children: [
                    Icon(
                      switch (skill!.trend) {
                        LearnerTrend.up => Icons.trending_up,
                        LearnerTrend.down => Icons.trending_down,
                        _ => Icons.trending_flat,
                      },
                      size: 18,
                      color: trendColor,
                    ),
                    const SizedBox(width: AppSpacing.space1),
                    Flexible(
                      child: Text(
                        switch (skill!.trend) {
                          LearnerTrend.up => l.progressUp,
                          LearnerTrend.down => l.progressDown,
                          _ => l.progressStable,
                        },
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: trendColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _source(BuildContext context, LearnerSkill skill) =>
    switch (skill.source) {
      LearnerEvidenceSource.placement => context.l10n.progressPlacementSource,
      LearnerEvidenceSource.practice => context.l10n.progressPracticeSource,
      LearnerEvidenceSource.unknown => context.l10n.progressNoData,
    };

final class _SkillDetails extends StatelessWidget {
  const _SkillDetails({required this.type, this.skill, this.onOpen});
  final LearnerSkillType type;
  final LearnerSkill? skill;
  final VoidCallback? onOpen;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    final score = progressScore(skill?.mastery),
        recent = progressScore(skill?.recentScore);
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        key: const Key('progressSkillSheet'),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .82,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space5,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      progressSkillName(context, type),
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    key: const Key('progressSkillSheetClose'),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.space5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.space5),
                      decoration: BoxDecoration(
                        color: Color.alphaBlend(
                          theme.colorScheme.primary.withValues(alpha: .07),
                          theme.colorScheme.surface,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.xLarge),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l.progressMastery,
                                  style: theme.textTheme.labelLarge,
                                ),
                              ),
                              if (skill?.cefrLevel case final level?)
                                Text(
                                  level,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.space3),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: score == null
                                      ? l.progressNoData
                                      : progressNumber(context, score),
                                  style: score == null
                                      ? theme.textTheme.titleMedium
                                      : theme.textTheme.headlineLarge?.copyWith(
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                ),
                                if (score != null)
                                  const TextSpan(text: ' / 100'),
                              ],
                            ),
                            style: theme.textTheme.bodyMedium,
                          ),
                          if (score != null) ...[
                            const SizedBox(height: AppSpacing.space3),
                            LinearProgressIndicator(
                              value: score / 100,
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              semanticsLabel: l.progressMastery,
                            ),
                          ],
                          if (skill case final item?) ...[
                            const SizedBox(height: AppSpacing.space3),
                            Text(
                              _source(context, item),
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (skill case final item?) ...[
                      if (recent != null || item.evidenceCount != null) ...[
                        const SizedBox(height: AppSpacing.space5),
                        LayoutBuilder(
                          builder: (context, box) {
                            final stacked =
                                box.maxWidth < 300 ||
                                MediaQuery.textScalerOf(context).scale(14) > 20;
                            final metrics = [
                              if (recent != null)
                                _EvidenceMetric(
                                  icon: Icons.insights_rounded,
                                  label: l.progressRecentScore,
                                  value:
                                      '${progressNumber(context, recent)} / 100',
                                ),
                              if (item.evidenceCount != null)
                                _EvidenceMetric(
                                  key: const Key('progressEvidenceCount'),
                                  icon: Icons.fact_check_outlined,
                                  label: l.progressEvidenceLabel,
                                  value: '${item.evidenceCount}',
                                ),
                            ];
                            return Flex(
                              direction: stacked
                                  ? Axis.vertical
                                  : Axis.horizontal,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (var i = 0; i < metrics.length; i++) ...[
                                  if (i > 0)
                                    const SizedBox(width: 20, height: 16),
                                  if (stacked)
                                    metrics[i]
                                  else
                                    Expanded(child: metrics[i]),
                                ],
                              ],
                            );
                          },
                        ),
                      ],
                      if (item.lastPracticedAt != null) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: AppSpacing.space4,
                          ),
                          child: Divider(height: 1),
                        ),
                        _EvidenceMetric(
                          icon: Icons.calendar_today_outlined,
                          label: l.progressLastPracticeLabel,
                          value: progressDate(context, item.lastPracticedAt!),
                        ),
                      ],
                      if ((item.confidence != null && item.confidence! < .3) ||
                          (item.source == LearnerEvidenceSource.practice &&
                              (item.evidenceCount ?? 0) <= 1)) ...[
                        const SizedBox(height: AppSpacing.space5),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.space3),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(
                              alpha: .04,
                            ),
                            borderRadius: BorderRadius.circular(
                              AppRadius.medium,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 20,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: AppSpacing.space2),
                              Expanded(
                                child: Text(
                                  l.progressLowEvidence,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
            if (onOpen != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space5,
                  0,
                  AppSpacing.space5,
                  AppSpacing.space4,
                ),
                child: FilledButton.icon(
                  key: const Key('progressSkillSheetReport'),
                  onPressed: onOpen,
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                  label: Text(l.progressOpenReport),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

final class _EvidenceMetric extends StatelessWidget {
  const _EvidenceMetric({
    required this.icon,
    required this.label,
    required this.value,
    super.key,
  });
  final IconData icon;
  final String label, value;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: theme.colorScheme.primary),
            const SizedBox(width: AppSpacing.space2),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space2),
        Text(value, style: theme.textTheme.titleMedium),
      ],
    );
  }
}
