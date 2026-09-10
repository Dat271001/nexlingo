import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

/// Reference audio player widget that displays play controls for
/// reference pronunciation audio when available.
final class ReferenceAudioPlayer extends StatelessWidget {
  const ReferenceAudioPlayer({
    required this.hasReferenceAudio,
    required this.isPlaying,
    required this.isDisabled,
    required this.onPlay,
    required this.onStop,
    super.key,
  });

  final bool hasReferenceAudio;
  final bool isPlaying;
  final bool isDisabled;
  final VoidCallback onPlay;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    if (!hasReferenceAudio) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(Icons.hearing, color: theme.colorScheme.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                l10n.listenToReference,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            IconButton.filledTonal(
              onPressed: isDisabled ? null : (isPlaying ? onStop : onPlay),
              icon: Icon(isPlaying ? Icons.stop : Icons.play_arrow),
              tooltip: isPlaying ? l10n.stopAudio : l10n.playReference,
            ),
          ],
        ),
      ),
    );
  }
}
