import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

import '../../domain/entities/speaking_feedback.dart';
import '../../domain/entities/speaking_models.dart';

final class SpeakingReportView extends StatelessWidget {
  const SpeakingReportView({
    required this.session,
    required this.onRefresh,
    required this.onDone,
    this.onRetry,
    super.key,
  });
  final SpeakingSession session;
  final VoidCallback onRefresh, onDone;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final complete = session.status == SpeakingSessionStatus.completed;
    final evaluation = session.evaluation;
    final feedback = evaluation?.generalFeedback;
    Widget value(String label, Object? value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Text('$label: ${value ?? l.speakingNotAssessed}'),
    );
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text(l.speakingReport, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.lg),
        if (!complete) ...[
          Text(
            session.status == SpeakingSessionStatus.evaluationFailed
                ? l.speakingEvaluationFailed
                : l.speakingEvaluating,
          ),
          if (session.status == SpeakingSessionStatus.evaluating)
            const LinearProgressIndicator(),
          TextButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh),
            label: Text(l.speakingCheckStatus),
          ),
          if (onRetry != null)
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.replay),
              label: Text(l.speakingRetrySession),
            ),
        ] else ...[
          value(
            l.speakingTaskScore,
            session.taskCompletionScore == null
                ? null
                : '${session.taskCompletionScore}/100',
          ),
          value(l.speakingFluencyScore, session.fluencyScore),
          value(l.speakingIntonationScore, session.intonationScore),
          value(l.speakingXp, session.xpEarned),
          const Divider(),
          for (final criterion
              in evaluation?.criteria ?? const <SpeakingCriterion>[]) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                criterion.achieved == true
                    ? Icons.check_circle_outline
                    : Icons.radio_button_unchecked,
              ),
              title: Text(criterion.goal ?? l.speakingNotAssessed),
              subtitle: criterion.explanation == null
                  ? null
                  : Text(criterion.explanation!),
            ),
            if (criterion.evidence?.isNotEmpty == true)
              Text(criterion.evidence!),
          ],
          if (feedback?.strengths != null)
            value(l.speakingStrengths, feedback!.strengths),
          if (feedback?.weaknesses != null)
            value(l.speakingWeaknesses, feedback!.weaknesses),
          if (feedback?.overallFeedback != null)
            value(l.speakingFeedback, feedback!.overallFeedback),
          if (evaluation?.fluency?.wpm != null)
            value(l.speakingWpm, evaluation!.fluency!.wpm),
          if (evaluation?.fluency?.durationSeconds != null)
            value(l.speakingDuration, evaluation!.fluency!.durationSeconds),
          if (session.unsupportedContent) Text(l.speakingNotAssessed),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: onDone,
            icon: const Icon(Icons.done),
            label: Text(l.speakingDone),
          ),
        ],
      ],
    );
  }
}
