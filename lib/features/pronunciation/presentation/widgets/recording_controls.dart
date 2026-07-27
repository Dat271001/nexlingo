import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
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
              const SizedBox(height: AppSpacing.xs),
              _RecordingStatusPill(label: l10n.recording),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: onStopRecording,
                    icon: const Icon(Icons.stop_rounded),
                    label: Text(l10n.stopRecording),
                  ),
                  OutlinedButton.icon(
                    onPressed: onCancelRecording,
                    icon: const Icon(Icons.close_rounded),
                    label: Text(l10n.discardRecording),
                  ),
                ],
              ),
            ] else ...<Widget>[
              Text(
                l10n.targetSentence,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton.icon(
                onPressed: _canRecord ? onStartRecording : null,
                icon: const Icon(Icons.mic_rounded),
                label: Text(l10n.startRecording),
              ),
            ],
          ],
        ),
      ),
    );
  }

  bool get _canRecord =>
      status == PronunciationPracticeStatus.ready ||
      status == PronunciationPracticeStatus.recorded;
}

final class _RecordingStatusPill extends StatelessWidget {
  const _RecordingStatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.fiber_manual_record_rounded, size: 14, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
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
