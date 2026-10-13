import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_audio_cubit.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_recorder_cubit.dart';

import '../speaking_fakes.dart';

class TestSpeakingPlayer extends Fake implements AudioPlaybackRepository {
  final states = StreamController<PlaybackState>.broadcast(sync: true);
  final played = <String>[];
  int stops = 0;
  @override
  Stream<PlaybackState> get playbackState => states.stream;
  @override
  Stream<Duration> get position => const Stream.empty();
  @override
  Future<Result<void>> stop() async {
    stops++;
    return const Result.success(null);
  }

  @override
  Future<Result<void>> playFromFile(String path) async {
    played.add(path);
    states.add(PlaybackState.playing);
    return const Result.success(null);
  }
}

class _Recorder extends Mock implements AudioRecordingRepository {}

class _WarmPlayer extends TestSpeakingPlayer
    implements PreparedAudioPlaybackRepository {
  int preparations = 0, pauses = 0;
  @override
  Future<void> prepare() async {
    preparations++;
  }

  @override
  Future<Result<void>> pause() async {
    pauses++;
    return const Result.success(null);
  }
}

class _Permission extends Mock implements PermissionRepository {}

class _SlowStopPlayer extends TestSpeakingPlayer {
  var stopping = Completer<Result<void>>();
  @override
  Future<Result<void>> stop() {
    stops++;
    return stopping.future;
  }
}

