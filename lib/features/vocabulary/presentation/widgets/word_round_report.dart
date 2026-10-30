import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../../domain/entities/word_round.dart';
import 'vocabulary_widgets.dart';
import 'word_round_widgets.dart';

final class WordRoundReportSkeleton extends StatelessWidget {
  const WordRoundReportSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const NexLingoSkeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkeletonBox(height: 180),
        SizedBox(height: AppSpacing.space6),
        SkeletonLine(fraction: .5),
        SizedBox(height: AppSpacing.space4),
        SkeletonBox(height: 64),
        SizedBox(height: AppSpacing.space3),
        SkeletonBox(height: 64),
        SizedBox(height: AppSpacing.space3),
        SkeletonBox(height: 64),
        SizedBox(height: AppSpacing.space3),
        SkeletonBox(height: 64),
      ],
    ),
  );
}

final class WordRoundReport extends StatelessWidget {
  const WordRoundReport({required this.round, super.key});
  final WordRound round;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final metrics = [
      (
        Icons.check_circle_outline,
        '${round.correctCount}/4',
        l.vocabAccuracy,
        context.appColors.success,
      ),
      (
        Icons.bolt_rounded,
        '+${round.xpEarned} XP',
        l.roundExperience,
        context.appColors.warning,
      ),
      (
        Icons.timer_outlined,
        '${round.durationSeconds}s',
        l.vocabDuration,
        colors.primary,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const Key('roundSummaryReport'),
          padding: const EdgeInsets.all(AppSpacing.space4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.large),
            border: Border.all(color: colors.outlineVariant),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color.alphaBlend(
                  colors.primary.withValues(alpha: .08),
                  colors.surface,
                ),
                colors.surface,
                Color.alphaBlend(
                  context.appColors.warning.withValues(alpha: .08),
                  colors.surface,
                ),
              ],
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox.square(
                    dimension: 72,
                    child: NexLingoMascot(
                      state: NexLingoMascotState.celebrating,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.roundCompleted,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space1),
                        Text(round.word, style: theme.textTheme.titleLarge),
                        if (round.score != null)
                          Text(
                            '${round.score}/100',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: colors.primary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.space3),
                child: Divider(height: 1),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final largeText =
                      MediaQuery.textScalerOf(context).scale(14) > 19;
                  final columns = largeText && constraints.maxWidth < 500
                      ? 2
                      : 3;
                  final width =
                      (constraints.maxWidth -
                          AppSpacing.space2 * (columns - 1)) /
                      columns;
                  return Wrap(
                    spacing: AppSpacing.space2,
                    runSpacing: AppSpacing.space2,
                    children: [
                      for (final metric in metrics)
                        SizedBox(
                          width: width,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.space2,
                              vertical: AppSpacing.space3,
                            ),
                            decoration: BoxDecoration(
                              color: Color.alphaBlend(
                                metric.$4.withValues(alpha: .07),
                                colors.surface,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppRadius.medium,
                              ),
                              border: Border.all(
                                color: metric.$4.withValues(alpha: .16),
                              ),
                            ),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: metric.$4.withValues(
                                    alpha: .12,
                                  ),
                                  child: Icon(
                                    metric.$1,
                                    color: metric.$4,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.space2),
                                Text(
                                  metric.$2,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: metric.$4,
                                  ),
                                ),
                                Text(
                                  metric.$3,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        Card(
          key: const Key('roundGameReport'),
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.roundGameBreakdown,
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    Text(
                      '${round.correctCount}/4',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: context.appColors.success,
                      ),
                    ),
                  ],
                ),
              ),
              for (var i = 0; i < round.answered.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: Icon(
                    round.answered[i].correct == true
                        ? Icons.check_circle_outline
                        : Icons.cancel_outlined,
                    color: roundFeedbackColor(
                      context,
                      round.answered[i].correct == true,
                    ),
                    semanticLabel: round.answered[i].correct == true
                        ? l.vocabCorrect
                        : l.vocabIncorrect,
                  ),
                  title: Text(
                    vocabularyGameLabel(context, round.answered[i].type),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (round.learningStatus != null ||
            round.nextReviewAt != null ||
            round.topic != null) ...[
          const SizedBox(height: AppSpacing.space4),
          Container(
            padding: const EdgeInsets.all(AppSpacing.space4),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppRadius.large),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (round.learningStatus != null)
                  VocabularyStatusBadge(status: round.learningStatus!),
                if (round.nextReviewAt != null) ...[
                  const SizedBox(height: AppSpacing.space2),
                  Text(
                    '${l.vocabNextReview}: ${roundDate(context, round.nextReviewAt!)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
                if (round.topic != null) RoundTopicProgress(round.topic!),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
