import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_assessment_presentation.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_practice_wave.dart';

final class IpaPracticeResultPanel extends StatelessWidget {
  const IpaPracticeResultPanel({
    required this.result,
    required this.onPracticeAgain,
    this.onDone,
    this.practiceAgainLabel,
    this.audioActions,
    this.scoreColor,
    super.key,
  });
  final IpaPracticeResult result;
  final VoidCallback? onPracticeAgain;
  final VoidCallback? onDone;
  final String? practiceAgainLabel;
  final Widget? audioActions;
  final String? scoreColor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final againLabel = practiceAgainLabel ?? l10n.ipaPracticeAgain;
    return Column(
      key: const Key('ipaPracticeResultPanel'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(
          l10n.ipaPracticeResultTitle,
          icon: Icons.bar_chart_rounded,
        ),
        _ResultSummary(result, scoreColor: scoreColor),
        if (audioActions != null) ...[
          const SizedBox(height: AppSpacing.space3),
          audioActions!,
        ],
        const SizedBox(height: AppSpacing.space3),
        const IpaPracticeWave(),
        if (result.syllableScores.isNotEmpty) ...[
          _SectionTitle(
            l10n.ipaPracticeSyllableScores,
            icon: Icons.layers_outlined,
          ),
          for (final score in result.syllableScores)
            _FeedbackStrip(
              sound: score.syllable,
              score: score.accuracyScore,
              level: score.scoreLevel,
              color: score.color,
            ),
        ],
        if (result.phonemeScores.isNotEmpty) ...[
          _SectionTitle(
            l10n.ipaPracticePhonemeScores,
            icon: Icons.graphic_eq_rounded,
          ),
          for (final score in result.phonemeScores)
            _FeedbackStrip(
              sound: score.phoneme,
              score: score.accuracyScore,
              level: score.scoreLevel,
              color: score.color,
              expected: score.expectedPhoneme,
              recognized: score.recognizedPhoneme,
              errorType: score.errorType,
              hint: score.correctionHint,
            ),
        ],
        const SizedBox(height: AppSpacing.space6),
        SizedBox(
          height: math.max(
            AppMetrics.buttonHeight,
            MediaQuery.textScalerOf(context).scale(AppMetrics.buttonHeight),
          ),
          child: onDone == null
              ? FilledButton(
                  key: const Key('ipaPracticeAgainButton'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space3,
                    ),
                    textStyle: theme.textTheme.labelLarge,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: onPracticeAgain,
                  child: Text(againLabel, textAlign: TextAlign.center),
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('ipaPracticeAgainButton'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.space2,
                          ),
                          textStyle: theme.textTheme.labelLarge,
                          shape: const StadiumBorder(),
                        ),
                        onPressed: onPracticeAgain,
                        child: Text(againLabel, textAlign: TextAlign.center),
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
                          textStyle: theme.textTheme.labelLarge,
                          shape: const StadiumBorder(),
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
    );
  }
}

final class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {required this.icon});
  final String title;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: AppSpacing.space3,
      bottom: AppSpacing.space4,
    ),
    child: Semantics(
      header: true,
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(icon, color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(width: AppSpacing.space2),
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
        ],
      ),
    ),
  );
}

final class _ResultSummary extends StatelessWidget {
  const _ResultSummary(this.result, {this.scoreColor});
  final IpaPracticeResult result;
  final String? scoreColor;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final level = ipaScoreLevelLabel(context, result.scoreLevel);
    final tone = ipaAssessmentColor(
      context,
      color: scoreColor,
      level: result.scoreLevel,
    );
    final metrics = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (result.overallScore != null)
          _Metric(
            label: l.ipaPracticeOverallScore,
            score: result.overallScore!,
            color: tone,
          ),
        if (result.fluencyScore != null)
          _Metric(
            label: l.ipaPracticeFluencyScore,
            score: result.fluencyScore!,
            color: Theme.of(context).colorScheme.primary,
          ),
        if (result.completenessScore != null)
          _Metric(
            label: l.ipaPracticeCompletenessScore,
            score: result.completenessScore!,
            color: Theme.of(context).colorScheme.primary,
          ),
      ],
    );
    final hasMetrics =
        result.overallScore != null ||
        result.fluencyScore != null ||
        result.completenessScore != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final stacked =
                constraints.maxWidth < 300 ||
                MediaQuery.textScalerOf(context).scale(14) > 19;
            final ring = _ScoreRing(score: result.overallScore, color: tone);
            if (stacked || !hasMetrics) {
              return Column(
                children: [
                  ring,
                  if (hasMetrics) ...[
                    const SizedBox(height: AppSpacing.space4),
                    metrics,
                  ],
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ring,
                const SizedBox(width: AppSpacing.space4),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.only(left: AppSpacing.space4),
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: context.appColors.outline),
                      ),
                    ),
                    child: metrics,
                  ),
                ),
              ],
            );
          },
        ),
        if (level != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.space2),
            child: Text(
              level,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: tone),
            ),
          ),
        if (result.stressCorrect case final correct?)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.space2),
            child: Row(
              children: [
                Icon(
                  correct ? Icons.check_circle_outline : Icons.info_outline,
                  size: AppMetrics.iconSmall,
                  color: correct
                      ? context.appColors.success
                      : context.appColors.warning,
                ),
                const SizedBox(width: AppSpacing.space2),
                Expanded(
                  child: Text(
                    correct
                        ? l.ipaPracticeStressCorrect
                        : l.ipaPracticeStressNeedsWork,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

final class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.score, required this.color});
  final num? score;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final diameter =
        AppMetrics.speakingWaveformWidth *
        (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 1.5);
    return Semantics(
      label: context.l10n.ipaPracticeOverallScore,
      value: score == null ? '--' : '${_formatScore(score)}/100',
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: diameter,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CircularProgressIndicator(
                  key: const Key('ipaOverallScoreRing'),
                  value: _fraction(score),
                  strokeWidth: AppSpacing.space2,
                  strokeCap: StrokeCap.round,
                  color: color,
                  backgroundColor: context.appColors.primarySubtle,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.space3),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formatScore(score),
                      style: theme.textTheme.displayLarge,
                    ),
                    if (score != null && score!.isFinite)
                      Text(
                        '/100',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: context.appColors.muted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.score,
    required this.color,
  });
  final String label;
  final num score;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: context.appColors.body),
              ),
            ),
            const SizedBox(width: AppSpacing.space2),
            Text(
              _formatScore(score),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space1),
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: _fraction(score),
            minHeight: AppSpacing.space2,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            color: color,
            backgroundColor: context.appColors.outline,
          ),
        ),
      ],
    ),
  );
}

