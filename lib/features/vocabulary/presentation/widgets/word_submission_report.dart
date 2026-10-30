import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../../domain/entities/vocabulary_models.dart';
import '../../domain/entities/word_assignment.dart';
import '../bloc/vocabulary_audio_cubit.dart';
import 'vocabulary_widgets.dart';
import 'word_round_widgets.dart';

final class WordSubmissionReport extends StatelessWidget {
  const WordSubmissionReport({
    required this.submission,
    required this.audio,
    required this.onOpenRound,
    super.key,
  });

  final WordSubmission submission;
  final VocabularyAudioCubit audio;
  final ValueChanged<int> onOpenRound;

  @override
  Widget build(BuildContext context) {
    final s = submission;
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final score = s.averageScore ?? s.overallScore;
    final graded = s.status == 'GRADED';
    final statusColor = graded
        ? roundFeedbackColor(context, true)
        : colors.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.space3,
          runSpacing: AppSpacing.space2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              roundSubmissionStatus(context, s.status),
              style: theme.textTheme.titleMedium?.copyWith(color: statusColor),
            ),
            if (s.submittedAt case final date?)
              Text(roundDate(context, date), style: theme.textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: AppSpacing.space4),
        _TeacherFeedback(submission: s, audio: audio),
        if (score != null ||
            s.wordCount != null ||
            s.durationSeconds != null) ...[
          const SizedBox(height: AppSpacing.space6),
          Text(l.roundPracticeResults, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.space3),
          Wrap(
            spacing: AppSpacing.space6,
            runSpacing: AppSpacing.space3,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (score != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Score(score: score, prominent: true),
                    Text(l.roundAverageScore, style: theme.textTheme.bodySmall),
                  ],
                ),
              if (s.wordCount != null || s.durationSeconds != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (s.wordCount case final count?)
                      _Meta(
                        icon: Icons.menu_book_outlined,
                        text: l.vocabWordCount(count),
                      ),
                    if (s.durationSeconds case final seconds?)
                      _Meta(
                        icon: Icons.schedule_rounded,
                        text: l.rlgDuration(seconds),
                      ),
                  ],
                ),
            ],
          ),
        ],
        if (s.words?.isNotEmpty ?? false) ...[
          const SizedBox(height: AppSpacing.space6),
          Text(l.roundSubmittedWords, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.space3),
          for (final word in s.words!)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space3),
              child: _SubmittedWordRow(
                word: word,
                onTap: () => onOpenRound(word.roundId),
              ),
            ),
        ],
      ],
    );
  }
}

final class _TeacherFeedback extends StatelessWidget {
  const _TeacherFeedback({required this.submission, required this.audio});
  final WordSubmission submission;
  final VocabularyAudioCubit audio;

  @override
  Widget build(BuildContext context) {
    final s = submission;
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final graded = s.status == 'GRADED';
    final comment = graded ? s.teacherComment?.trim() : null;
    final hasAudio = graded && (s.teacherAudioUrl?.trim().isNotEmpty ?? false);
    return Container(
      key: const Key('submissionTeacherFeedback'),
      padding: const EdgeInsets.all(AppSpacing.space4),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: .45),
        border: BorderDirectional(
          start: BorderSide(color: colors.primary, width: 3),
        ),
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.rate_review_outlined, color: colors.primary, size: 22),
              const SizedBox(width: AppSpacing.space2),
              Expanded(
                child: Text(
                  l.roundTeacherFeedback,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.primary,
                  ),
                ),
              ),
            ],
          ),
          if (graded && s.teacherScore != null) ...[
            const SizedBox(height: AppSpacing.space3),
            Wrap(
              spacing: AppSpacing.space3,
              runSpacing: AppSpacing.space1,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _Score(score: s.teacherScore!, prominent: true),
                Text(l.roundTeacherScore, style: theme.textTheme.bodySmall),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.space3),
          if (comment?.isNotEmpty ?? false)
            Text(
              comment!,
              key: const Key('submissionTeacherComment'),
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
            )
          else if (!hasAudio)
            Text(l.roundFeedbackPending, style: theme.textTheme.bodyMedium),
          if (graded && s.commentedAt != null) ...[
            const SizedBox(height: AppSpacing.space3),
            Text(
              roundDate(context, s.commentedAt!),
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (hasAudio) ...[
            const SizedBox(height: AppSpacing.space3),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: VocabularyAudioButton(
                audio: audio,
                actionKey: 'teacherAudio',
                label: l.roundListenFeedback,
                showLabel: true,
                url: s.teacherAudioUrl,
                tonal: true,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

final class _SubmittedWordRow extends StatelessWidget {
  const _SubmittedWordRow({required this.word, required this.onTap});
  final SubmittedWord word;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final review = word.wrongGameTypes
        .map((type) {
          final game = MiniGameType.values
              .where((g) => g.backendValue == type)
              .firstOrNull;
          return game == null ? type : vocabularyGameLabel(context, game);
        })
        .join(', ');
    return Material(
      key: ValueKey('submittedWord-${word.id}'),
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.small),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: AppSpacing.space3,
                      runSpacing: AppSpacing.space1,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(word.word, style: theme.textTheme.titleMedium),
                        _Score(score: word.score),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space1),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space2),
              Text(
                '${l.roundAttempts}: ${word.attempts}',
                style: theme.textTheme.bodySmall,
              ),
              if (review.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space2),
                Text(
                  '${l.roundNeedsReview}: $review',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
              if (word.completedAt case final date?) ...[
                const SizedBox(height: AppSpacing.space2),
                Text(
                  roundDate(context, date),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

final class _Score extends StatelessWidget {
  const _Score({required this.score, this.prominent = false});
  final num score;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = NumberFormat(
      '0.##',
      Localizations.localeOf(context).toLanguageTag(),
    ).format(score);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: value,
            style:
                (prominent
                        ? theme.textTheme.headlineSmall
                        : theme.textTheme.titleMedium)
                    ?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
          ),
          TextSpan(text: ' / 100', style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

final class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.space1),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: AppSpacing.space2),
        Flexible(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    ),
  );
}

final class WordSubmissionSkeleton extends StatelessWidget {
  const WordSubmissionSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const NexLingoSkeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkeletonLine(fraction: .6),
        SizedBox(height: AppSpacing.space4),
        SkeletonBox(height: 180),
        SizedBox(height: AppSpacing.space6),
        SkeletonLine(fraction: .5),
        SizedBox(height: AppSpacing.space3),
        SkeletonBox(height: 64),
        SizedBox(height: AppSpacing.space6),
        SkeletonBox(height: 100),
        SizedBox(height: AppSpacing.space3),
        SkeletonBox(height: 100),
      ],
    ),
  );
}
