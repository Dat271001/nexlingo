import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_audio_source.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_bookmark.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_mastery.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_minimal_pair.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_rule.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_playback_cubit.dart';

void main() {
  test(
    'a late play future cannot stop another clip, completion rewinds and replays',
    () async {
      final audio = FakeAudioPlaybackRepository();
      final repo = FakePronunciationLearningRepository();
      final cubit = PronunciationPlaybackCubit(
        pronunciationRepository: repo,
        playbackRepository: audio,
      );
      addTearDown(cubit.close);
      final gate = audio.pendingPlay = Completer<Result<void>>();
      final first = cubit.playRecording('me', 'record.wav');
      await Future<void>.delayed(Duration.zero);
      audio.events.add(PlaybackState.playing);
      expect(cubit.state.status, PronunciationPlaybackStatus.playing);
      const request = PronunciationAudioRequest(
        targetType: PronunciationAudioTargetType.exampleWord,
        text: null,
        directUrl: 'https://cdn.example/ref.mp3',
      );
      await cubit.play('ref', request);
      audio.events.add(PlaybackState.completed);
      expect(cubit.state.status, PronunciationPlaybackStatus.loading);
      audio.events.add(PlaybackState.playing);
      gate.complete(const Result.success(null));
      await first;
      expect(cubit.state.activeKey, 'ref');
      expect(audio.stopCount, 1);
      audio.events.add(PlaybackState.completed);
      expect(cubit.state.activeKey, isNull);
      expect(audio.pauses, 1);
      await cubit.play('ref', request);
      expect(repo.preparedRequests, hasLength(1));
      expect(audio.playedUrls, hasLength(2));
      audio.events.add(PlaybackState.playing);
      audio.events.add(PlaybackState.paused);
      expect(cubit.state.status, PronunciationPlaybackStatus.idle);
      await cubit.playRecording('me', 'record.wav');
      audio.events.add(PlaybackState.error);
      expect(cubit.state.status, PronunciationPlaybackStatus.failure);
      expect(cubit.state.activeKey, isNull);
      await cubit.stop();
      expect(cubit.state.status, PronunciationPlaybackStatus.idle);
    },
  );

  test(
    'plays real audio URL with null text and does not request TTS stream',
    () async {
      final pronunciationRepository = FakePronunciationLearningRepository();
      final playbackRepository = FakeAudioPlaybackRepository();
      final cubit = PronunciationPlaybackCubit(
        pronunciationRepository: pronunciationRepository,
        playbackRepository: playbackRepository,
      );

      await cubit.play(
        'sample-1',
        const PronunciationAudioRequest(
          targetType: PronunciationAudioTargetType.exampleWord,
          text: null,
          directUrl: 'https://cdn.example/cat.mp3',
        ),
      );

      expect(pronunciationRepository.preparedRequests, hasLength(1));
      expect(pronunciationRepository.ttsStreamFetchCount, 0);
      expect(
        playbackRepository.playedUrls,
        contains('https://cdn.example/cat.mp3'),
      );
    },
  );

  test(
    'uses backend-provided TTS URL with null text before fetching TTS stream',
    () async {
      final pronunciationRepository = FakePronunciationLearningRepository();
      final playbackRepository = FakeAudioPlaybackRepository();
      final cubit = PronunciationPlaybackCubit(
        pronunciationRepository: pronunciationRepository,
        playbackRepository: playbackRepository,
      );

      await cubit.play(
        'tts-url-1',
        const PronunciationAudioRequest(
          targetType: PronunciationAudioTargetType.exampleWord,
          text: null,
          ttsUrl: 'https://backend.example/tts/cat.mp3',
        ),
      );

      expect(pronunciationRepository.ttsStreamFetchCount, 0);
      expect(
        playbackRepository.playedUrls,
        contains('https://backend.example/tts/cat.mp3'),
      );
    },
  );

  test(
    'does not request TTS stream when audio URLs and text are unavailable',
    () async {
      for (final text in <String?>[null, '   ']) {
        final pronunciationRepository = FakePronunciationLearningRepository();
        final playbackRepository = FakeAudioPlaybackRepository();
        final cubit = PronunciationPlaybackCubit(
          pronunciationRepository: pronunciationRepository,
          playbackRepository: playbackRepository,
        );

        await cubit.play(
          'missing-audio-${text == null ? 'null' : 'blank'}',
          PronunciationAudioRequest(
            targetType: PronunciationAudioTargetType.exampleWord,
            text: text,
          ),
        );

        expect(pronunciationRepository.ttsStreamFetchCount, 0);
        expect(playbackRepository.playedUrls, isEmpty);
        expect(playbackRepository.playedFiles, isEmpty);
        expect(cubit.state.status, PronunciationPlaybackStatus.failure);
      }
    },
  );

  test('starting sample B stops sample A through one playback owner', () async {
    final pronunciationRepository = FakePronunciationLearningRepository();
    final playbackRepository = FakeAudioPlaybackRepository();
    final cubit = PronunciationPlaybackCubit(
      pronunciationRepository: pronunciationRepository,
      playbackRepository: playbackRepository,
    );

    await cubit.play(
      'sample-a',
      const PronunciationAudioRequest(
        targetType: PronunciationAudioTargetType.ttsWord,
        text: 'cat',
      ),
    );
    await cubit.play(
      'sample-b',
      const PronunciationAudioRequest(
        targetType: PronunciationAudioTargetType.ttsWord,
        text: 'bat',
      ),
    );

    expect(playbackRepository.stopCount, 1);
    expect(cubit.state.activeKey, 'sample-b');
  });

  test(
    'switching from temporary TTS source A releases A exactly once',
    () async {
      final pronunciationRepository = FakePronunciationLearningRepository(
        preparedSources: <PlayableAudioSource>[
          const PlayableAudioSource.file(
            'tmp/tts-a.mp3',
            isTemporaryFile: true,
          ),
          const PlayableAudioSource.url('https://cdn.example/b.mp3'),
        ],
      );
      final playbackRepository = FakeAudioPlaybackRepository();
      final cubit = PronunciationPlaybackCubit(
        pronunciationRepository: pronunciationRepository,
        playbackRepository: playbackRepository,
      );

      await cubit.play(
        'sample-a',
        const PronunciationAudioRequest(
          targetType: PronunciationAudioTargetType.ttsWord,
          text: 'cat',
        ),
      );
      await cubit.play(
        'sample-b',
        const PronunciationAudioRequest(
          targetType: PronunciationAudioTargetType.exampleWord,
          text: 'bat',
          directUrl: 'https://cdn.example/b.mp3',
        ),
      );

      expect(playbackRepository.stopCount, 1);
      expect(pronunciationRepository.releasedTemporarySources, <String>[
        'tmp/tts-a.mp3',
      ]);
      expect(cubit.state.activeKey, 'sample-b');
    },
  );

  test('releases prepared temporary B when stopping A fails', () async {
    final pronunciationRepository = FakePronunciationLearningRepository(
      preparedSources: <PlayableAudioSource>[
        const PlayableAudioSource.url('https://cdn.example/a.mp3'),
        const PlayableAudioSource.file('tmp/tts-b.mp3', isTemporaryFile: true),
      ],
    );
    final playbackRepository = FakeAudioPlaybackRepository(
      stopFailure: const AppFailure(
        code: AppErrorCode.unknown,
        message: 'Stop failed.',
      ),
    );
    final cubit = PronunciationPlaybackCubit(
      pronunciationRepository: pronunciationRepository,
      playbackRepository: playbackRepository,
    );

    await cubit.play(
      'sample-a',
      const PronunciationAudioRequest(
        targetType: PronunciationAudioTargetType.exampleWord,
        text: 'a',
      ),
    );
    await cubit.play(
      'sample-b',
      const PronunciationAudioRequest(
        targetType: PronunciationAudioTargetType.ttsWord,
        text: 'b',
      ),
    );

    expect(playbackRepository.playedFiles, isEmpty);
    expect(pronunciationRepository.releasedTemporarySources, <String>[
      'tmp/tts-b.mp3',
    ]);
    expect(cubit.state.status, PronunciationPlaybackStatus.failure);
  });

  test('closing during preparation releases a late temporary source', () async {
    final prepareCompleter = Completer<Result<PlayableAudioSource>>();
    final pronunciationRepository = FakePronunciationLearningRepository(
      prepareCompleter: prepareCompleter,
    );
    final playbackRepository = FakeAudioPlaybackRepository();
    final cubit = PronunciationPlaybackCubit(
      pronunciationRepository: pronunciationRepository,
      playbackRepository: playbackRepository,
    );

    final playFuture = cubit.play(
      'sample-late',
      const PronunciationAudioRequest(
        targetType: PronunciationAudioTargetType.ttsWord,
        text: 'late',
      ),
    );
    await Future<void>.delayed(Duration.zero);
    await cubit.close();
    prepareCompleter.complete(
      const Result.success(
        PlayableAudioSource.file('tmp/tts-late.mp3', isTemporaryFile: true),
      ),
    );
    await playFuture;

    expect(playbackRepository.playedFiles, isEmpty);
    expect(pronunciationRepository.releasedTemporarySources, <String>[
      'tmp/tts-late.mp3',
    ]);
  });

  test('closing releases the active temporary TTS source', () async {
    final pronunciationRepository = FakePronunciationLearningRepository(
      preparedSources: <PlayableAudioSource>[
        const PlayableAudioSource.file('tmp/tts-a.mp3', isTemporaryFile: true),
      ],
    );
    final playbackRepository = FakeAudioPlaybackRepository();
    final cubit = PronunciationPlaybackCubit(
      pronunciationRepository: pronunciationRepository,
      playbackRepository: playbackRepository,
    );

    await cubit.play(
      'sample-a',
      const PronunciationAudioRequest(
        targetType: PronunciationAudioTargetType.ttsWord,
        text: 'cat',
      ),
    );
    await cubit.close();

    expect(playbackRepository.stopCount, 1);
    expect(pronunciationRepository.releasedTemporarySources, <String>[
      'tmp/tts-a.mp3',
    ]);
  });
}

