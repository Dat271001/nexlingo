import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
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
                fontWeight: FontWeight.w700,
              ),
            ),
            if (scoreRows.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.space4),
              ...scoreRows,
            ],
            if (_trimmedOrNull(result.scoreLevel) != null)
              Text(result.scoreLevel!, style: theme.textTheme.bodyMedium),
            if (result.syllableScores.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space5),
              Text(
                l10n.ipaPracticeSyllableScores,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.space2),
              Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space2,
                children: [
                  for (final score in result.syllableScores)
                    Chip(
                      label: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(score.syllable, softWrap: true),
                          if (score.accuracyScore != null)
                            Text(_formatScore(score.accuracyScore!)),
                          if (_trimmedOrNull(score.scoreLevel) != null)
                            Text(score.scoreLevel!),
                        ],
                      ),
                      avatar: score.color == null
                          ? null
                          : IpaScoreColorChip(color: score.color),
                    ),
                ],
              ),
            ],
            if (result.phonemeScores.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.space5),
              Text(
                l10n.ipaPracticePhonemeScores,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.title,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.space2),
              for (final score in result.phonemeScores) ...[
                _PhonemeScoreRow(score),
                if (_trimmedOrNull(score.expectedPhoneme) != null)
                  _ScoreRow(
                    label: l10n.ipaExpectedSound,
                    value: score.expectedPhoneme,
                  ),
                if (_trimmedOrNull(score.recognizedPhoneme) != null)
                  _ScoreRow(
                    label: l10n.ipaRecognizedSound,
                    value: score.recognizedPhoneme,
                  ),
                if (_trimmedOrNull(score.scoreLevel) != null)
                  Text(score.scoreLevel!),
                if (_trimmedOrNull(score.correctionHint) != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.space3),
                    child: Text(
                      score.correctionHint!,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
              ],
            ],
            const SizedBox(height: AppSpacing.space5),
            SizedBox(
              height: math.max(
                AppMetrics.buttonHeight,
                MediaQuery.textScalerOf(context).scale(AppMetrics.buttonHeight),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('ipaPracticeAgainButton'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space2,
                        ),
                        textStyle: theme.textTheme.labelMedium,
                      ),
                      onPressed: onPracticeAgain,
                      child: Text(
                        l10n.ipaPracticeAgain,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Expanded(
                    child: FilledButton(
                      key: const Key('ipaPracticeDoneButton'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space2,
                        ),
                        textStyle: theme.textTheme.labelMedium,
                      ),
                      onPressed: onDone,
                      child: Text(
                        l10n.ipaPracticeDone,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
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
                fontWeight: FontWeight.w700,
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
                fontWeight: FontWeight.w700,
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
