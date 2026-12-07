import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/motion/audio_level_meter.dart';
import 'package:nexlingo/design_system/motion/motion_widgets.dart';

import '../bloc/speaking_recorder_cubit.dart';
import '../bloc/speaking_session_cubit.dart';
import 'speaking_chat_primitives.dart';

final class SpeakingVoiceComposer extends StatelessWidget {
  const SpeakingVoiceComposer({
    required this.session,
    required this.hintsVisible,
    required this.onToggleHints,
    this.hintsAvailable = true,
    this.onEnd,
    this.onRetry,
    super.key,
  });
  final SpeakingSessionState session;
  final bool hintsVisible;
  final VoidCallback onToggleHints;
  final bool hintsAvailable;
  final VoidCallback? onEnd, onRetry;
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<SpeakingRecorderCubit, SpeakingRecorderState>(
    buildWhen: (a, b) =>
        a.phase != b.phase ||
        a.duration != b.duration ||
        a.failure != b.failure,
    builder: (context, record) {
      final l = context.l10n;
      final recorder = context.read<SpeakingRecorderCubit>();
      final recording = record.phase == SpeakingRecordPhase.recording;
      final preparing =
          record.phase == SpeakingRecordPhase.preparing ||
          record.phase == SpeakingRecordPhase.stopping;
      final showHints =
          hintsAvailable &&
          !recording &&
          !preparing &&
          session.phase == SpeakingPhase.ready &&
          !session.pendingInput &&
          !session.endRequested;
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
                if (session.turnLimitReached) ...[
                  Text(
                    l.speakingTurnLimit,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  TextButton.icon(
                    key: const Key('speakingLimitEnd'),
                    onPressed: onEnd,
                    icon: const Icon(Icons.done_all),
                    label: Text(l.speakingEnd),
                  ),
                ] else if (session.session?.remainingStudentTurns
                    case final remaining?)
                  Text(
                    l.speakingTurnsLeft(remaining),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                if (recording)
                  Text(
                    speakingDuration(record.duration),
                    style: Theme.of(context).textTheme.labelSmall,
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
                          : onRetry != null
                          ? IconButton(
                              key: const Key('speakingRecover'),
                              tooltip: l.speakingRetry,
                              onPressed: onRetry,
                              icon: const Icon(Icons.refresh_rounded),
                            )
                          : record.permanentlyDenied
                          ? IconButton(
                              tooltip: l.speakingSettings,
                              onPressed: recorder.openSettings,
                              icon: const Icon(Icons.settings_outlined),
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
                              ? AppSpacing.space12 * 2
                              : AppMetrics.speakingMicrophone,
                          height: recording
                              ? AppMetrics.touchTarget + AppSpacing.space2
                              : AppMetrics.speakingMicrophone,
                          child: IconButton.filled(
                            key: const Key('speakingMic'),
                            tooltip: recording ? l.speakingStop : l.speakingMic,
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
                            icon: MotionGlyph(
                              state: recording
                                  ? 'recording'
                                  : preparing ||
                                        session.phase == SpeakingPhase.uploading
                                  ? 'busy'
                                  : 'idle',
                              child: recording
                                  ? Theme.of(context).platform ==
                                            TargetPlatform.iOS
                                        ? SpeakingTypingDots(
                                            label: l.speakingMic,
                                            color: colors.onPrimary,
                                          )
                                        : const _RecordingBars()
                                  : preparing ||
                                        session.phase == SpeakingPhase.uploading
                                  ? TickerMode(
                                      enabled: !MediaQuery.disableAnimationsOf(
                                        context,
                                      ),
                                      child: const SizedBox.square(
                                        dimension: AppMetrics.icon,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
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
                    ),
                    SizedBox(
                      width: AppMetrics.touchTarget,
                      child: showHints
                          ? IconButton(
                              key: const Key('speakingHints'),
                              tooltip: l.speakingHints,
                              onPressed: onToggleHints,
                              isSelected: hintsVisible,
                              icon: session.hintsLoading
                                  ? TickerMode(
                                      enabled: !MediaQuery.disableAnimationsOf(
                                        context,
                                      ),
                                      child: const SizedBox.square(
                                        dimension: AppMetrics.iconSmall,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    )
                                  : Icon(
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
          child: AudioLevelMeter(
            key: const Key('speakingWaveform'),
            width: AppSpacing.space16,
            height: AppSpacing.space8,
            color: Theme.of(context).colorScheme.onPrimary,
            barWidth: AppSpacing.space1,
            levels: List.generate(7, (i) {
              final index = values.length - 7 + i;
              final amplitude = index >= 0 ? values[index] : 0.0;
              return (AppSpacing.space1 +
                      amplitude * (AppSpacing.space8 - AppSpacing.space1)) /
                  AppSpacing.space8;
            }),
          ),
        ),
      );
}

String speakingDuration(Duration value) =>
    '${value.inMinutes}:${(value.inSeconds % 60).toString().padLeft(2, '0')}';
