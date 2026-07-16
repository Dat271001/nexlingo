import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_audio_quality.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/content_match_banner.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/pronunciation_detailed_feedback_section.dart';

final class AttemptDetailCard extends StatelessWidget {
  const AttemptDetailCard({required this.detail, super.key});

  final PronunciationAttemptDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Text(
                    detail.targetText,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Chip(label: Text(_statusLabel(context, detail.status))),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (detail.score case final score? when detail.scoreValid != false)
              _DetailRow(label: l10n.pronunciationScore, value: '$score'),
            if (detail.classification case final classification?
                when detail.scoreValid != false)
              _DetailRow(
                label: l10n.pronunciationOverallResult,
                value: _classificationLabel(context, classification),
              ),
            if (detail.scoreValid == false) ...<Widget>[
              _DetailRow(
                label: l10n.pronunciationOverallResult,
                value: l10n.contentUnverifiable,
              ),
              Text(
                _audioQualityMessage(context, detail.audioQuality?.status),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (detail.contentMatch != null ||
                detail.scoreStatus != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              ContentMatchBanner(
                targetText: detail.targetText,
                contentMatch: detail.contentMatch,
                scoreStatus: detail.scoreStatus,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            PronunciationDetailedFeedbackSection(
              targetText: detail.targetText,
              detailedFeedback: detail.scoreValid == false
                  ? null
                  : detail.detailedFeedback,
            ),
            const Divider(height: AppSpacing.xl),
            _AttemptTechnicalDetails(detail: detail),
          ],
        ),
      ),
    );
  }
}

final class _AttemptTechnicalDetails extends StatelessWidget {
  const _AttemptTechnicalDetails({required this.detail});

  final PronunciationAttemptDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final detailedFeedback = detail.detailedFeedback;
    final alignment = detailedFeedback?.alignment;

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
      title: Text(l10n.pronunciationTechnicalDetails),
      children: <Widget>[
        _DetailRow(label: l10n.attemptId, value: detail.attemptId),
        if (detail.exerciseId case final exerciseId?)
          _DetailRow(label: l10n.pronunciationExercises, value: exerciseId),
        if (detail.confidence case final confidence?)
          _DetailRow(label: l10n.confidence, value: _percentage(confidence)),
        if (detail.contentMatch case final contentMatch?) ...<Widget>[
          _DetailRow(
            label: l10n.contentMatchVersion,
            value: contentMatch.version,
          ),
          if (detail.scoreStatus case final scoreStatus?)
            _DetailRow(
              label: l10n.scoreStatusLabel,
              value: scoreStatusLabel(context, scoreStatus),
            ),
          if (detail.finalScore case final finalScore?)
            _DetailRow(label: l10n.finalScore, value: '$finalScore'),
          if (detail.rawPronunciationScore case final rawScore?)
            _DetailRow(label: l10n.rawPronunciationScore, value: '$rawScore'),
          if (detail.scoreValid case final scoreValid?)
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
        if (detail.audioQuality case final audioQuality?) ...<Widget>[
          _DetailRow(
            label: l10n.audioQualityVersion,
            value: audioQuality.version,
          ),
          _DetailRow(
            label: l10n.audioQualityStatusLabel,
            value: _audioQualityStatusLabel(context, audioQuality.status),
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
        if (detail.probabilities case final probabilities?) ...<Widget>[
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
        if (detail.model case final model?) ...<Widget>[
          _DetailRow(label: l10n.modelName, value: model.name),
          _DetailRow(label: l10n.modelVersion, value: model.version),
          _DetailRow(
            label: l10n.dataFreezeVersion,
            value: model.dataFreezeVersion,
          ),
          _DetailRow(
            label: l10n.scoreMappingVersion,
            value: model.scoreMappingVersion,
          ),
        ],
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
        if (detail.failureCode case final failureCode?)
          _DetailRow(label: l10n.failureCode, value: failureCode),
        if (detail.failureMessage case final failureMessage?)
          _DetailRow(label: l10n.failureMessage, value: failureMessage),
        if (detail.failureRetryable case final retryable?)
          _BooleanDetailRow(label: l10n.retryable, value: retryable),
        _DetailRow(
          label: l10n.createdAt,
          value: _formatDate(context, detail.createdAt),
        ),
        if (detail.completedAt case final completedAt?)
          _DetailRow(
            label: l10n.completedAt,
            value: _formatDate(context, completedAt),
          ),
      ],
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
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: <Widget>[
          SizedBox(width: 144, child: Text(label)),
          const SizedBox(width: AppSpacing.sm),
          Icon(
            value ? Icons.check_circle_outline : Icons.cancel_outlined,
            color: value
                ? Colors.green.shade700
                : Theme.of(context).colorScheme.error,
          ),
        ],
      ),
    );
  }
}

String _statusLabel(BuildContext context, PronunciationAttemptStatus status) {
  final l10n = context.l10n;
  return switch (status) {
    PronunciationAttemptStatus.completed => l10n.statusCompleted,
    PronunciationAttemptStatus.failed => l10n.statusFailed,
    PronunciationAttemptStatus.processing => l10n.statusProcessing,
    PronunciationAttemptStatus.unknown => l10n.statusUnknown,
  };
}

String _classificationLabel(
  BuildContext context,
  PronunciationClassification classification,
) {
  final l10n = context.l10n;
  return switch (classification) {
    PronunciationClassification.wrong => l10n.classificationWrong,
    PronunciationClassification.nearlyCorrect =>
      l10n.classificationNearlyCorrect,
    PronunciationClassification.correct => l10n.classificationCorrect,
  };
}

String _percentage(double value) => '${(value * 100).toStringAsFixed(1)}%';

String _audioQualityStatusLabel(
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

String _audioQualityMessage(BuildContext context, AudioQualityStatus? status) {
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
