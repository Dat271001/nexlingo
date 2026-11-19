import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_example_word.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_practice_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_practice_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_practice_state.dart';

void main() {
  test(
    'loads target from detail and reaches ready when example belongs to phoneme',
    () async {
      final repository = FakePronunciationLearningRepository(
        detail: sampleIpaDetail(),
      );
      final bloc = IpaPracticeBloc(
        repository: repository,
        recordingRepository: FakeAudioRecordingRepository(),
        playbackRepository: FakeAudioPlaybackRepository(),
        permissionRepository: FakePermissionRepository.granted(),
      );
      addTearDown(bloc.close);

      bloc.add(const IpaPracticeStarted(phonemeId: 1, exampleWordId: 10));

      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<IpaPracticeState>(
            (state) =>
                state.status == IpaPracticeStatus.ready &&
                state.phoneme?.symbol == '/i:/' &&
                state.phoneme?.name.en == 'Long ee' &&
                state.target?.exampleWord.id == 10,
          ),
        ),
      );
      expect(repository.detailCalls, <int>[1]);
      expect(repository.practiceSubmissions, isEmpty);
    },
  );

  test('target mismatch fails before recording or upload', () async {
    final repository = FakePronunciationLearningRepository(
      detail: sampleIpaDetail(),
    );
    final recordingRepository = FakeAudioRecordingRepository();
    final bloc = IpaPracticeBloc(
      repository: repository,
      recordingRepository: recordingRepository,
      playbackRepository: FakeAudioPlaybackRepository(),
      permissionRepository: FakePermissionRepository.granted(),
    );
    addTearDown(bloc.close);

    bloc.add(const IpaPracticeStarted(phonemeId: 1, exampleWordId: 999));
    await expectLater(
      bloc.stream,
      emitsThrough(
        predicate<IpaPracticeState>(
          (state) =>
              state.status == IpaPracticeStatus.failure &&
              state.failureReason == IpaPracticeFailureReason.targetMismatch,
        ),
      ),
    );

    expect(repository.practiceSubmissions, isEmpty);
    expect(recordingRepository.startCalls, 0);
  });

  test('invalid route ids fail without loading detail', () async {
    final repository = FakePronunciationLearningRepository(
      detail: sampleIpaDetail(),
    );
    final bloc = IpaPracticeBloc(
      repository: repository,
      recordingRepository: FakeAudioRecordingRepository(),
      playbackRepository: FakeAudioPlaybackRepository(),
      permissionRepository: FakePermissionRepository.granted(),
    );
    addTearDown(bloc.close);

    bloc.add(const IpaPracticeStarted(phonemeId: -1, exampleWordId: 10));

    await expectLater(
      bloc.stream,
      emitsThrough(
        predicate<IpaPracticeState>(
          (state) =>
              state.status == IpaPracticeStatus.failure &&
              state.failureReason == IpaPracticeFailureReason.invalidRoute,
        ),
      ),
    );
    expect(repository.detailCalls, isEmpty);
  });

  test(
    'start and stop recording retains RecordedAudio in recorded state',
    () async {
      final recordingRepository = FakeAudioRecordingRepository(
        stoppedAudio: const RecordedAudio(
          filePath: 'test/fixtures/audio/sample.wav',
          duration: Duration(seconds: 2),
          format: AudioFormat(
            mimeType: 'audio/wav',
            sampleRate: 16000,
            channels: 1,
            bitDepth: 16,
          ),
        ),
      );
      final bloc = await readyPracticeBloc(
        recordingRepository: recordingRepository,
      );
      addTearDown(bloc.close);

      bloc.add(const IpaPracticeRecordPressed());
      bloc.add(const IpaPracticeStopRecordingPressed());

      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<IpaPracticeState>(
            (state) =>
                state.status == IpaPracticeStatus.recorded &&
                state.recordedAudio?.filePath.endsWith('sample.wav') == true,
          ),
        ),
      );
      expect(recordingRepository.startCalls, 1);
      expect(recordingRepository.stopCalls, 1);
    },
  );

  test(
    'permission denied blocks recording without touching recorder',
    () async {
      final recordingRepository = FakeAudioRecordingRepository();
      final bloc = IpaPracticeBloc(
        repository: FakePronunciationLearningRepository(
          detail: sampleIpaDetail(),
        ),
        recordingRepository: recordingRepository,
        playbackRepository: FakeAudioPlaybackRepository(),
        permissionRepository: FakePermissionRepository.denied(),
      );
      addTearDown(bloc.close);

      bloc.add(const IpaPracticeStarted(phonemeId: 1, exampleWordId: 10));

      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<IpaPracticeState>(
            (state) => state.status == IpaPracticeStatus.permissionDenied,
          ),
        ),
      );
      expect(recordingRepository.startCalls, 0);
    },
  );

  test('duration and amplitude streams update only while recording', () async {
    final recordingRepository = FakeAudioRecordingRepository();
    final bloc = await readyPracticeBloc(
      recordingRepository: recordingRepository,
    );
    addTearDown(bloc.close);

    bloc.add(const IpaPracticeRecordPressed());
    await expectLater(
      bloc.stream,
      emitsThrough(
        predicate<IpaPracticeState>(
          (state) => state.status == IpaPracticeStatus.recording,
        ),
      ),
    );

    recordingRepository.emitDuration(const Duration(seconds: 3));
    recordingRepository.emitAmplitude(0.72);

    await expectLater(
      bloc.stream,
      emitsThrough(
        predicate<IpaPracticeState>(
          (state) =>
              state.status == IpaPracticeStatus.recording &&
              state.recordingDuration == const Duration(seconds: 3) &&
              state.amplitude == 0.72,
        ),
      ),
    );
  });

  test('record again deletes previous recording before replacing it', () async {
    final firstAudio = RecordedAudio(
      filePath: 'first.wav',
      duration: const Duration(seconds: 1),
      format: AudioFormat.standard(),
    );
    final secondAudio = RecordedAudio(
      filePath: 'second.wav',
      duration: const Duration(seconds: 2),
      format: AudioFormat.standard(),
    );
    final recordingRepository = FakeAudioRecordingRepository(
      stoppedAudios: <RecordedAudio>[firstAudio, secondAudio],
    );
    final bloc = await readyPracticeBloc(
      recordingRepository: recordingRepository,
    );
    addTearDown(bloc.close);

    bloc.add(const IpaPracticeRecordPressed());
    bloc.add(const IpaPracticeStopRecordingPressed());
    await expectLater(
      bloc.stream,
      emitsThrough(
        predicate<IpaPracticeState>(
          (state) => state.recordedAudio?.filePath == 'first.wav',
        ),
      ),
    );

    bloc.add(const IpaPracticeRecordAgainPressed());
    bloc.add(const IpaPracticeStopRecordingPressed());
    await expectLater(
      bloc.stream,
      emitsThrough(
        predicate<IpaPracticeState>(
          (state) =>
              state.status == IpaPracticeStatus.recorded &&
              state.recordedAudio?.filePath == 'second.wav',
        ),
      ),
    );

    expect(recordingRepository.deletedPaths, contains('first.wav'));
  });

  test(
    'record again serializes before submit so stale recording is not uploaded',
    () async {
      final firstAudio = RecordedAudio(
        filePath: 'first.wav',
        duration: const Duration(seconds: 1),
        format: AudioFormat.standard(),
      );
      final secondAudio = RecordedAudio(
        filePath: 'second.wav',
        duration: const Duration(seconds: 2),
        format: AudioFormat.standard(),
      );
      final recordingRepository = GatedDeleteAudioRecordingRepository(
        stoppedAudios: <RecordedAudio>[firstAudio, secondAudio],
      );
      final repository = FakePronunciationLearningRepository(
        detail: sampleIpaDetail(),
      );
      final bloc = await readyPracticeBloc(
        recordingRepository: recordingRepository,
        repository: repository,
      );
      addTearDown(bloc.close);

      bloc.add(const IpaPracticeRecordPressed());
      bloc.add(const IpaPracticeStopRecordingPressed());
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<IpaPracticeState>(
            (state) =>
                state.status == IpaPracticeStatus.recorded &&
                state.recordedAudio?.filePath == 'first.wav',
          ),
        ),
      );

      bloc.add(const IpaPracticeRecordAgainPressed());
      await recordingRepository.deleteStarted;
      bloc.add(const IpaPracticeSubmitPressed());

      try {
        await pumpEventQueue(times: 5);
        expect(repository.practiceSubmissions, isEmpty);
      } finally {
        recordingRepository.releaseDelete();
      }

      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<IpaPracticeState>(
            (state) => state.status == IpaPracticeStatus.recording,
          ),
        ),
      );
      await pumpEventQueue(times: 5);

      expect(repository.practiceSubmissions, isEmpty);
    },
  );

  test(
    'play recording uses learner file and returns to recorded on completion',
    () async {
      final playbackRepository = FakeAudioPlaybackRepository();
      final recordingRepository = FakeAudioRecordingRepository(
        stoppedAudio: RecordedAudio(
          filePath: 'learner.wav',
          duration: const Duration(seconds: 2),
          format: AudioFormat.standard(),
        ),
      );
      final bloc = await readyPracticeBloc(
        recordingRepository: recordingRepository,
        playbackRepository: playbackRepository,
      );
      addTearDown(bloc.close);

      bloc.add(const IpaPracticeRecordPressed());
      bloc.add(const IpaPracticeStopRecordingPressed());
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<IpaPracticeState>(
            (state) => state.status == IpaPracticeStatus.recorded,
          ),
        ),
      );

      bloc.add(const IpaPracticePlayRecordingPressed());
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<IpaPracticeState>(
            (state) => state.status == IpaPracticeStatus.playingRecording,
          ),
        ),
      );
      expect(playbackRepository.playedFiles, <String>['learner.wav']);

      playbackRepository.emitPlaybackState(PlaybackState.completed);
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<IpaPracticeState>(
            (state) => state.status == IpaPracticeStatus.recorded,
          ),
        ),
      );
    },
  );

  test('rapid submit taps create one scoring request', () async {
    final repository = SlowPronunciationLearningRepository(
      result: const IpaPracticeResult(
        overallScore: 92,
        fluencyScore: 90,
        completenessScore: 91,
        stressCorrect: true,
        phonemeScores: <IpaPhonemeScore>[],
      ),
    );
    final bloc = await recordedPracticeBloc(repository: repository);
    addTearDown(bloc.close);

    bloc.add(const IpaPracticeSubmitPressed());
    bloc.add(const IpaPracticeSubmitPressed());

    await expectLater(
      bloc.stream,
      emitsThrough(
        predicate<IpaPracticeState>(
          (state) =>
              state.status == IpaPracticeStatus.result &&
              state.result?.overallScore == 92,
        ),
      ),
    );
    expect(repository.practiceSubmissions, hasLength(1));
    expect(repository.invalidatedPracticePhonemeIds, <int>[1]);
  });

  test(
    'close waits for pending submit before deleting retained recording',
    () async {
      final submitCompleter = Completer<Result<IpaPracticeResult>>();
      final recordingRepository = FakeAudioRecordingRepository(
        stoppedAudio: RecordedAudio(
          filePath: 'retained-upload.wav',
          duration: const Duration(seconds: 2),
          format: AudioFormat.standard(),
        ),
      );
      final repository = FakePronunciationLearningRepository(
        detail: sampleIpaDetail(),
        submitResultFuture: submitCompleter.future,
      );
      final bloc = await recordedPracticeBloc(
        recordingRepository: recordingRepository,
        repository: repository,
      );

      bloc.add(const IpaPracticeSubmitPressed());
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<IpaPracticeState>(
            (state) => state.status == IpaPracticeStatus.submitting,
          ),
        ),
      );
      expect(repository.practiceSubmissions, hasLength(1));

      var closeCompleted = false;
      final closeFuture = bloc.close().then((_) {
        closeCompleted = true;
      });
      await pumpEventQueue(times: 5);

      try {
        expect(recordingRepository.deletedPaths, isEmpty);
        expect(closeCompleted, isFalse);
      } finally {
        if (!submitCompleter.isCompleted) {
          submitCompleter.complete(
            const Result<IpaPracticeResult>.success(
              IpaPracticeResult(
                overallScore: 92,
                phonemeScores: <IpaPhonemeScore>[],
              ),
            ),
          );
        }
        await closeFuture;
      }

      expect(recordingRepository.deletedPaths, <String>['retained-upload.wav']);
      expect(closeCompleted, isTrue);
    },
  );

  test(
    'upload failure preserves valid recording and allows explicit retry',
    () async {
      final repository = FakePronunciationLearningRepository(
        detail: sampleIpaDetail(),
        submitResults: const <Result<IpaPracticeResult>>[
          Result<IpaPracticeResult>.failure(
            AppFailure(
              code: AppErrorCode.networkUnavailable,
              message: 'offline',
            ),
          ),
          Result<IpaPracticeResult>.success(
            IpaPracticeResult(
              overallScore: 81,
              phonemeScores: <IpaPhonemeScore>[],
            ),
          ),
        ],
      );
      final bloc = await recordedPracticeBloc(repository: repository);
      addTearDown(bloc.close);

      bloc.add(const IpaPracticeSubmitPressed());

      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<IpaPracticeState>(
            (state) =>
                state.status == IpaPracticeStatus.recorded &&
                state.recordedAudio != null &&
                state.failure?.code == AppErrorCode.networkUnavailable,
          ),
        ),
      );
      expect(repository.practiceSubmissions, hasLength(1));
      final retainedPath = repository.practiceSubmissions.single.audio.filePath;

      bloc.add(const IpaPracticeSubmitPressed());

      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<IpaPracticeState>(
            (state) =>
                state.status == IpaPracticeStatus.result &&
                state.result?.overallScore == 81,
          ),
        ),
      );
      expect(repository.practiceSubmissions, hasLength(2));
      expect(repository.practiceSubmissions.last.audio.filePath, retainedPath);
    },
  );

  test('practice again clears result and old recording', () async {
    final recordingRepository = FakeAudioRecordingRepository(
      stoppedAudio: RecordedAudio(
        filePath: 'learner.wav',
        duration: const Duration(seconds: 2),
        format: AudioFormat.standard(),
      ),
    );
    final bloc = await recordedPracticeBloc(
      recordingRepository: recordingRepository,
      repository: FakePronunciationLearningRepository(
        detail: sampleIpaDetail(),
        submitResult: const IpaPracticeResult(
          overallScore: 92,
          phonemeScores: <IpaPhonemeScore>[],
        ),
      ),
    );
    addTearDown(bloc.close);

    bloc.add(const IpaPracticeSubmitPressed());
    await expectLater(
      bloc.stream,
      emitsThrough(
        predicate<IpaPracticeState>(
          (state) => state.status == IpaPracticeStatus.result,
        ),
      ),
    );

    bloc.add(const IpaPracticeTryAgainPressed());

    await expectLater(
      bloc.stream,
      emitsThrough(
        predicate<IpaPracticeState>(
          (state) =>
              state.status == IpaPracticeStatus.ready &&
              state.recordedAudio == null &&
              state.result == null,
        ),
      ),
    );
    expect(recordingRepository.deletedPaths, contains('learner.wav'));
  });

  test(
    'close cancels active recording and deletes retained recording',
    () async {
      final recordingRepository = FakeAudioRecordingRepository(
        stoppedAudio: RecordedAudio(
          filePath: 'cleanup.wav',
          duration: const Duration(seconds: 2),
          format: AudioFormat.standard(),
        ),
      );
      final bloc = await readyPracticeBloc(
        recordingRepository: recordingRepository,
      );

      bloc.add(const IpaPracticeRecordPressed());
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<IpaPracticeState>(
            (state) => state.status == IpaPracticeStatus.recording,
          ),
        ),
      );
      await bloc.close();

      expect(recordingRepository.cancelCalls, 1);

      final secondBloc = await readyPracticeBloc(
        recordingRepository: recordingRepository,
      );
      secondBloc.add(const IpaPracticeRecordPressed());
      secondBloc.add(const IpaPracticeStopRecordingPressed());
      await expectLater(
        secondBloc.stream,
        emitsThrough(
          predicate<IpaPracticeState>(
            (state) => state.status == IpaPracticeStatus.recorded,
          ),
        ),
      );

      await secondBloc.close();
      expect(recordingRepository.deletedPaths, contains('cleanup.wav'));
    },
  );

  test(
    'result state replays local learner recording without leaving result status',
    () async {
      final playbackRepository = FakeAudioPlaybackRepository();
      final recordingRepository = FakeAudioRecordingRepository(
        stoppedAudio: RecordedAudio(
          filePath: 'student-result.wav',
          duration: const Duration(seconds: 2),
          format: AudioFormat.standard(),
        ),
      );
      final bloc = await recordedPracticeBloc(
        recordingRepository: recordingRepository,
        playbackRepository: playbackRepository,
      );
      addTearDown(bloc.close);

      bloc.add(const IpaPracticeSubmitPressed());
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<IpaPracticeState>(
            (state) => state.status == IpaPracticeStatus.result,
          ),
        ),
      );

      bloc.add(const IpaPracticePlayRecordingPressed());
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<IpaPracticeState>(
            (state) =>
                state.status == IpaPracticeStatus.result &&
                state.isPlayingResultRecording,
          ),
        ),
      );
      expect(playbackRepository.playedFiles, <String>['student-result.wav']);

      playbackRepository.emitPlaybackState(PlaybackState.completed);
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<IpaPracticeState>(
            (state) =>
                state.status == IpaPracticeStatus.result &&
                !state.isPlayingResultRecording &&
                state.result?.overallScore == 90,
          ),
        ),
      );
    },
  );
}

