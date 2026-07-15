import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/assessment_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';

final class AssessmentResultCard extends StatelessWidget {
  const AssessmentResultCard({required this.result, super.key});

  final AssessmentResult result;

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
            Text(
              l10n.assessmentResultTitle,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.pronunciationScore,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${result.score}',
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                _ClassificationChip(classification: result.classification),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _DetailRow(label: l10n.targetSentence, value: result.targetText),
            _DetailRow(label: l10n.attemptId, value: result.attemptId),
            _DetailRow(
              label: l10n.confidence,
              value: _percentage(result.confidence),
            ),
            const Divider(height: AppSpacing.xl),
            _ProbabilityRow(
              label: l10n.probabilityWrong,
              probability: result.probabilities.wrong,
            ),
            _ProbabilityRow(
              label: l10n.probabilityNearlyCorrect,
              probability: result.probabilities.nearlyCorrect,
            ),
            _ProbabilityRow(
              label: l10n.probabilityCorrect,
              probability: result.probabilities.correct,
            ),
            const Divider(height: AppSpacing.xl),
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
            _DetailRow(
              label: l10n.createdAt,
              value: _formatDate(context, result.createdAt),
            ),
          ],
        ),
      ),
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

final class _ProbabilityRow extends StatelessWidget {
  const _ProbabilityRow({required this.label, required this.probability});

  final String label;
  final double probability;

  @override
  Widget build(BuildContext context) {
    final value = probability.clamp(0.0, 1.0).toDouble();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(label)),
              Text(_percentage(value)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          LinearProgressIndicator(value: value),
        ],
      ),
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

String _percentage(double value) => '${(value * 100).toStringAsFixed(1)}%';

String _formatDate(BuildContext context, DateTime value) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMd(locale).add_jm().format(value.toLocal());
}
