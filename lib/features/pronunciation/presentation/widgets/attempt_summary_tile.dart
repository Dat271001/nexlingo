import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';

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
    final details = <String>[
      _statusLabel(context, attempt.status),
      if (attempt.score case final score?) '${l10n.pronunciationScore}: $score',
      if (attempt.classification case final classification?)
        _classificationLabel(context, classification),
      if (attempt.detailedFeedbackAvailable case final bool available)
        available
            ? l10n.pronunciationDetailedAvailable
            : l10n.pronunciationDetailedNotAvailable,
      if (attempt.failureCode case final failureCode?)
        '${l10n.failureCode}: $failureCode',
    ];

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(AppSpacing.md),
        title: Text(
          attempt.targetText,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(details.join(' | ')),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${l10n.createdAt}: ${_formatDate(context, attempt.createdAt)}',
              ),
              if (attempt.completedAt case final completedAt?)
                Text(
                  '${l10n.completedAt}: ${_formatDate(context, completedAt)}',
                ),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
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

String _formatDate(BuildContext context, DateTime value) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMd(locale).add_jm().format(value.toLocal());
}