Future<IpaPracticeBloc> readyPracticeBloc({
  FakeAudioRecordingRepository? recordingRepository,
  FakeAudioPlaybackRepository? playbackRepository,
  FakePermissionRepository? permissionRepository,
  FakePronunciationLearningRepository? repository,
}) async {
  final bloc = IpaPracticeBloc(
    repository:
        repository ??
        FakePronunciationLearningRepository(detail: sampleIpaDetail()),
    recordingRepository: recordingRepository ?? FakeAudioRecordingRepository(),
    playbackRepository: playbackRepository ?? FakeAudioPlaybackRepository(),
    permissionRepository:
        permissionRepository ?? FakePermissionRepository.granted(),
  );
  bloc.add(const IpaPracticeStarted(phonemeId: 1, exampleWordId: 10));
  await expectLater(
    bloc.stream,
    emitsThrough(
      predicate<IpaPracticeState>(
        (state) => state.status == IpaPracticeStatus.ready,
      ),
    ),
  );
  return bloc;
}

Future<IpaPracticeBloc> recordedPracticeBloc({
  FakeAudioRecordingRepository? recordingRepository,
  FakeAudioPlaybackRepository? playbackRepository,
  FakePermissionRepository? permissionRepository,
  FakePronunciationLearningRepository? repository,
}) async {
  final bloc = await readyPracticeBloc(
    recordingRepository: recordingRepository,
    playbackRepository: playbackRepository,
    permissionRepository: permissionRepository,
    repository: repository,
  );
  bloc.add(const IpaPracticeRecordPressed());
  await expectLater(
    bloc.stream,
    emitsThrough(
      predicate<IpaPracticeState>(
        (state) => state.status == IpaPracticeStatus.recording,
      ),
    ),
  );
  bloc.add(const IpaPracticeStopRecordingPressed());
  await expectLater(
    bloc.stream,
    emitsThrough(
      predicate<IpaPracticeState>(
        (state) => state.status == IpaPracticeStatus.recorded,
      ),
    ),
  );
  return bloc;
}

