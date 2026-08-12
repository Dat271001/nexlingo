import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_model.dart';

final class PronunciationTechnicalDetails extends StatelessWidget {
  const PronunciationTechnicalDetails({
    required this.attemptId,
    required this.targetText,
    required this.createdAt,
    this.requestId,
    this.model,
    this.contentReason,
    this.phonemeEvidenceSource,
    this.extraRows = const <PronunciationTechnicalDetailRow>[],
    super.key,
  });

  final String attemptId;
  final String targetText;
  final DateTime createdAt;
  final String? requestId;
  final AssessmentModel? model;
  final String? contentReason;
  final String? phonemeEvidenceSource;
  final List<PronunciationTechnicalDetailRow> extraRows;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = <PronunciationTechnicalDetailRow>[
      PronunciationTechnicalDetailRow(label: l10n.attemptId, value: attemptId),
      if (requestId case final requestId?)
        PronunciationTechnicalDetailRow(label: 'Request ID', value: requestId),
      PronunciationTechnicalDetailRow(
        label: l10n.targetSentence,
        value: targetText,
      ),
      if (model case final model?) ...<PronunciationTechnicalDetailRow>[
        PronunciationTechnicalDetailRow(
          label: l10n.modelName,
          value: model.name,
        ),
        PronunciationTechnicalDetailRow(
          label: l10n.modelVersion,
          value: model.version,
        ),
        PronunciationTechnicalDetailRow(
          label: l10n.dataFreezeVersion,
          value: model.dataFreezeVersion,
        ),
        PronunciationTechnicalDetailRow(
          label: l10n.scoreMappingVersion,
          value: model.scoreMappingVersion,
        ),
      ],
      if (contentReason case final contentReason?)
        PronunciationTechnicalDetailRow(
          label: 'Content reason',
          value: contentReason,
        ),
      if (phonemeEvidenceSource case final evidence?)
        PronunciationTechnicalDetailRow(
          label: 'Phoneme evidence source',
          value: evidence,
        ),
      PronunciationTechnicalDetailRow(
        label: l10n.createdAt,
        value: _formatDate(context, createdAt),
      ),
      ...extraRows,
    ];

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
      title: Text(l10n.pronunciationTechnicalDetails),
      children: rows
          .map((row) => _TechnicalRow(label: row.label, value: row.value))
          .toList(),
    );
  }
}

final class PronunciationTechnicalDetailRow {
  const PronunciationTechnicalDetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

final class _TechnicalRow extends StatelessWidget {
  const _TechnicalRow({required this.label, required this.value});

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
            width: 148,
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

String _formatDate(BuildContext context, DateTime value) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMd(locale).add_jm().format(value.toLocal());
}
