import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_practice_state.dart';

final class RecordingControls extends StatelessWidget {
  const RecordingControls({
    required this.status,
    required this.recordingDuration,
    required this.onStartRecording,
    required this.onStopRecording,
    required this.onCancelRecording,
    this.amplitude,
    super.key,
  });

  final PronunciationPracticeStatus status;
  final Duration? recordingDuration;
  final double? amplitude;
  final VoidCallback onStartRecording;
  final VoidCallback onStopRecording;
  final VoidCallback onCancelRecording;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isRecording = status == PronunciationPracticeStatus.recording;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (isRecording) ...<Widget>[
          _AmplitudeVisualizer(amplitude: amplitude ?? 0),
          const SizedBox(height: AppSpacing.md),
          Text(
            _formatDuration(recordingDuration ?? Duration.zero),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.recording,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Row(
              children: <Widget>[
                IconButton.filled(
                  onPressed: onCancelRecording,
                  icon: const Icon(Icons.delete_outline),
                  tooltip: l10n.discardRecording,
                  style: IconButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: theme.colorScheme.onError,
                    fixedSize: const Size.square(52),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onStopRecording,
                    icon: const Icon(Icons.stop_rounded),
                    label: Text(l10n.stopRecording),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      textStyle: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ] else ...<Widget>[
          FilledButton.icon(
            onPressed: _canRecord ? onStartRecording : null,
            icon: const Icon(Icons.mic),
            label: Text(l10n.startRecording),
          ),
        ],
      ],
    );
  }

  bool get _canRecord =>
      status == PronunciationPracticeStatus.ready ||
      status == PronunciationPracticeStatus.recorded;
}

final class _AmplitudeVisualizer extends StatelessWidget {
  const _AmplitudeVisualizer({required this.amplitude});

  final double amplitude;

  @override
  Widget build(BuildContext context) {
    final normalized = amplitude.clamp(0.0, 1.0).toDouble();
    return SizedBox(
      height: 40,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List<Widget>.generate(16, (index) {
          final threshold = index / 16;
          final height = threshold <= normalized ? 12 + normalized * 24 : 4.0;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: 4,
            height: height,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          );
        }),
      ),
    );
  }
}

String _formatDuration(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}
