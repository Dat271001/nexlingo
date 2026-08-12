import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_practice_context.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/content_match_banner.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_detailed_feedback_section.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_score_card.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_technical_details.dart';

final class AssessmentResultCard extends StatelessWidget {
  const AssessmentResultCard({required this.result, this.onRetry, super.key});

  final AssessmentResult result;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final displayScore = result.finalScore ?? result.score;
    final displayClassification =
        result.finalClassification ?? result.classification;
    final feedback = _detailedFeedbackForRendering(result);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.assessmentResultTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            if (result.practiceContext case final context?) ...<Widget>[
              _DialogueContextCard(context: context),
              const SizedBox(height: AppSpacing.md),
            ],
            _TargetSentenceCard(targetText: result.targetText),
            const SizedBox(height: AppSpacing.md),
            PronunciationScoreCard(
              score: result.scoreValid == false ? null : displayScore,
              classification: result.scoreValid == false
                  ? null
                  : displayClassification,
              scoreValid: result.scoreValid,
              audioQualityStatus: result.audioQuality?.status,
              contentStatus: result.contentMatch?.status,
            ),
            if (result.contentMatch != null ||
                result.scoreStatus != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              ContentMatchBanner(
                targetText: result.targetText,
                contentMatch: result.contentMatch,
                scoreStatus: result.scoreStatus,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            PronunciationDetailedFeedbackSection(
              targetText: result.targetText,
              detailedFeedback: feedback,
            ),
            const Divider(height: AppSpacing.xl),
            PronunciationTechnicalDetails(
              attemptId: result.attemptId,
              targetText: result.targetText,
              createdAt: result.createdAt,
              model: result.model,
              contentReason: result.contentMatch?.status.toApiString(),
              phonemeEvidenceSource:
                  result.detailedFeedback?.phonemeAssessment?.method,
              extraRows: _technicalRows(context, result),
            ),
            if (onRetry case final retry?) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: retry,
                  icon: const Icon(Icons.replay),
                  label: Text(l10n.retryExercise),
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _DialogueContextCard extends StatelessWidget {
  const _DialogueContextCard({required this.context});

  final PronunciationPracticeContext context;

  @override
  Widget build(BuildContext buildContext) {
    final theme = Theme.of(buildContext);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.forum_rounded),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              '${context.dialogueTitle ?? 'Hội thoại'} · Lượt ${context.turnOrder ?? '-'} · ${context.speakerDisplayName ?? ''}',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _TargetSentenceCard extends StatelessWidget {
  const _TargetSentenceCard({required this.targetText});

  final String targetText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.38),
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            context.l10n.targetSentence,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(targetText, style: theme.textTheme.titleLarge),
        ],
      ),
    );
  }
}

PronunciationDetailedFeedback? _detailedFeedbackForRendering(
  AssessmentResult result,
) {
  final feedback = result.detailedFeedback;
  if (feedback == null) {
    return null;
  }
  if (result.scoreValid != false) {
    return feedback;
  }
  if (feedback.phonemeAssessment?.available == true &&
      feedback.words.any((word) => word.phonemes.isNotEmpty)) {
    return feedback;
  }
  if (feedback.phonemeAssessment?.reason?.trim().isNotEmpty == true) {
    return feedback;
  }
  return null;
}

