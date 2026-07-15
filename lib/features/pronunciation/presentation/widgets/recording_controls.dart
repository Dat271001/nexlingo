import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_state.dart';
import 'package:nexlingo/l10n/l10n.dart';

/// Recording control widget with start/stop button, duration display,
/// and optional amplitude visualization.
final class RecordingControls extends StatelessWidget {
  const RecordingControls({
    required this.status,
    required this.recordingDuration,
    this.amplitude,
    required this.onStartRecording,
    required this.onStopRecording,
    super.key,
  });

  final PronunciationPracticeStatus status;
  final Duration? recordingDuration;
  final double? amplitude;
  final VoidCallback onStartRecording;
  final VoidCallback onStopRecording;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isRecording = status == PronunciationPracticeStatus.recording;
    final isDisabled = !_canRecord();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Amplitude visualization (when recording)
        if (isRecording && amplitude != null) ...[
          _AmplitudeVisualizer(amplitude: amplitude!),
          const SizedBox(height: AppSpacing.md),
        ],

        // Recording duration (when recording)
        if (isRecording && recordingDuration != null) ...[
          Text(
            _formatDuration(recordingDuration!),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontFeatures: [const FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.recording,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],

        // Record button
        FloatingActionButton.large(
          onPressed: isDisabled
              ? null
              : (isRecording ? onStopRecording : onStartRecording),
          backgroundColor: isRecording ? theme.colorScheme.error : null,
          child: Icon(
            isRecording ? Icons.stop : Icons.mic,
            size: 32,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          isRecording ? l10n.stopRecording : l10n.startRecording,
          style: theme.textTheme.labelLarge,
        ),
      ],
    );
  }

  bool _canRecord() {
    return status == PronunciationPracticeStatus.exerciseLoaded ||
        status == PronunciationPracticeStatus.recording ||
        status == PronunciationPracticeStatus.recorded;
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    final milliseconds = (duration.inMilliseconds.remainder(1000) ~/ 10)
        .toString()
        .padLeft(2, '0');
    return '$minutes:$seconds.$milliseconds';
  }
}

/// Simple amplitude visualizer showing recording level.
class _AmplitudeVisualizer extends StatelessWidget {
  const _AmplitudeVisualizer({required this.amplitude});

  final double amplitude;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final normalizedAmplitude = amplitude.clamp(0.0, 1.0);

    return SizedBox(
      height: 40,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          20,
          (index) {
            final barHeight = (index / 20) <= normalizedAmplitude
                ? 8.0 + (normalizedAmplitude * 24)
                : 4.0;
            return Container(
              width: 4,
              height: barHeight,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          },
        ),
      ),
    );
  }
}