final class _FeedbackStrip extends StatelessWidget {
  const _FeedbackStrip({
    required this.sound,
    this.score,
    this.level,
    this.color,
    this.expected,
    this.recognized,
    this.errorType,
    this.hint,
  });
  final String sound;
  final num? score;
  final String? level, color, expected, recognized, errorType, hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = ipaAssessmentColor(context, color: color, level: level);
    final label = ipaScoreLevelLabel(context, level);
    final error = ipaErrorTypeLabel(context, errorType);
    final hasComparison = _hasText(expected) || _hasText(recognized);
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasComparison)
          Wrap(
            spacing: AppSpacing.space3,
            runSpacing: AppSpacing.space1,
            children: [
              if (_hasText(expected))
                _SoundComparison(
                  label: context.l10n.ipaExpectedSound,
                  sound: expected!,
                ),
              if (_hasText(recognized))
                _SoundComparison(
                  label: context.l10n.ipaRecognizedSound,
                  sound: recognized!,
                ),
            ],
          ),
        if (label != null)
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: tone)),
        if (label == null && !hasComparison && score == null)
          Text(context.l10n.ipaScoreNotRated, style: theme.textTheme.bodySmall),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space2),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            context.appColors.primarySubtle.withValues(alpha: .6),
            context.appColors.surface,
          ),
          borderRadius: BorderRadius.circular(AppRadius.x2Large),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final stacked =
                      constraints.maxWidth < 300 &&
                      MediaQuery.textScalerOf(context).scale(14) > 19;
                  final symbol = Container(
                    constraints: BoxConstraints(
                      minWidth: AppMetrics.touchTarget,
                      maxWidth: constraints.maxWidth * .28,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space2,
                      vertical: AppSpacing.space1,
                    ),
                    decoration: BoxDecoration(
                      color: context.appColors.primarySubtle,
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                    ),
                    child: Text(
                      sound,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                  );
                  final indicator = Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          key: Key(
                            'ipaAssessmentIndicator-${color?.trim() ?? level ?? 'unknown'}',
                          ),
                          padding: const EdgeInsets.all(AppSpacing.space1),
                          decoration: BoxDecoration(
                            color: Color.alphaBlend(
                              tone.withValues(alpha: .12),
                              context.appColors.surface,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            ipaAssessmentIcon(
                              level: level,
                              errorType: errorType,
                            ),
                            size: AppMetrics.iconSmall,
                            color: tone,
                          ),
                        ),
                      ),
                      Text(
                        _formatScore(score),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: tone,
                        ),
                      ),
                    ],
                  );
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          symbol,
                          const SizedBox(width: AppSpacing.space3),
                          if (!stacked)
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.only(
                                  left: AppSpacing.space3,
                                ),
                                decoration: BoxDecoration(
                                  border: Border(
                                    left: BorderSide(
                                      color: context.appColors.outline,
                                    ),
                                  ),
                                ),
                                child: details,
                              ),
                            )
                          else
                            const Spacer(),
                          const SizedBox(width: AppSpacing.space2),
                          indicator,
                        ],
                      ),
                      if (stacked) ...[
                        const SizedBox(height: AppSpacing.space2),
                        details,
                      ],
                    ],
                  );
                },
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.space1),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      error,
                      textAlign: TextAlign.end,
                      style: theme.textTheme.labelMedium?.copyWith(color: tone),
                    ),
                  ),
                ),
              if (_hasText(hint))
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.space1),
                  child: Text(hint!, style: theme.textTheme.bodyMedium),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _SoundComparison extends StatelessWidget {
  const _SoundComparison({required this.label, required this.sound});
  final String label, sound;
  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.space1,
    children: [
      Text('$label:', style: Theme.of(context).textTheme.bodySmall),
      Text(sound, style: Theme.of(context).textTheme.titleSmall),
    ],
  );
}

bool _hasText(String? value) => value?.trim().isNotEmpty == true;
// Clamp drawing only. Keep the actual server score visible and never infer level.
double _fraction(num? score) => score == null || !score.isFinite
    ? 0
    : (score / 100).clamp(0.0, 1.0).toDouble();
String _formatScore(num? score) {
  if (score == null || !score.isFinite) return '--';
  return score % 1 == 0 ? score.toInt().toString() : score.toString();
}
