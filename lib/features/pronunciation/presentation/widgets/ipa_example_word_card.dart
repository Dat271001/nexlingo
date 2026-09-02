import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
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
                fontWeight: FontWeight.w800,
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
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space2,
              children: <Widget>[
                IpaAudioButton(
                  key: Key('ipaExampleAudioButton-${example.id}'),
                  label: audioEnabled ? audioLabel : audioUnavailableLabel,
                  tooltip: audioEnabled ? audioLabel : audioUnavailableLabel,
                  enabled: audioEnabled,
                  onPressed: onAudioPressed,
                ),
                FilledButton.icon(
                  key: Key('ipaPracticeExampleButton-${example.id}'),
                  onPressed: onPracticePressed,
                  icon: const Icon(Icons.mic_outlined),
                  label: Text(practiceLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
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
