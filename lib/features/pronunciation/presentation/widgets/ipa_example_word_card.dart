import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_example_word.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_audio_button.dart';

final class IpaExampleWordCard extends StatelessWidget {
  const IpaExampleWordCard({
    required this.example,
    required this.practiceLabel,
    required this.audioLabel,
    required this.audioUnavailableLabel,
    required this.onPracticePressed,
    required this.onAudioPressed,
    required this.audioEnabled,
    super.key,
  });

  final IpaExampleWord example;
  final String practiceLabel;
  final String audioLabel;
  final String audioUnavailableLabel;
  final VoidCallback onPracticePressed;
  final VoidCallback? onAudioPressed;
  final bool audioEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();
    final title = _exampleTitle(example);
    final ipa = example.ipaTranscription?.trim();
    final showIcons =
        MediaQuery.sizeOf(context).width >= 360 &&
        MediaQuery.textScalerOf(context).scale(1) <= 1.2;

    return Material(
      color: colors.surfaceRaised,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outline),
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.title,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (ipa != null && ipa.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.space1),
              Text(
                ipa,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.space4),
            LayoutBuilder(
              builder: (context, constraints) => SizedBox(
                height: _actionHeight(
                  context,
                  width: constraints.maxWidth,
                  showIcons: showIcons,
                  audioLabel: audioEnabled ? audioLabel : audioUnavailableLabel,
                  practiceLabel: practiceLabel,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(
                      child: IpaAudioButton(
                        key: Key('ipaExampleAudioButton-${example.id}'),
                        label: audioEnabled
                            ? audioLabel
                            : audioUnavailableLabel,
                        tooltip: audioEnabled
                            ? audioLabel
                            : audioUnavailableLabel,
                        enabled: audioEnabled,
                        onPressed: onAudioPressed,
                        showIcon: showIcons,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.space2,
                          ),
                          textStyle: theme.textTheme.labelMedium,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    Expanded(
                      child: showIcons
                          ? FilledButton.icon(
                              key: Key(
                                'ipaPracticeExampleButton-${example.id}',
                              ),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.space2,
                                ),
                                textStyle: theme.textTheme.labelMedium,
                              ),
                              onPressed: onPracticePressed,
                              icon: const Icon(Icons.mic_outlined),
                              label: Text(
                                practiceLabel,
                                textAlign: TextAlign.center,
                              ),
                            )
                          : FilledButton(
                              key: Key(
                                'ipaPracticeExampleButton-${example.id}',
                              ),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.space2,
                                ),
                                textStyle: theme.textTheme.labelMedium,
                              ),
                              onPressed: onPracticePressed,
                              child: Text(
                                practiceLabel,
                                textAlign: TextAlign.center,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

double _actionHeight(
  BuildContext context, {
  required double width,
  required bool showIcons,
  required String audioLabel,
  required String practiceLabel,
}) {
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.localeOf(context),
  );
  final labelWidth = math.max(
    1.0,
    (width - AppSpacing.space2) / 2 -
        AppSpacing.space4 -
        (showIcons ? AppMetrics.icon + AppSpacing.space2 : 0.0),
  );
  var height = AppMetrics.buttonHeight;
  for (final label in <String>[audioLabel, practiceLabel]) {
    painter.text = TextSpan(
      text: label,
      style: Theme.of(context).textTheme.labelMedium,
    );
    painter.layout(maxWidth: labelWidth);
    height = math.max(height, painter.height + AppSpacing.space3 * 2);
  }
  painter.dispose();
  return height.ceilToDouble();
}

String _exampleTitle(IpaExampleWord example) {
  final word = example.word?.trim();
  if (word != null && word.isNotEmpty) {
    return word;
  }
  final ipa = example.ipaTranscription?.trim();
  if (ipa != null && ipa.isNotEmpty) {
    return ipa;
  }
  return '#${example.id}';
}