final class FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  FakePronunciationLearningRepository({
    required this.detail,
    this.failure,
    this.submitFailure,
    this.submitResultFuture,
    this.submitResult = const IpaPracticeResult(
      overallScore: 90,
      phonemeScores: <IpaPhonemeScore>[],
    ),
    List<Result<IpaPracticeResult>>? submitResults,
  }) : _submitResults = submitResults;

  final IpaPhonemeDetail detail;
  final AppFailure? failure;
  final AppFailure? submitFailure;
  final Future<Result<IpaPracticeResult>>? submitResultFuture;
  final IpaPracticeResult submitResult;
  final List<Result<IpaPracticeResult>>? _submitResults;
  final List<int> detailCalls = <int>[];
  final List<({int exampleWordId, RecordedAudio audio})> practiceSubmissions =
      <({int exampleWordId, RecordedAudio audio})>[];
  final List<int> invalidatedPracticePhonemeIds = <int>[];
  int _submitIndex = 0;

  @override
  Future<Result<IpaPhonemeDetail>> getPhonemeDetail(int id) async {
    detailCalls.add(id);
    final failure = this.failure;
    if (failure != null) {
      return Result<IpaPhonemeDetail>.failure(failure);
    }
    return Result<IpaPhonemeDetail>.success(detail);
  }

  @override
  Future<Result<IpaPracticeResult>> submitPractice({
    required int exampleWordId,
    required RecordedAudio audio,
  }) async {
    practiceSubmissions.add((exampleWordId: exampleWordId, audio: audio));
    final submitResultFuture = this.submitResultFuture;
    if (submitResultFuture != null) {
      return submitResultFuture;
    }
    final scriptedResult = _nextSubmitResult();
    if (scriptedResult != null) {
      return scriptedResult;
    }
    final failure = submitFailure;
    if (failure != null) {
      return Result<IpaPracticeResult>.failure(failure);
    }
    return Result<IpaPracticeResult>.success(submitResult);
  }

  @override
  void invalidateAfterPracticeSuccess({required int phonemeId}) {
    invalidatedPracticePhonemeIds.add(phonemeId);
  }

  Result<IpaPracticeResult>? _nextSubmitResult() {
    final submitResults = _submitResults;
    if (submitResults == null || submitResults.isEmpty) {
      return null;
    }
    final index = _submitIndex < submitResults.length
        ? _submitIndex
        : submitResults.length - 1;
    _submitIndex += 1;
    return submitResults[index];
  }
}