List<PronunciationTechnicalDetailRow> _technicalRows(
  BuildContext context,
  AssessmentResult result,
) {
  final l10n = context.l10n;
  final detailedFeedback = result.detailedFeedback;
  final alignment = detailedFeedback?.alignment;
  return <PronunciationTechnicalDetailRow>[
    if (result.confidence case final confidence?)
      PronunciationTechnicalDetailRow(
        label: l10n.confidence,
        value: _percentage(confidence),
      ),
    if (result.scoreStatus case final scoreStatus?)
      PronunciationTechnicalDetailRow(
        label: l10n.scoreStatusLabel,
        value: scoreStatusLabel(context, scoreStatus),
      ),
    if (result.finalScore case final finalScore?)
      PronunciationTechnicalDetailRow(
        label: l10n.finalScore,
        value: '$finalScore',
      ),
    if (result.rawPronunciationScore case final rawScore?)
      PronunciationTechnicalDetailRow(
        label: l10n.rawPronunciationScore,
        value: '$rawScore',
      ),
    if (result.scoreValid case final scoreValid?)
      PronunciationTechnicalDetailRow(
        label: l10n.scoreValid,
        value: scoreValid ? 'true' : 'false',
      ),
    if (result.contentMatch
        case final contentMatch?) ...<PronunciationTechnicalDetailRow>[
      PronunciationTechnicalDetailRow(
        label: l10n.contentMatchVersion,
        value: contentMatch.version,
      ),
      PronunciationTechnicalDetailRow(
        label: l10n.asrConfidence,
        value: _percentage(contentMatch.asrConfidence),
      ),
      PronunciationTechnicalDetailRow(
        label: l10n.wordErrorRate,
        value: _percentage(contentMatch.wordErrorRate),
      ),
      PronunciationTechnicalDetailRow(
        label: l10n.targetWordCoverage,
        value: _percentage(contentMatch.targetWordCoverage),
      ),
    ],
    if (result.audioQuality
        case final audioQuality?) ...<PronunciationTechnicalDetailRow>[
      PronunciationTechnicalDetailRow(
        label: l10n.audioQualityVersion,
        value: audioQuality.version,
      ),
      PronunciationTechnicalDetailRow(
        label: l10n.audioQualityStatusLabel,
        value: audioQuality.status.toApiString(),
      ),
      PronunciationTechnicalDetailRow(
        label: l10n.audioDuration,
        value: '${audioQuality.durationMs} ms',
      ),
    ],
    if (result.probabilities
        case final probabilities?) ...<PronunciationTechnicalDetailRow>[
      PronunciationTechnicalDetailRow(
        label: l10n.probabilityWrong,
        value: _percentage(probabilities.wrong),
      ),
      PronunciationTechnicalDetailRow(
        label: l10n.probabilityNearlyCorrect,
        value: _percentage(probabilities.nearlyCorrect),
      ),
      PronunciationTechnicalDetailRow(
        label: l10n.probabilityCorrect,
        value: _percentage(probabilities.correct),
      ),
    ],
    if (detailedFeedback?.version case final version?)
      PronunciationTechnicalDetailRow(
        label: l10n.detailedFeedbackVersion,
        value: version,
      ),
    if (detailedFeedback?.statusThresholdVersion case final threshold?)
      PronunciationTechnicalDetailRow(
        label: l10n.detailedStatusThresholdVersion,
        value: threshold,
      ),
    if (alignment case final alignment?) ...<PronunciationTechnicalDetailRow>[
      PronunciationTechnicalDetailRow(
        label: l10n.alignmentStatus,
        value: alignment.status,
      ),
      if (alignment.confidence case final confidence?)
        PronunciationTechnicalDetailRow(
          label: l10n.pronunciationAlignmentConfidence,
          value: _percentage(confidence),
        ),
      if (alignment.modelName case final modelName?)
        PronunciationTechnicalDetailRow(
          label: l10n.alignmentModelName,
          value: modelName,
        ),
      if (alignment.modelVersion case final modelVersion?)
        PronunciationTechnicalDetailRow(
          label: l10n.alignmentModelVersion,
          value: modelVersion,
        ),
    ],
    if (detailedFeedback?.error
        case final error?) ...<PronunciationTechnicalDetailRow>[
      PronunciationTechnicalDetailRow(
        label: l10n.failureCode,
        value: error.code,
      ),
      PronunciationTechnicalDetailRow(
        label: l10n.failureMessage,
        value: error.message,
      ),
    ],
  ];
}

String _percentage(double value) => '${(value * 100).toStringAsFixed(1)}%';