final class FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  FakePronunciationLearningRepository({
    List<PlayableAudioSource>? preparedSources,
    this.prepareCompleter,
  }) : _preparedSources = preparedSources ?? <PlayableAudioSource>[];

  final List<PlayableAudioSource> _preparedSources;
  final Completer<Result<PlayableAudioSource>>? prepareCompleter;
  final List<PronunciationAudioRequest> preparedRequests =
      <PronunciationAudioRequest>[];
  final List<String> releasedTemporarySources = <String>[];
  int ttsStreamFetchCount = 0;

  @override
  Future<Result<PlayableAudioSource>> prepareAudioSource(
    PronunciationAudioRequest request,
  ) async {
    preparedRequests.add(request);
    final completer = prepareCompleter;
    if (completer != null) {
      return completer.future;
    }
    if (_preparedSources.isNotEmpty) {
      return Result.success(_preparedSources.removeAt(0));
    }
    final location = request.directUrl ?? request.ttsUrl;
    if (location != null) {
      return Result.success(PlayableAudioSource.url(location));
    }
    if (request.text != null && request.text!.trim().isNotEmpty) {
      ttsStreamFetchCount++;
      return const Result.success(
        PlayableAudioSource.file('tmp/tts.mp3', isTemporaryFile: true),
      );
    }
    return const Result.success(PlayableAudioSource.unavailable());
  }

  @override
  Future<Result<void>> releaseTemporaryAudio(PlayableAudioSource source) async {
    if (source.isTemporaryFile) releasedTemporarySources.add(source.location);
    return const Result<void>.success(null);
  }

  @override
  Future<Result<List<IpaBookmark>>> getBookmarks() async =>
      const Result.success(<IpaBookmark>[]);

  @override
  Future<Result<IpaPhonemeDetail>> getPhonemeDetail(int id) async =>
      throw UnimplementedError();

  @override
  Future<Result<List<IpaPracticeHistoryItem>>> getPhonemeHistory(
    int phonemeId,
  ) async => const Result.success(<IpaPracticeHistoryItem>[]);

  @override
  Future<Result<List<IpaPhoneme>>> getPhonemes({
    IpaPhonemeTypeValue? type,
    bool? isCommonError,
  }) async => const Result.success(<IpaPhoneme>[]);

  @override
  Future<Result<IpaMasterySummary>> getMastery() async =>
      throw UnimplementedError();

  @override
  Future<Result<List<IpaMinimalPair>>> getMinimalPairs() async =>
      const Result.success(<IpaMinimalPair>[]);

  @override
  Future<Result<PronunciationRuleDetail>> getRuleDetail(int id) async =>
      throw UnimplementedError();

  @override
  Future<Result<List<PronunciationRule>>> getRules({
    PronunciationRuleCategoryValue? category,
  }) async => const Result.success(<PronunciationRule>[]);

  @override
  Future<Result<IpaPracticeResult>> submitPractice({
    required int exampleWordId,
    required RecordedAudio audio,
  }) async => throw UnimplementedError();

  @override
  Future<Result<IpaBookmarkState>> toggleBookmark(int phonemeId) async =>
      throw UnimplementedError();

  @override
  void invalidateAfterBookmarkSuccess({required int phonemeId}) {}

  @override
  void invalidateAfterPracticeSuccess({required int phonemeId}) {}
}

final class FakeAudioPlaybackRepository implements AudioPlaybackRepository {
  FakeAudioPlaybackRepository({this.stopFailure});

  final List<String> playedUrls = <String>[];
  final List<String> playedFiles = <String>[];
  final AppFailure? stopFailure;
  int stopCount = 0;

  @override
  Stream<PlaybackState> get playbackState => events.stream;
  final events = StreamController<PlaybackState>.broadcast(sync: true);
  Completer<Result<void>>? pendingPlay;
  int pauses = 0;

  @override
  Stream<Duration> get position => const Stream<Duration>.empty();

  @override
  Future<Result<void>> pause() async {
    pauses++;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> playFromFile(String filePath) async {
    playedFiles.add(filePath);
    if (pendingPlay case final gate?) return gate.future;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> playFromUrl(String url) async {
    playedUrls.add(url);
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> stop() async {
    stopCount++;
    final failure = stopFailure;
    if (failure != null) {
      return Result.failure(failure);
    }
    return const Result<void>.success(null);
  }
}
