import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_audio_quality.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_detailed_feedback.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/content_match_banner.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_detailed_feedback_section.dart';

final class AssessmentResultCard extends StatelessWidget {
  const AssessmentResultCard({required this.result, this.onRetry, super.key});

  final AssessmentResult result;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.assessmentResultTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            _ScoreAndClassification(result: result),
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
              detailedFeedback: _renderableDetailedFeedback(result),
            ),
            const Divider(height: AppSpacing.xl),
            _TechnicalDetails(result: result),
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

PronunciationDetailedFeedback? _renderableDetailedFeedback(
  AssessmentResult result,
) {
  final feedback = result.detailedFeedback;
  if (result.scoreValid != false) {
    return feedback;
  }
  if (feedback?.phonemeAssessment?.available == true &&
      feedback!.words.any((word) => word.phonemes.isNotEmpty)) {
    return feedback;
  }
  return null;
}

final class _ScoreAndClassification extends StatelessWidget {
  const _ScoreAndClassification({required this.result});

  final AssessmentResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (result.scoreValid == false) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.pronunciationScore, style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.contentUnverifiable,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            audioQualityMessage(context, result.audioQuality?.status),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }
    final displayScore = result.finalScore ?? result.score;
    final displayClassification =
        result.finalClassification ?? result.classification;
    if (displayScore == null || displayClassification == null) {
      return Text(
        l10n.contentUnverifiable,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w800,
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(l10n.pronunciationScore, style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '$displayScore',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                l10n.pronunciationOverallResult,
                style: theme.textTheme.labelLarge,
                textAlign: TextAlign.end,
              ),
              const SizedBox(height: AppSpacing.xs),
              _ClassificationChip(classification: displayClassification),
            ],
          ),
        ),
      ],
    );
  }
}

final class _TechnicalDetails extends StatelessWidget {
  const _TechnicalDetails({required this.result});

  final AssessmentResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final detailedFeedback = result.detailedFeedback;
    final alignment = detailedFeedback?.alignment;

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
      title: Text(l10n.pronunciationTechnicalDetails),
      children: <Widget>[
        _DetailRow(label: l10n.targetSentence, value: result.targetText),
        _DetailRow(label: l10n.attemptId, value: result.attemptId),
        if (result.confidence case final confidence?)
          _DetailRow(label: l10n.confidence, value: _percentage(confidence)),
        if (result.contentMatch case final contentMatch?) ...<Widget>[
          _DetailRow(
            label: l10n.contentMatchVersion,
            value: contentMatch.version,
          ),
          _DetailRow(
            label: l10n.scoreStatusLabel,
            value: result.scoreStatus == null
                ? '-'
                : scoreStatusLabel(context, result.scoreStatus!),
          ),
          if (result.finalScore case final finalScore?)
            _DetailRow(label: l10n.finalScore, value: '$finalScore'),
          if (result.rawPronunciationScore case final rawScore?)
            _DetailRow(label: l10n.rawPronunciationScore, value: '$rawScore'),
          if (result.scoreValid case final scoreValid?)
            _BooleanDetailRow(label: l10n.scoreValid, value: scoreValid),
          _DetailRow(
            label: l10n.asrConfidence,
            value: _percentage(contentMatch.asrConfidence),
          ),
          _DetailRow(
            label: l10n.wordErrorRate,
            value: _percentage(contentMatch.wordErrorRate),
          ),
          _DetailRow(
            label: l10n.targetWordCoverage,
            value: _percentage(contentMatch.targetWordCoverage),
          ),
        ],
        if (result.audioQuality case final audioQuality?) ...<Widget>[
          _DetailRow(
            label: l10n.audioQualityVersion,
            value: audioQuality.version,
          ),
          _DetailRow(
            label: l10n.audioQualityStatusLabel,
            value: audioQualityStatusLabel(context, audioQuality.status),
          ),
          _DetailRow(
            label: l10n.audioDuration,
            value: '${audioQuality.durationMs} ms',
          ),
          _DetailRow(
            label: l10n.audioPeakAmplitude,
            value: audioQuality.peakAmplitude.toStringAsFixed(4),
          ),
          _DetailRow(
            label: l10n.audioRmsEnergy,
            value: audioQuality.rmsEnergy.toStringAsFixed(4),
          ),
          _DetailRow(
            label: l10n.audioNonSilentFrameRatio,
            value: _percentage(audioQuality.nonSilentFrameRatio),
          ),
          _DetailRow(
            label: l10n.audioDetectedSpeechRatio,
            value: _percentage(audioQuality.detectedSpeechRatio),
          ),
          _BooleanDetailRow(
            label: l10n.audioSpeechDetected,
            value: audioQuality.speechDetected,
          ),
        ],
        if (result.probabilities case final probabilities?) ...<Widget>[
          _DetailRow(
            label: l10n.probabilityWrong,
            value: _percentage(probabilities.wrong),
          ),
          _DetailRow(
            label: l10n.probabilityNearlyCorrect,
            value: _percentage(probabilities.nearlyCorrect),
          ),
          _DetailRow(
            label: l10n.probabilityCorrect,
            value: _percentage(probabilities.correct),
          ),
        ],
        _DetailRow(label: l10n.modelName, value: result.model.name),
        _DetailRow(label: l10n.modelVersion, value: result.model.version),
        _DetailRow(
          label: l10n.dataFreezeVersion,
          value: result.model.dataFreezeVersion,
        ),
        _DetailRow(
          label: l10n.scoreMappingVersion,
          value: result.model.scoreMappingVersion,
        ),
        if (detailedFeedback?.version case final version?)
          _DetailRow(label: l10n.detailedFeedbackVersion, value: version),
        if (detailedFeedback?.statusThresholdVersion case final threshold?)
          _DetailRow(
            label: l10n.detailedStatusThresholdVersion,
            value: threshold,
          ),
        if (alignment case final alignment?) ...<Widget>[
          _DetailRow(label: l10n.alignmentStatus, value: alignment.status),
          if (alignment.confidence case final confidence?)
            _DetailRow(
              label: l10n.pronunciationAlignmentConfidence,
              value: _percentage(confidence),
            ),
          if (alignment.modelName case final modelName?)
            _DetailRow(label: l10n.alignmentModelName, value: modelName),
          if (alignment.modelVersion case final modelVersion?)
            _DetailRow(label: l10n.alignmentModelVersion, value: modelVersion),
        ],
        if (detailedFeedback?.error case final error?) ...<Widget>[
          _DetailRow(label: l10n.failureCode, value: error.code),
          _DetailRow(label: l10n.failureMessage, value: error.message),
        ],
        _DetailRow(
          label: l10n.createdAt,
          value: _formatDate(context, result.createdAt),
        ),
      ],
    );
  }
}

