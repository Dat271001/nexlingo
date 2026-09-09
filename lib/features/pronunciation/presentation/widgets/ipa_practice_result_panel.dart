import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_score_color_chip.dart';

final class IpaPracticeResultPanel extends StatelessWidget {
  const IpaPracticeResultPanel({
    required this.result,
    required this.onPracticeAgain,
    required this.onDone,
    super.key,
  });

  final IpaPracticeResult result;
  final VoidCallback onPracticeAgain;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = _colors(context);
    final scoreRows = <Widget>[
      if (result.overallScore != null)
        _ScoreRow(
          label: l10n.ipaPracticeOverallScore,
          value: _formatScore(result.overallScore!),
        ),
      if (result.fluencyScore != null)
        _ScoreRow(
          label: l10n.ipaPracticeFluencyScore,
          value: _formatScore(result.fluencyScore!),
        ),
      if (result.completenessScore != null)
        _ScoreRow(
          label: l10n.ipaPracticeCompletenessScore,
          value: _formatScore(result.completenessScore!),
        ),
      if (result.stressCorrect != null)
        _ScoreRow(
          label: result.stressCorrect!
              ? l10n.ipaPracticeStressCorrect
              : l10n.ipaPracticeStressNeedsWork,
          value: null,
        ),
    ];

    return Material(
      key: const Key('ipaPracticeResultPanel'),
      color: colors.surfaceRaised,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outline),
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.ipaPracticeResultTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.title,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (scoreRows.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.space4),
              ...scoreRows,
            ],
            if (result.phonemeScores.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.space5),
              Text(
                l10n.ipaPracticePhonemeScores,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.title,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.space2),
              ...result.phonemeScores.map(_PhonemeScoreRow.new),
            ],
            const SizedBox(height: AppSpacing.space5),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space2,
              children: <Widget>[
                OutlinedButton.icon(
                  key: const Key('ipaPracticeAgainButton'),
                  onPressed: onPracticeAgain,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(l10n.ipaPracticeAgain),
                ),
                FilledButton.icon(
                  key: const Key('ipaPracticeDoneButton'),
                  onPressed: onDone,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(l10n.ipaPracticeDone),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _colors(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space2),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.body),
            ),
          ),
          if (value != null)
            Text(
              value!,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.title,
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
      ),
    );
  }
}

final class _PhonemeScoreRow extends StatelessWidget {
  const _PhonemeScoreRow(this.score);

  final IpaPhonemeScore score;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _colors(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space2),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              score.phoneme,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.title,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (score.accuracyScore != null) ...<Widget>[
            Text(
              _formatScore(score.accuracyScore!),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.body,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: AppSpacing.space2),
          ],
          if (_trimmedOrNull(score.color) != null)
            IpaScoreColorChip(color: score.color),
        ],
      ),
    );
  }
}

AppColorScheme _colors(BuildContext context) {
  return Theme.of(context).extension<AppColorScheme>() ??
      AppColorScheme.light();
}

String _formatScore(num score) {
  return score % 1 == 0 ? score.toInt().toString() : score.toString();
}

String? _trimmedOrNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
