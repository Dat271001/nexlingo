import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import '../bloc/speaking_recorder_cubit.dart';
import '../bloc/speaking_session_cubit.dart';

final class SpeakingVoiceComposer extends StatelessWidget {
  const SpeakingVoiceComposer({
    required this.session,
    required this.failureText,
    required this.onChooseAnother,
    required this.hintsVisible,
    required this.onToggleHints,
    super.key,
  });
  final SpeakingSessionState session;
  final String failureText;
  final VoidCallback onChooseAnother;
  final bool hintsVisible;
  final VoidCallback onToggleHints;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SpeakingRecorderCubit, SpeakingRecorderState>(
        buildWhen: (a, b) =>
            a.phase != b.phase ||
            a.duration != b.duration ||
            a.failure != b.failure,
        builder: (context, record) {
          final l = context.l10n;
          final owner = context.read<SpeakingSessionCubit>();
          final recorder = context.read<SpeakingRecorderCubit>();
          final recording = record.phase == SpeakingRecordPhase.recording;
          final preparing =
              record.phase == SpeakingRecordPhase.preparing ||
              record.phase == SpeakingRecordPhase.stopping;
          final showHints =
              !recording &&
              !preparing &&
              session.phase == SpeakingPhase.ready &&
              !session.pendingInput &&
              !session.endRequested;
          final status = recording
              ? l.speakingRecordingTapStop
              : preparing
              ? l.speakingPreparing
              : switch (session.phase) {
                  SpeakingPhase.ready => l.speakingMic,
                  SpeakingPhase.uploading => l.speakingRecognizing,
                  SpeakingPhase.recovering => l.speakingRecovering,
                  SpeakingPhase.retrying => l.speakingRetrying,
                  SpeakingPhase.ending => l.speakingEnding,
                  SpeakingPhase.failure => failureText,
                  _ => l.speakingWaiting,
                };
          final colors = Theme.of(context).colorScheme;
          return DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(top: BorderSide(color: colors.outlineVariant)),
            ),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space3),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        status,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    if (recording)
                      Text(
                        speakingDuration(record.duration),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    if (session.phase == SpeakingPhase.failure &&
                        session.localMessage == null)
                      TextButton.icon(
                        onPressed: owner.retryMutation,
                        icon: const Icon(Icons.refresh),
                        label: Text(l.speakingCheckStatus),
                      ),
                    if (owner.canLeaveSelection)
                      TextButton(
                        onPressed: onChooseAnother,
                        child: Text(l.speakingChooseAnother),
                      ),
                    if (record.permanentlyDenied)
                      TextButton(
                        onPressed: recorder.openSettings,
                        child: Text(l.speakingSettings),
                      ),
                    const SizedBox(height: AppSpacing.space2),
                    Row(
                      key: const Key('speakingVoiceControls'),
                      children: [
                        SizedBox(
                          width: AppMetrics.touchTarget,
                          child: recording || preparing
                              ? IconButton(
                                  tooltip: l.speakingCancel,
                                  onPressed: recorder.cancel,
                                  icon: const Icon(Icons.close),
                                )
                              : null,
                        ),
                        Expanded(
                          child: Center(
                            child: AnimatedContainer(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : AppMetrics.stateChange,
                              curve: Curves.easeOutCubic,
                              width: recording
                                  ? AppMetrics.speakingWaveformWidth
                                  : AppMetrics.speakingMicrophone,
                              height: AppMetrics.speakingMicrophone,
                              child: IconButton.filled(
                                key: const Key('speakingMic'),
                                tooltip: recording
                                    ? l.speakingStop
                                    : l.speakingMic,
                                style: IconButton.styleFrom(
                                  shape: const StadiumBorder(),
                                  foregroundColor: colors.onPrimary,
                                ),
                                onPressed:
                                    preparing ||
                                        session.phase == SpeakingPhase.retrying
                                    ? null
                                    : recording
                                    ? recorder.stop
                                    : session.canRecord
                                    ? recorder.start
                                    : null,
                                icon: recording
                                    ? const _RecordingBars()
                                    : preparing
                                    ? const SizedBox.square(
                                        dimension: AppMetrics.icon,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.mic_rounded,
                                        size: AppSpacing.space8,
                                      ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: AppMetrics.touchTarget,
                          child: showHints
                              ? IconButton(
                                  key: const Key('speakingHints'),
                                  tooltip: l.speakingHints,
                                  onPressed: onToggleHints,
                                  isSelected: hintsVisible,
                                  icon: Icon(
                                    hintsVisible
                                        ? Icons.lightbulb
                                        : Icons.lightbulb_outline,
                                  ),
                                )
                              : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
}

final class _RecordingBars extends StatelessWidget {
  const _RecordingBars();
  @override
  Widget build(BuildContext context) =>
      BlocSelector<SpeakingRecorderCubit, SpeakingRecorderState, List<double>>(
        selector: (state) => state.amplitudes,
        builder: (context, values) => ExcludeSemantics(
          child: RepaintBoundary(
            child: SizedBox(
              key: const Key('speakingWaveform'),
              width: AppSpacing.space16,
              height: AppSpacing.space8,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(7, (i) {
                  final index = values.length - 7 + i;
                  final amplitude = index >= 0 ? values[index] : 0.0;
                  return AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : AppMetrics.stateChange,
                    curve: Curves.easeOut,
                    width: AppSpacing.space1,
                    height:
                        AppSpacing.space1 +
                        amplitude * (AppSpacing.space8 - AppSpacing.space1),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.onPrimary,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      );
}

String speakingDuration(Duration value) =>
    '${value.inMinutes}:${(value.inSeconds % 60).toString().padLeft(2, '0')}';
