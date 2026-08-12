import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_audio_quality.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';

final class PronunciationScoreCard extends StatelessWidget {
  const PronunciationScoreCard({
    required this.score,
    required this.classification,
    this.scoreValid,
    this.audioQualityStatus,
    this.contentStatus,
    super.key,
  });

  final int? score;
  final PronunciationClassification? classification;
  final bool? scoreValid;
  final AudioQualityStatus? audioQualityStatus;
  final ContentMatchStatus? contentStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUnavailable =
        scoreValid == false || score == null || classification == null;
    final color = isUnavailable
        ? theme.colorScheme.onSurfaceVariant
        : _classificationColor(context, classification!);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 76,
            height: 76,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.large),
              border: Border.all(color: color.withValues(alpha: 0.22)),
            ),
            child: Text(
              isUnavailable ? '—' : score.toString(),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.l10n.pronunciationOverallResult,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      isUnavailable
                          ? Icons.info_outline_rounded
                          : _classificationIcon(classification!),
                      color: color,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        isUnavailable
                            ? context.l10n.contentUnverifiable
                            : classificationLabel(context, classification!),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _feedbackMessage(context, isUnavailable),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (contentStatus != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Chip(
                    avatar: Icon(
                      _contentIcon(contentStatus),
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    label: Text(_contentLabel(context, contentStatus)),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _feedbackMessage(BuildContext context, bool isUnavailable) {
    if (isUnavailable) {
      return audioQualityMessage(context, audioQualityStatus);
    }
    return switch (classification!) {
      PronunciationClassification.correct =>
        'Bạn đọc rất rõ. Tiếp tục giữ nhịp và âm cuối như vậy.',
      PronunciationClassification.nearlyCorrect =>
        'Bạn đọc gần đúng. Hãy xem các từ và âm cần tinh chỉnh bên dưới.',
      PronunciationClassification.wrong =>
        'Câu đọc cần luyện thêm. Bắt đầu từ các từ bị đánh dấu sai.',
    };
  }
}

String classificationLabel(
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

Color _classificationColor(
  BuildContext context,
  PronunciationClassification classification,
) {
  return switch (classification) {
    PronunciationClassification.correct => AppColors.secondaryDark,
    PronunciationClassification.nearlyCorrect => AppColors.accentDark,
    PronunciationClassification.wrong => Theme.of(context).colorScheme.error,
  };
}

IconData _classificationIcon(PronunciationClassification classification) {
  return switch (classification) {
    PronunciationClassification.correct => Icons.check_circle_rounded,
    PronunciationClassification.nearlyCorrect => Icons.adjust_rounded,
    PronunciationClassification.wrong => Icons.error_rounded,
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

String _contentLabel(BuildContext context, ContentMatchStatus? status) {
  final l10n = context.l10n;
  return switch (status) {
    ContentMatchStatus.matched => l10n.contentMatched,
    ContentMatchStatus.partialMatch => l10n.contentPartiallyMatched,
    ContentMatchStatus.mismatched => l10n.contentMismatched,
    ContentMatchStatus.unverifiable || null => l10n.contentUnverifiable,
  };
}

IconData _contentIcon(ContentMatchStatus? status) {
  return switch (status) {
    ContentMatchStatus.matched => Icons.verified_rounded,
    ContentMatchStatus.partialMatch => Icons.warning_amber_rounded,
    ContentMatchStatus.mismatched => Icons.error_rounded,
    ContentMatchStatus.unverifiable || null => Icons.help_outline_rounded,
  };
}
