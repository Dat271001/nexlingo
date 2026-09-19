import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_audio_cubit.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_recorder_cubit.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_session_cubit.dart';
import 'package:nexlingo/features/speaking/presentation/widgets/speaking_mascot.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';

void main() {
  NexLingoMascotState map({
    SpeakingRecordPhase record = SpeakingRecordPhase.idle,
    SpeakingPlaybackPhase audio = SpeakingPlaybackPhase.idle,
    SpeakingPhase phase = SpeakingPhase.ready,
    SpeakingSessionStatus status = SpeakingSessionStatus.ongoing,
  }) => speakingMascotState(
    recording: record,
    playback: audio,
    phase: phase,
    status: status,
  );
  test('actual recording and player states drive listening/speaking/idle', () {
    expect(
      map(record: SpeakingRecordPhase.recording),
      NexLingoMascotState.listening,
    );
    expect(
      map(audio: SpeakingPlaybackPhase.playing),
      NexLingoMascotState.speaking,
    );
    expect(map(), NexLingoMascotState.idle);
    expect(map(phase: SpeakingPhase.initial), NexLingoMascotState.idle);
    expect(map(phase: SpeakingPhase.waiting), NexLingoMascotState.thinking);
    expect(
      map(audio: SpeakingPlaybackPhase.loading),
      NexLingoMascotState.thinking,
    );
  });
  test(
    'success requires completed report, not accepted input or pending evaluation',
    () {
      expect(
        map(
          phase: SpeakingPhase.report,
          status: SpeakingSessionStatus.completed,
        ),
        NexLingoMascotState.success,
      );
      expect(
        map(
          phase: SpeakingPhase.report,
          status: SpeakingSessionStatus.evaluating,
        ),
        isNot(NexLingoMascotState.success),
      );
      expect(map(phase: SpeakingPhase.uploading), NexLingoMascotState.thinking);
      expect(
        map(phase: SpeakingPhase.failure),
        NexLingoMascotState.encouraging,
      );
    },
  );
}
