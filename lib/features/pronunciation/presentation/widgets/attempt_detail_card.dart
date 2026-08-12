import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/assessment_result_card.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_technical_details.dart';

final class AttemptDetailCard extends StatelessWidget {
  const AttemptDetailCard({required this.detail, super.key});

  final PronunciationAttemptDetail detail;

  @override
  Widget build(BuildContext context) {
    final model = detail.model;
    if (model != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (detail.dialogue != null ||
              detail.dialogueTurn != null) ...<Widget>[
            _AttemptDialogueContextCard(detail: detail),
            const SizedBox(height: AppSpacing.md),
          ],
          AssessmentResultCard(
            result: AssessmentResult(
              attemptId: detail.attemptId,
              targetText: detail.targetText,
              score: detail.score,
              classification: detail.classification,
              confidence: detail.confidence,
              probabilities: detail.probabilities,
              model: model,
              createdAt: detail.createdAt,
              detailedFeedback: detail.detailedFeedback,
              contentMatch: detail.contentMatch,
              audioQuality: detail.audioQuality,
              rawPronunciationScore: detail.rawPronunciationScore,
              rawPronunciationClassification:
                  detail.rawPronunciationClassification,
              rawPronunciationConfidence: detail.rawPronunciationConfidence,
              rawPronunciationProbabilities:
                  detail.rawPronunciationProbabilities,
              finalScore: detail.finalScore,
              finalClassification: detail.finalClassification,
              scoreValid: detail.scoreValid,
              scoreStatus: detail.scoreStatus,
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (detail.dialogue != null || detail.dialogueTurn != null) ...<Widget>[
          _AttemptDialogueContextCard(detail: detail),
          const SizedBox(height: AppSpacing.md),
        ],
        _FallbackAttemptDetailCard(detail: detail),
      ],
    );
  }
}

final class _AttemptDialogueContextCard extends StatelessWidget {
  const _AttemptDialogueContextCard({required this.detail});

  final PronunciationAttemptDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dialogue = detail.dialogue;
    final turn = detail.dialogueTurn;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: <Widget>[
            const Icon(Icons.forum_rounded),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                [
                  if (dialogue != null) 'Hội thoại: ${dialogue.title}',
                  if (turn != null)
                    'Lượt ${turn.orderIndex} · ${turn.speakerDisplayName}',
                ].join('\n'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _FallbackAttemptDetailCard extends StatelessWidget {
  const _FallbackAttemptDetailCard({required this.detail});

  final PronunciationAttemptDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(detail.targetText, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            Text(
              detail.failureMessage ?? l10n.assessmentUnavailable,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Divider(height: AppSpacing.xl),
            PronunciationTechnicalDetails(
              attemptId: detail.attemptId,
              targetText: detail.targetText,
              createdAt: detail.createdAt,
              contentReason: detail.failureCode,
              phonemeEvidenceSource:
                  detail.detailedFeedback?.phonemeAssessment?.method,
              extraRows: <PronunciationTechnicalDetailRow>[
                if (detail.failureMessage case final message?)
                  PronunciationTechnicalDetailRow(
                    label: l10n.failureMessage,
                    value: message,
                  ),
                if (detail.failureRetryable case final retryable?)
                  PronunciationTechnicalDetailRow(
                    label: l10n.retryable,
                    value: retryable ? 'true' : 'false',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
