import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_audio_quality.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/content_match_banner.dart';

final class AttemptSummaryTile extends StatelessWidget {
  const AttemptSummaryTile({
    required this.attempt,
    required this.onTap,
    super.key,
  });

  final PronunciationAttemptSummary attempt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final accent = _attemptAccentColor(context, attempt);
    final statusColor = _statusColor(context, attempt.status);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.ink900.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.large),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 4,
                  height: 96,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              attempt.targetText,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppColors.ink900,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          _ScoreBadge(
                            score: attempt.scoreValid == false
                                ? null
                                : attempt.finalScore ?? attempt.score,
                            color: accent,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: <Widget>[
                          _InfoChip(
                            label: _statusLabel(context, attempt.status),
                            color: statusColor,
                            icon: _statusIcon(attempt.status),
                          ),
                          if (attempt.classification case final classification?
                              when attempt.scoreValid != false)
                            _InfoChip(
                              label: _classificationLabel(
                                context,
                                classification,
                              ),
                              color: accent,
                              icon: Icons.graphic_eq_rounded,
                            ),
                          if (attempt.contentMatchStatus
                              case final contentStatus?)
                            _InfoChip(
                              label: contentMatchStatusLabel(
                                context,
                                contentStatus,
                              ),
                              color: contentMatchStatusColor(
                                context,
                                contentStatus,
                              ),
                              icon: contentMatchStatusIcon(contentStatus),
                            ),
                          if (attempt.audioQualityStatus case final audioStatus?
                              when audioStatus !=
                                  AudioQualityStatus.validSpeech)
                            _InfoChip(
                              label: _audioQualityStatusLabel(
                                context,
                                audioStatus,
                              ),
                              color: _audioQualityStatusColor(
                                context,
                                audioStatus,
                              ),
                              icon: _audioQualityStatusIcon(audioStatus),
                            ),
                          if (attempt.scoreStatus case final scoreStatus?
                              when scoreStatus !=
                                  PronunciationScoreStatus.valid)
                            _InfoChip(
                              label: scoreStatusLabel(context, scoreStatus),
                              color: _scoreStatusColor(context, scoreStatus),
                              icon: _scoreStatusIcon(scoreStatus),
                            ),
                          if (attempt.detailedFeedbackAvailable
                              case final bool available)
                            _InfoChip(
                              label: available
                                  ? l10n.pronunciationDetailedAvailable
                                  : l10n.pronunciationDetailedNotAvailable,
                              color: available
                                  ? AppColors.secondaryDark
                                  : theme.colorScheme.onSurfaceVariant,
                              icon: available
                                  ? Icons.insights_rounded
                                  : Icons.info_outline_rounded,
                            ),
                          if (attempt.failureCode case final failureCode?)
                            _InfoChip(
                              label: '${l10n.failureCode}: $failureCode',
                              color: theme.colorScheme.error,
                              icon: Icons.error_outline_rounded,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.xs,
                        children: <Widget>[
                          _MetaText(
                            icon: Icons.schedule_rounded,
                            label:
                                '${l10n.createdAt}: ${_formatDate(context, attempt.createdAt)}',
                          ),
                          if (attempt.completedAt case final completedAt?)
                            _MetaText(
                              icon: Icons.check_circle_outline_rounded,
                              label:
                                  '${l10n.completedAt}: ${_formatDate(context, completedAt)}',
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Color _scoreStatusColor(BuildContext context, PronunciationScoreStatus status) {
  return switch (status) {
    PronunciationScoreStatus.valid => AppColors.secondaryDark,
    PronunciationScoreStatus.limitedPartialContent => AppColors.accentDark,
    PronunciationScoreStatus.rejectedContentMismatch => Theme.of(
      context,
    ).colorScheme.error,
    PronunciationScoreStatus.unavailableContentUnverifiable => Theme.of(
      context,
    ).colorScheme.onSurfaceVariant,
  };
}

IconData _scoreStatusIcon(PronunciationScoreStatus status) {
  return switch (status) {
    PronunciationScoreStatus.valid => Icons.verified_rounded,
    PronunciationScoreStatus.limitedPartialContent =>
      Icons.warning_amber_rounded,
    PronunciationScoreStatus.rejectedContentMismatch => Icons.error_rounded,
    PronunciationScoreStatus.unavailableContentUnverifiable =>
      Icons.help_outline_rounded,
  };
}

final class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({required this.score, required this.color});

  final int? score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: color.withValues(alpha: 0.20)),
      ),
      child: Text(
        score?.toString() ?? '-',
        style: theme.textTheme.titleMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

final class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: AppSpacing.xs),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _MetaText extends StatelessWidget {
  const _MetaText({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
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

Color _attemptAccentColor(
  BuildContext context,
  PronunciationAttemptSummary attempt,
) {
  if (attempt.contentMatchStatus case final contentStatus?) {
    return contentMatchStatusColor(context, contentStatus);
  }
  if (attempt.audioQualityStatus case final audioStatus?
      when audioStatus != AudioQualityStatus.validSpeech) {
    return _audioQualityStatusColor(context, audioStatus);
  }
  if (attempt.classification case final classification?) {
    return _classificationColor(context, classification);
  }
  return _statusColor(context, attempt.status);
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

Color _statusColor(BuildContext context, PronunciationAttemptStatus status) {
  return switch (status) {
    PronunciationAttemptStatus.completed => AppColors.secondaryDark,
    PronunciationAttemptStatus.failed => Theme.of(context).colorScheme.error,
    PronunciationAttemptStatus.processing => Theme.of(
      context,
    ).colorScheme.primary,
    PronunciationAttemptStatus.unknown => Theme.of(
      context,
    ).colorScheme.onSurfaceVariant,
  };
}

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

Color _audioQualityStatusColor(
  BuildContext context,
  AudioQualityStatus status,
) {
  return switch (status) {
    AudioQualityStatus.validSpeech => AppColors.secondaryDark,
    AudioQualityStatus.tooShort => AppColors.accentDark,
    AudioQualityStatus.silence => Theme.of(
      context,
    ).colorScheme.onSurfaceVariant,
    AudioQualityStatus.lowVolume => AppColors.accentDark,
    AudioQualityStatus.insufficientSpeech => AppColors.accentDark,
    AudioQualityStatus.invalidAudio => Theme.of(context).colorScheme.error,
  };
}

IconData _audioQualityStatusIcon(AudioQualityStatus status) {
  return switch (status) {
    AudioQualityStatus.validSpeech => Icons.graphic_eq_rounded,
    AudioQualityStatus.tooShort => Icons.timer_off_rounded,
    AudioQualityStatus.silence => Icons.volume_off_rounded,
    AudioQualityStatus.lowVolume => Icons.volume_down_rounded,
    AudioQualityStatus.insufficientSpeech => Icons.record_voice_over_outlined,
    AudioQualityStatus.invalidAudio => Icons.error_outline_rounded,
  };
}

IconData _statusIcon(PronunciationAttemptStatus status) {
  return switch (status) {
    PronunciationAttemptStatus.completed => Icons.check_circle_rounded,
    PronunciationAttemptStatus.failed => Icons.error_rounded,
    PronunciationAttemptStatus.processing => Icons.autorenew_rounded,
    PronunciationAttemptStatus.unknown => Icons.help_outline_rounded,
  };
}

String _formatDate(BuildContext context, DateTime value) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMd(locale).add_jm().format(value.toLocal());
}