final class SlowPronunciationLearningRepository
    extends FakePronunciationLearningRepository {
  SlowPronunciationLearningRepository({required IpaPracticeResult result})
    : super(detail: sampleIpaDetail(), submitResult: result);

  @override
  Future<Result<IpaPracticeResult>> submitPractice({
    required int exampleWordId,
    required RecordedAudio audio,
  }) async {
    practiceSubmissions.add((exampleWordId: exampleWordId, audio: audio));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return Result<IpaPracticeResult>.success(submitResult);
  }
}

final class FakeAudioRecordingRepository implements AudioRecordingRepository {
  FakeAudioRecordingRepository({
    RecordedAudio? stoppedAudio,
    List<RecordedAudio>? stoppedAudios,
  }) : _stoppedAudios =
           stoppedAudios ??
           <RecordedAudio>[
             stoppedAudio ??
                 RecordedAudio(
                   filePath: 'recording.wav',
                   duration: const Duration(seconds: 2),
                   format: AudioFormat.standard(),
                 ),
           ];

  final StreamController<Duration> _durationController =
      StreamController<Duration>.broadcast();
  final StreamController<double> _amplitudeController =
      StreamController<double>.broadcast();
  final List<RecordedAudio> _stoppedAudios;
  final List<String> deletedPaths = <String>[];
  int startCalls = 0;
  int stopCalls = 0;
  int cancelCalls = 0;