void main() {
  late SpeakingFakeRepository repo;
  late SpeakingFakeJournal journal;
  late TestSpeakingPlayer player;
  late SpeakingAudioCubit audio;
  setUp(() {
    repo = SpeakingFakeRepository();
    journal = SpeakingFakeJournal();
    player = TestSpeakingPlayer();
    audio = SpeakingAudioCubit(
      repository: repo,
      journal: journal,
      player: player,
    );
  });
  tearDown(() async {
    await audio.close();
    await player.states.close();
  });
  test(
    'download overlaps native stop, duplicate taps do not refetch',
    () async {
      final slow = _SlowStopPlayer();
      final cubit = SpeakingAudioCubit(
        repository: repo,
        journal: journal,
        player: slow,
      );
      final playing = cubit.play(42, 10);
      expect(repo.prepared, [10]);
      expect(slow.stopping.isCompleted, isFalse);
      await cubit.play(42, 10);
      expect(repo.prepared, [10]);
      expect(slow.played, isEmpty);
      slow.stopping.complete(const Result.success(null));
      await playing;
      expect(slow.played, ['response-10.mp3']);
      await cubit.close();
      await slow.states.close();
    },
  );
  test(
    'stop during overlapped download releases audio without playing',
    () async {
      final slow = _SlowStopPlayer();
      final cubit = SpeakingAudioCubit(
        repository: repo,
        journal: journal,
        player: slow,
      );
      final playing = cubit.play(42, 10);
      final stopped = cubit.stop();
      slow.stopping.complete(const Result.success(null));
      await Future.wait([playing, stopped]);
      expect(slow.played, isEmpty);
      expect(repo.released, ['response-10.mp3']);
      expect(cubit.state.phase, SpeakingPlaybackPhase.idle);
      await cubit.close();
      await slow.states.close();
    },
  );
  test('autoplay once on reconnect; manual replay always allowed', () async {
    await audio.autoplay(42, 10);
    await audio.autoplay(42, 10);
    expect(player.played, hasLength(1));
    await audio.play(42, 10);
    expect(player.played, hasLength(2));
    expect(repo.prepared, [10]);
    expect(player.stops, greaterThanOrEqualTo(2));
  });
  test(
    'replay while full stop is pending refetches instead of reusing released media',
    () async {
      final slow = _SlowStopPlayer()
        ..stopping.complete(const Result.success(null));
      final cubit = SpeakingAudioCubit(
        repository: repo,
        journal: journal,
        player: slow,
      );
      await cubit.play(42, 10);
      slow.stopping = Completer();
      final stopped = cubit.stop();
      final replayed = cubit.play(42, 10);
      expect(repo.prepared, [10, 10]);
      slow.stopping.complete(const Result.success(null));
      await Future.wait([stopped, replayed]);
      expect(slow.played, hasLength(2));
      expect(repo.released, hasLength(1));
      await cubit.close();
      await slow.states.close();
    },
  );
  test(
    'warm player prepares once, pauses without teardown and reuses active audio',
    () async {
      final warm = _WarmPlayer();
      final cubit = SpeakingAudioCubit(
        repository: repo,
        journal: journal,
        player: warm,
      );
      await cubit.prepare();
      await cubit.prepare();
      expect(warm.preparations, 1);
      expect(warm.played, isEmpty);
      await cubit.play(42, 10);
      await cubit.quiet();
      await cubit.play(42, 10);
      expect(warm.stops, 0);
      expect(warm.pauses, 3);
      expect(repo.prepared, [10]);
      await cubit.stop();
      expect(warm.stops, 1);
      expect(repo.released, hasLength(1));
      await cubit.close();
      await warm.states.close();
    },
  );
  test(
    'active audio is released on stop and refetched for a different session',
    () async {
      await audio.play(42, 10);
      await audio.play(43, 10);
      expect(repo.prepared, [10, 10]);
      expect(repo.released, hasLength(1));
      await audio.stop();
      expect(repo.released, hasLength(2));
    },
  );
  test('new owner retains account/session autoplay guard', () async {
    await audio.autoplay(42, 10);
    await audio.close();
    audio = SpeakingAudioCubit(
      repository: repo,
      journal: journal,
      player: player,
    );
    await audio.autoplay(42, 10);
    expect(player.played, hasLength(1));
  });
  test(
    'late platform start is cancelled once after close, without blocking close',
    () async {
      final recorder = _Recorder();
      final permission = _Permission();
      when(
        () => recorder.recordingDuration,
      ).thenAnswer((_) => const Stream.empty());
      when(() => recorder.amplitude).thenAnswer((_) => const Stream.empty());
      when(() => permission.requestMicrophonePermission()).thenAnswer(
        (_) async => const Result.success(MicrophonePermissionStatus.granted),
      );
      final started = Completer<void>();
      final pending = Completer<Result<void>>();
      when(() => recorder.startRecording()).thenAnswer((_) {
        started.complete();
        return pending.future;
      });
      final cancelled = Completer<void>();
      when(() => recorder.cancelRecording()).thenAnswer((_) async {
        cancelled.complete();
        return const Result.success(null);
      });
      final cubit = SpeakingRecorderCubit(
        recorder: recorder,
        permissions: permission,
        audio: audio,
      );
      final start = cubit.start();
      await started.future;
      await cubit.close();
      await cubit.close();
      expect(cubit.isClosed, true);
      expect(pending.isCompleted, false);
      final previous = cubit.state;
      pending.complete(const Result.success(null));
      await start;
      await cancelled.future;
      expect(cubit.state, same(previous));
      verify(() => recorder.cancelRecording()).called(1);
    },
  );
  test(
    'cancel while permission pending prevents delayed recorder start',
    () async {
      final recorder = _Recorder();
      final permission = _Permission();
      when(
        () => recorder.recordingDuration,
      ).thenAnswer((_) => const Stream.empty());
      when(() => recorder.amplitude).thenAnswer((_) => const Stream.empty());
      when(
        () => recorder.cancelRecording(),
      ).thenAnswer((_) async => const Result.success(null));
      final pending = Completer<Result<MicrophonePermissionStatus>>();
      when(
        () => permission.requestMicrophonePermission(),
      ).thenAnswer((_) => pending.future);
      final cubit = SpeakingRecorderCubit(
        recorder: recorder,
        permissions: permission,
        audio: audio,
      );
      final start = cubit.start();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.phase, SpeakingRecordPhase.preparing);
      await cubit.cancel();
      pending.complete(
        const Result.success(MicrophonePermissionStatus.granted),
      );
      await start;
      verifyNever(() => recorder.startRecording());
      await cubit.close();
    },
  );
  test(
    'microphone starts only after playback stop and permission; double tap locks',
    () async {
      final recorder = _Recorder();
      final permission = _Permission();
      when(
        () => recorder.recordingDuration,
      ).thenAnswer((_) => const Stream.empty());
      when(() => recorder.amplitude).thenAnswer((_) => const Stream.empty());
      when(
        () => recorder.cancelRecording(),
      ).thenAnswer((_) async => const Result.success(null));
      when(() => permission.requestMicrophonePermission()).thenAnswer(
        (_) async => const Result.success(MicrophonePermissionStatus.granted),
      );
      when(() => recorder.startRecording()).thenAnswer((_) async {
        expect(player.stops, greaterThan(0));
        return const Result.success(null);
      });
      final cubit = SpeakingRecorderCubit(
        recorder: recorder,
        permissions: permission,
        audio: audio,
      );
      await Future.wait([cubit.start(), cubit.start()]);
      verify(() => recorder.startRecording()).called(1);
      expect(cubit.state.phase, SpeakingRecordPhase.recording);
      await cubit.close();
    },
  );
  test(
    'finalized short recording is not rejected by a removed backend duration rule',
    () async {
      final recorder = _Recorder();
      final permission = _Permission();
      when(
        () => recorder.recordingDuration,
      ).thenAnswer((_) => const Stream.empty());
      when(() => recorder.amplitude).thenAnswer((_) => const Stream.empty());
      when(() => permission.requestMicrophonePermission()).thenAnswer(
        (_) async => const Result.success(MicrophonePermissionStatus.granted),
      );
      when(
        () => recorder.startRecording(),
      ).thenAnswer((_) async => const Result.success(null));
      when(() => recorder.stopRecording()).thenAnswer(
        (_) async => Result.success(
          RecordedAudio(
            filePath: 'short.wav',
            duration: const Duration(milliseconds: 700),
            format: AudioFormat.standard(),
          ),
        ),
      );
      final cubit = SpeakingRecorderCubit(
        recorder: recorder,
        permissions: permission,
        audio: audio,
      );
      await cubit.start();
      await cubit.stop();
      expect(cubit.state.phase, SpeakingRecordPhase.ready);
      expect(cubit.takeReady()!.filePath, 'short.wav');
      await cubit.close();
    },
  );
}
