import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';

final class RecordingControls extends StatelessWidget {
  const RecordingControls({
    required this.isRecording,
    required this.canRecord,
    required this.recordingDuration,
    required this.onStartRecording,
    required this.onStopRecording,
    required this.onCancelRecording,
    this.amplitude,
    this.readyTitle,
    this.readyMessage,
    super.key,
  });

  final bool isRecording;
  final bool canRecord;
  final Duration? recordingDuration;
  final double? amplitude;
  final VoidCallback onStartRecording;
  final VoidCallback onStopRecording;
  final VoidCallback onCancelRecording;
  final String? readyTitle;
  final String? readyMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Material(
      color: context.appColors.primarySubtle,
      borderRadius: BorderRadius.circular(AppRadius.x2Large),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isRecording) ...[
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.fiber_manual_record,
                              size: AppSpacing.space2,
                              color: theme.colorScheme.error,
                            ),
                            const SizedBox(width: AppSpacing.space1),
                            Flexible(
                              child: Text(
                                l10n.recording,
                                style: theme.textTheme.labelMedium,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          _formatDuration(recordingDuration ?? Duration.zero),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: ExcludeSemantics(
                      child: _AmplitudeVisualizer(amplitude: amplitude ?? 0),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space3),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      key: const Key('ipaPracticeStopRecordingButton'),
                      style: FilledButton.styleFrom(
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space3,
                          vertical: AppSpacing.space2,
                        ),
                      ),
                      onPressed: onStopRecording,
                      icon: const Icon(Icons.stop_rounded),
                      label: Text(
                        l10n.stopRecording,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  SizedBox.square(
                    dimension: AppMetrics.buttonHeight,
                    child: IconButton.outlined(
                      key: const Key('ipaPracticeCancelRecordingButton'),
                      tooltip: l10n.discardRecording,
                      onPressed: onCancelRecording,
                      style: IconButton.styleFrom(
                        backgroundColor: theme.colorScheme.surface,
                        foregroundColor: theme.colorScheme.error,
                        side: BorderSide(color: context.appColors.outline),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ),
                ],
              ),
            ] else ...[
              Text(
                readyTitle ?? l10n.targetSentence,
                style: theme.textTheme.titleMedium,
              ),
              if (readyMessage != null) ...[
                const SizedBox(height: AppSpacing.space1),
                Text(readyMessage!, style: theme.textTheme.bodyMedium),
              ],
              const SizedBox(height: AppSpacing.space3),
              FilledButton.icon(
                key: const Key('ipaPracticeStartRecordingButton'),
                style: FilledButton.styleFrom(shape: const StadiumBorder()),
                onPressed: canRecord ? onStartRecording : null,
                icon: const Icon(Icons.mic_rounded),
                label: Text(l10n.startRecording, textAlign: TextAlign.center),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _AmplitudeVisualizer extends StatelessWidget {
  const _AmplitudeVisualizer({required this.amplitude});

  final double amplitude;

  @override
  Widget build(BuildContext context) {
    final normalized = amplitude.clamp(0.0, 1.0).toDouble();
    return SizedBox(
      key: const Key('ipaPracticeAmplitude'),
      height: AppSpacing.space10,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List<Widget>.generate(16, (index) {
          final threshold = index / 16;
          final height = threshold <= normalized ? 12 + normalized * 24 : 4.0;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AppMetrics.stateChange,
                height: height,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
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
