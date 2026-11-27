import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';
import 'package:nexlingo/features/ai_tutor/presentation/navigation/tutor_presentation.dart';
import 'package:nexlingo/shared/widgets/learning_artwork.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../domain/skill_exercise.dart';
import 'exercise_presentation.dart';

final class ExerciseResultView extends StatelessWidget {
  const ExerciseResultView({required this.result, super.key});
  final ExerciseResult result;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NexLingoCard(
          key: const Key('exerciseResultSummary'),
          level: NexLingoCardLevel.featured,
          color: context.appColors.primarySubtle,
          border: BorderSide(
            color: context.appColors.selectedBorder.withValues(alpha: .5),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        exerciseSkillLabel(context, result.skill),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    const LearningArt(
                      LearningArtwork.assignment,
                      size: AppSpacing.space10,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space1),
                Text(result.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.space4),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.space5,
                  runSpacing: AppSpacing.space3,
                  children: [
                    Text(
                      '${result.score}/100',
                      style: theme.textTheme.displayLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                      key: const Key('exerciseResultScore'),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ResultMetric(
                          icon: Icons.check_circle_outline_rounded,
                          text: l.rlgCorrectCount(
                            result.correctCount,
                            result.totalCount,
                          ),
                          color: context.appColors.success,
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        _ResultMetric(
                          icon: Icons.schedule_rounded,
                          text: l.rlgDuration(result.seconds),
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (result.passage?.trim().isNotEmpty == true) ...[
          const SizedBox(height: AppSpacing.space4),
          _ResultSource(
            title: l.rlgPassage,
            text: result.passage!,
            icon: Icons.article_outlined,
          ),
        ],
        if (result.skill == ExerciseSkill.listening &&
            result.transcript?.trim().isNotEmpty == true) ...[
          const SizedBox(height: AppSpacing.space4),
          _ResultSource(
            title: l.rlgTranscript,
            text: result.transcript!,
            icon: Icons.headphones_outlined,
          ),
        ],
        if (result.items.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space5),
          _AnswerReview(
            key: ValueKey(result.attemptId),
            items: result.items,
            attemptId: result.attemptId,
          ),
        ],
      ],
    );
  }
}

final class _AnswerReview extends StatefulWidget {
  const _AnswerReview({
    required this.items,
    required this.attemptId,
    super.key,
  });
  final List<ExerciseItemResult> items;
  final int attemptId;

  @override
  State<_AnswerReview> createState() => _AnswerReviewState();
}

final class _AnswerReviewState extends State<_AnswerReview> {
  int? selectedId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    final current =
        widget.items.where((r) => r.item.id == selectedId).firstOrNull ??
        widget.items.where((r) => r.item.position == 1).firstOrNull ??
        widget.items.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l.rlgAnswerReview, style: theme.textTheme.titleMedium),
        ),
        const SizedBox(height: AppSpacing.space3),
        Wrap(
          spacing: AppSpacing.space2,
          runSpacing: AppSpacing.space2,
          children: [
            for (final result in widget.items)
              Builder(
                builder: (context) {
                  final selected = result.item.id == current.item.id;
                  final color = result.correct
                      ? context.appColors.success
                      : theme.colorScheme.error;
                  final status = result.correct
                      ? l.rlgCorrectStatus
                      : l.rlgReviewNeeded;
                  final label =
                      '${l.rlgQuestion(result.item.position)}, $status';
                  return Semantics(
                    selected: selected,
                    label: label,
                    child: Tooltip(
                      message: label,
                      excludeFromSemantics: true,
                      child: OutlinedButton(
                        key: ValueKey('result-question-${result.item.id}'),
                        onPressed: () {
                          if (!selected) {
                            setState(() => selectedId = result.item.id);
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.square(48),
                          padding: const EdgeInsets.all(AppSpacing.space2),
                          foregroundColor: color,
                          backgroundColor: color.withValues(
                            alpha: selected ? .16 : .06,
                          ),
                          side: BorderSide(
                            color: selected
                                ? theme.colorScheme.primary
                                : color.withValues(alpha: .3),
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: ExcludeSemantics(
                          child: Text('${result.item.position}'),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.space4),
        _QuestionResult(result: current),
        if (widget.attemptId > 0 && current.item.id > 0)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('askTutorAboutQuestion'),
              onPressed: () => context.push(
                TutorLocations.create(
                  questionContext: TutorQuestionContext(
                    attemptId: widget.attemptId,
                    itemId: current.item.id,
                  ),
                ),
              ),
              icon: const Icon(Icons.auto_awesome_outlined),
              label: Text(l.tutorAskQuestion),
            ),
          ),
      ],
    );
  }
}

final class _QuestionResult extends StatelessWidget {
  const _QuestionResult({required this.result});
  final ExerciseItemResult result;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context), r = result;
    final color = r.correct
        ? context.appColors.success
        : theme.colorScheme.error;
    final answer = _answer(context, r.item, r.answer);
    final expected = _answer(context, r.item, r.expected);
    return NexLingoCard(
      key: ValueKey('exerciseQuestionResult-${r.item.id}'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space2,
              children: [
                Text(
                  l.rlgQuestion(r.item.position),
                  style: theme.textTheme.titleSmall,
                ),
                _ResultMetric(
                  icon: r.correct
                      ? Icons.check_circle_outline_rounded
                      : Icons.error_outline_rounded,
                  text: r.correct ? l.rlgCorrectStatus : l.rlgReviewNeeded,
                  color: color,
                ),
              ],
            ),
            if (r.item.prompt.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space3),
              SelectableText(
                r.item.prompt,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.space3),
            _AnswerValue(label: l.rlgSelected, value: answer, color: color),
            if (!r.correct || answer != expected) ...[
              const SizedBox(height: AppSpacing.space3),
              _AnswerValue(
                label: l.rlgExpected,
                value: expected,
                color: context.appColors.success,
              ),
            ],
            if (r.explanation?.trim().isNotEmpty == true) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.space3),
                child: Divider(height: 1),
              ),
              _ResultMetric(
                icon: Icons.lightbulb_outline_rounded,
                text: l.rlgExplanation,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: AppSpacing.space2),
              SelectableText(r.explanation!, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}

final class _AnswerValue extends StatelessWidget {
  const _AnswerValue({
    required this.label,
    required this.value,
    required this.color,
  });
  final String label, value;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: BorderDirectional(
        start: BorderSide(color: color.withValues(alpha: .5), width: 2),
      ),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.only(start: AppSpacing.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: AppSpacing.space1),
          SelectableText(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

final class _ResultMetric extends StatelessWidget {
  const _ResultMetric({
    required this.icon,
    required this.text,
    required this.color,
  });
  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ExcludeSemantics(
        child: Icon(icon, size: AppMetrics.iconSmall, color: color),
      ),
      const SizedBox(width: AppSpacing.space2),
      Flexible(
        child: Text(
          text,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: color),
        ),
      ),
    ],
  );
}

final class _ResultSource extends StatelessWidget {
  const _ResultSource({
    required this.title,
    required this.text,
    required this.icon,
  });
  final String title, text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => NexLingoCard(
    child: Theme(
      data: Theme.of(context).copyWith(
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          0,
          AppSpacing.space4,
          AppSpacing.space4,
        ),
        shape: const Border(),
        collapsedShape: const Border(),
        leading: Icon(
          icon,
          size: AppMetrics.iconSmall,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleSmall),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SelectableText(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    ),
  );
}

final class ExerciseResultSkeleton extends StatelessWidget {
  const ExerciseResultSkeleton({super.key});
  @override
  Widget build(BuildContext context) => NexLingoSkeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const NexLingoCard(
          level: NexLingoCardLevel.featured,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SkeletonLine(fraction: .3),
                SizedBox(height: 16),
                SkeletonLine(fraction: .8),
                SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: SkeletonBox(height: 40)),
                    SizedBox(width: 24),
                    Expanded(child: SkeletonBox(height: 48)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const SkeletonLine(fraction: .5),
        const SizedBox(height: 12),
        Wrap(
          spacing: AppSpacing.space2,
          runSpacing: AppSpacing.space2,
          children: [
            for (var i = 0; i < 6; i++)
              const SkeletonBox(width: 48, height: 48),
          ],
        ),
        const SizedBox(height: 16),
        const NexLingoCard(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SkeletonLine(fraction: .35),
                SizedBox(height: 16),
                SkeletonLine(),
                SizedBox(height: 16),
                SkeletonBox(height: 48),
                SizedBox(height: 12),
                SkeletonLine(fraction: .7),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

String _answer(BuildContext context, ExerciseItem item, String value) {
  if (item.type == ExerciseItemType.trueFalse) {
    return switch (value) {
      'TRUE' => context.l10n.rlgTrue,
      'FALSE' => context.l10n.rlgFalse,
      'NOT_GIVEN' => context.l10n.rlgNotGiven,
      _ => value,
    };
  }
  if (item.type == ExerciseItemType.matching) {
    return value
        .split(',')
        .map((pair) {
          final keys = pair.trim().split('-');
          if (keys.length != 2) return pair;
          final left = item.left.where((o) => o.key == keys[0]).firstOrNull;
          final right = item.right.where((o) => o.key == keys[1]).firstOrNull;
          return left == null || right == null
              ? pair
              : '${left.text}: ${right.text}';
        })
        .join('\n');
  }
  return item.options.where((o) => o.key == value).firstOrNull?.text ?? value;
}
