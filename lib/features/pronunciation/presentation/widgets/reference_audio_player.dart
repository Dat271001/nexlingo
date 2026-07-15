import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_state.dart';

/// Reference audio player widget that displays play controls for
/// reference pronunciation audio when available.
final class ReferenceAudioPlayer extends StatelessWidget {
  const ReferenceAudioPlayer({
    required this.exercise,
    required this.status,
    required this.onPlay,
    required this.onStop,
    super.key,
  });

  final PronunciationExercise? exercise;
  final PronunciationPracticeStatus status;
  final VoidCallback onPlay;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    // Hide if no reference audio available
    if (exercise?.referenceAudioUrl == null) {
      return const SizedBox.shrink();
    }

    final isPlaying = status == PronunciationPracticeStatus.playingReference;
    final isDisabled = !_canPlay();

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(
              Icons.hearing,
              color: theme.colorScheme.primary,
            ),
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

  bool _canPlay() {
    return exercise?.referenceAudioUrl != null &&
        status != PronunciationPracticeStatus.recording &&
        status != PronunciationPracticeStatus.uploading;
  }
}
