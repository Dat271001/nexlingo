import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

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

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: isRecording
                    ? theme.colorScheme.errorContainer
                    : theme.colorScheme.primaryContainer,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color:
                        (isRecording
                                ? theme.colorScheme.error
                                : theme.colorScheme.primary)
                            .withValues(alpha: 0.18),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Icon(
                isRecording ? Icons.graphic_eq_rounded : Icons.mic_rounded,
                size: 42,
                color: isRecording
                    ? theme.colorScheme.error
                    : theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (isRecording) ...<Widget>[
              _AmplitudeVisualizer(amplitude: amplitude ?? 0),
              const SizedBox(height: AppSpacing.md),
              Text(
                _formatDuration(recordingDuration ?? Duration.zero),
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: AppColors.ink900,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: <Widget>[
                  Expanded(
                    child: FilledButton.icon(
                      key: const Key('ipaPracticeStopRecordingButton'),
                      onPressed: onStopRecording,
                      icon: const Icon(Icons.stop_rounded),
                      label: Text(l10n.stopRecording),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox.square(
                    dimension: 56,
                    child: IconButton.outlined(
                      key: const Key('ipaPracticeCancelRecordingButton'),
                      onPressed: onCancelRecording,
                      tooltip: l10n.discardRecording,
                      icon: const Icon(Icons.delete_outline_rounded),
                      style: IconButton.styleFrom(
                        shape: const CircleBorder(),
                        foregroundColor: theme.colorScheme.error,
                        side: BorderSide(
                          color: theme.colorScheme.error.withValues(
                            alpha: 0.32,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...<Widget>[
              Text(
                readyTitle ?? l10n.targetSentence,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (readyMessage != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  readyMessage!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              FilledButton.icon(
                key: const Key('ipaPracticeStartRecordingButton'),
                onPressed: canRecord ? onStartRecording : null,
                icon: const Icon(Icons.mic_rounded),
                label: Text(l10n.startRecording),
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