  @override
  Stream<double> get amplitude => _amplitudeController.stream;

  @override
  Future<Result<void>> cancelRecording() async {
    cancelCalls += 1;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> deleteRecording(String filePath) async {
    deletedPaths.add(filePath);
    return const Result<void>.success(null);
  }

  @override
  Stream<Duration> get recordingDuration => _durationController.stream;

  @override
  Future<Result<void>> startRecording() async {
    startCalls += 1;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<RecordedAudio>> stopRecording() async {
    stopCalls += 1;
    final audio = _stoppedAudios.length > 1
        ? _stoppedAudios.removeAt(0)
        : _stoppedAudios.first;
    return Result<RecordedAudio>.success(audio);
  }

  void emitDuration(Duration duration) {
    _durationController.add(duration);
  }

  void emitAmplitude(double amplitude) {
    _amplitudeController.add(amplitude);
  }
}

final class GatedDeleteAudioRecordingRepository
    extends FakeAudioRecordingRepository {
  GatedDeleteAudioRecordingRepository({required super.stoppedAudios});

  final Completer<void> _deleteStarted = Completer<void>();
  final Completer<void> _deleteReleased = Completer<void>();

  Future<void> get deleteStarted => _deleteStarted.future;

  @override
  Future<Result<void>> deleteRecording(String filePath) async {
    deletedPaths.add(filePath);
    if (!_deleteStarted.isCompleted) {
      _deleteStarted.complete();
    }
    await _deleteReleased.future;
    return const Result<void>.success(null);
  }

  void releaseDelete() {
    if (!_deleteReleased.isCompleted) {
      _deleteReleased.complete();
    }
  }
}

final class FakeAudioPlaybackRepository implements AudioPlaybackRepository {
  final StreamController<PlaybackState> _playbackController =
      StreamController<PlaybackState>.broadcast();
  final List<String> playedFiles = <String>[];
  int stopCalls = 0;

  @override
  Stream<PlaybackState> get playbackState => _playbackController.stream;

  @override
  Future<Result<void>> pause() async => const Result<void>.success(null);

  @override
  Future<Result<void>> playFromFile(String filePath) async {
    playedFiles.add(filePath);
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> playFromUrl(String url) async {
    return const Result<void>.success(null);
  }

  @override
  Stream<Duration> get position => const Stream<Duration>.empty();

  @override
  Future<Result<void>> stop() async {
    stopCalls += 1;
    return const Result<void>.success(null);
  }

  void emitPlaybackState(PlaybackState state) {
    _playbackController.add(state);
  }
}

final class FakePermissionRepository implements PermissionRepository {
  FakePermissionRepository({
    required this.checkedStatus,
    required this.requestedStatus,
  });

  factory FakePermissionRepository.granted() {
    return FakePermissionRepository(
      checkedStatus: MicrophonePermissionStatus.granted,
      requestedStatus: MicrophonePermissionStatus.granted,
    );
  }

  factory FakePermissionRepository.denied() {
    return FakePermissionRepository(
      checkedStatus: MicrophonePermissionStatus.denied,
      requestedStatus: MicrophonePermissionStatus.denied,
    );
  }

  final MicrophonePermissionStatus checkedStatus;
  final MicrophonePermissionStatus requestedStatus;
  int checkCalls = 0;
  int requestCalls = 0;
  int openSettingsCalls = 0;

  @override
  Future<Result<MicrophonePermissionStatus>> checkMicrophonePermission() async {
    checkCalls += 1;
    return Result<MicrophonePermissionStatus>.success(checkedStatus);
  }

  @override
  Future<Result<void>> openAppSettings() async {
    openSettingsCalls += 1;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<MicrophonePermissionStatus>>
  requestMicrophonePermission() async {
    requestCalls += 1;
    return Result<MicrophonePermissionStatus>.success(requestedStatus);
  }
}

IpaPhonemeDetail sampleIpaDetail({int phonemeId = 1}) {
  return IpaPhonemeDetail(
    phoneme: IpaPhoneme(
      id: phonemeId,
      symbol: '/i:/',
      type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
      name: const BackendLocalizedText(en: 'Long ee'),
      isCommonVietnameseError: true,
      audioMaleUrl: 'https://audio.example.test/i-male.mp3',
    ),
    pronunciationTip: const BackendLocalizedText(en: 'Keep the sound long.'),
    examples: const <IpaExampleWord>[
      IpaExampleWord(
        id: 10,
        word: 'sheep',
        ipaTranscription: '/shi:p/',
        audioUrl: 'https://audio.example.test/sheep.mp3',
      ),
    ],
  );
}
