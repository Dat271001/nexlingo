import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import '../../domain/entities/speaking_models.dart';
import '../bloc/speaking_audio_cubit.dart';
import '../bloc/speaking_recorder_cubit.dart';
import '../bloc/speaking_session_cubit.dart';

NexLingoMascotState speakingMascotState({
  required SpeakingRecordPhase recording,
  required SpeakingPlaybackPhase playback,
  required SpeakingPhase phase,
  required SpeakingSessionStatus? status,
}) {
  if (recording == SpeakingRecordPhase.recording) {
    return NexLingoMascotState.listening;
  }
  if (playback == SpeakingPlaybackPhase.playing) {
    return NexLingoMascotState.speaking;
  }
  if (phase == SpeakingPhase.report &&
      status == SpeakingSessionStatus.completed) {
    return NexLingoMascotState.success;
  }
  if (phase == SpeakingPhase.failure) return NexLingoMascotState.encouraging;
  if (playback == SpeakingPlaybackPhase.loading ||
      const {
        SpeakingPhase.starting,
        SpeakingPhase.waiting,
        SpeakingPhase.uploading,
        SpeakingPhase.retrying,
        SpeakingPhase.recovering,
        SpeakingPhase.ending,
      }.contains(phase)) {
    return NexLingoMascotState.thinking;
  }
  return NexLingoMascotState.idle;
}

final class SpeakingMascot extends StatelessWidget {
  const SpeakingMascot({super.key});

  @override
  Widget build(BuildContext context) {
    final recording = context.select(
      (SpeakingRecorderCubit c) => c.state.phase,
    );
    final playback = context.select((SpeakingAudioCubit c) => c.state.phase);
    final session = context.select(
      (SpeakingSessionCubit c) => (c.state.phase, c.state.session?.status),
    );
    return NexLingoMascot(
      size: 48,
      state: speakingMascotState(
        recording: recording,
        playback: playback,
        phase: session.$1,
        status: session.$2,
      ),
    );
  }
}