final class _ClassificationChip extends StatelessWidget {
  const _ClassificationChip({required this.classification});

  final PronunciationClassification classification;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (label, color, icon) = switch (classification) {
      PronunciationClassification.wrong => (
        l10n.classificationWrong,
        theme.colorScheme.error,
        Icons.error_outline,
      ),
      PronunciationClassification.nearlyCorrect => (
        l10n.classificationNearlyCorrect,
        Colors.orange.shade800,
        Icons.adjust,
      ),
      PronunciationClassification.correct => (
        l10n.classificationCorrect,
        Colors.green.shade700,
        Icons.check_circle_outline,
      ),
    };

    return Chip(
      avatar: Icon(icon, size: 18, color: color),
      label: Text(label),
      side: BorderSide(color: color.withValues(alpha: 0.35)),
      labelStyle: theme.textTheme.labelLarge?.copyWith(color: color),
      backgroundColor: color.withValues(alpha: 0.08),
    );
  }
}

final class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 144,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: SelectableText(value)),
        ],
      ),
    );
  }
}

final class _BooleanDetailRow extends StatelessWidget {
  const _BooleanDetailRow({required this.label, required this.value});

  final String label;
  final bool value;

  @override
  Widget build(BuildContext context) {
    return _DetailRow(label: label, value: value ? 'true' : 'false');
  }
}

String _percentage(double value) => '${(value * 100).toStringAsFixed(1)}%';

String audioQualityStatusLabel(
  BuildContext context,
  AudioQualityStatus status,
) {
  final l10n = context.l10n;
  return switch (status) {
    AudioQualityStatus.validSpeech => l10n.audioQualityValidSpeech,
    AudioQualityStatus.tooShort => l10n.audioQualityTooShort,
    AudioQualityStatus.silence => l10n.audioQualitySilence,
    AudioQualityStatus.lowVolume => l10n.audioQualityLowVolume,
    AudioQualityStatus.insufficientSpeech =>
      l10n.audioQualityInsufficientSpeech,
    AudioQualityStatus.invalidAudio => l10n.audioQualityInvalidAudio,
  };
}

String audioQualityMessage(BuildContext context, AudioQualityStatus? status) {
  final l10n = context.l10n;
  return switch (status) {
    AudioQualityStatus.tooShort => l10n.audioQualityTooShortMessage,
    AudioQualityStatus.lowVolume => l10n.audioQualityLowVolumeMessage,
    AudioQualityStatus.insufficientSpeech => l10n.audioQualityRetryMessage,
    AudioQualityStatus.invalidAudio => l10n.audioQualityInvalidAudioMessage,
    _ => l10n.audioQualityRetryMessage,
  };
}

String _formatDate(BuildContext context, DateTime value) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMd(locale).add_jm().format(value.toLocal());
}
