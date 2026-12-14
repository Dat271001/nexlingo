import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/cache_policy.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/network/network_config.dart';
import 'package:nexlingo/features/pronunciation/data/data_sources/pronunciation_learning_remote_data_source.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_learning_dtos.dart';
import 'package:nexlingo/features/pronunciation/data/repositories/pronunciation_learning_repository_impl.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_audio_source.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

import '../../../../helpers/fakes/fake_token_storage.dart';

final class FakePronunciationLearningRemoteDataSource
    implements PronunciationLearningRemoteDataSource {
  FakePronunciationLearningRemoteDataSource({
    required this.phonemes,
    required this.bookmark,
    this.submitResult = const IpaPracticeResultEnvelopeDto(
      success: true,
      data: PronunciationResultResponseDto(),
    ),
    this.submitFailure,
    this.detail = const IpaPhonemeDetailEnvelopeDto(
      success: true,
      data: IpaPhonemeDetailResponseDto(
        id: 1,
        symbol: '/i:/',
        exampleWords: <IpaExampleWordResponseDto>[],
      ),
    ),
    this.detailFailure,
    this.history = const IpaPracticeHistoryEnvelopeDto(
      success: true,
      data: IpaPracticeHistoryPageDto(
        currentPage: 0,
        pageSize: 20,
        totalPages: 0,
        totalElements: 0,
        content: <IpaPracticeHistoryResponseDto>[],
      ),
    ),
    this.historyFailure,
    this.historyDetail = const IpaPracticeHistoryDetailEnvelopeDto(
      success: true,
      data: IpaPracticeHistoryDetailResponseDto(
        practiceId: 52,
        exampleWordId: 20,
        phonemeId: 10,
        word: 'ball',
        syllables: <SyllableScoreDto>[],
      ),
    ),
    this.historyDetailFailure,
    this.mastery = const IpaMasteryEnvelopeDto(
      success: true,
      data: IpaMasterySummaryResponseDto(),
    ),
    this.bookmarks = const IpaBookmarksEnvelopeDto(
      success: true,
      data: <IpaPhonemeBookmarkResponseDto>[],
    ),
    this.ttsBytes = const <int>[0x49, 0x44, 0x33],
  });

  final IpaPhonemeListEnvelopeDto phonemes;
  final BooleanMapEnvelopeDto bookmark;
  final IpaPracticeResultEnvelopeDto submitResult;
  final Object? submitFailure;
  final IpaPhonemeDetailEnvelopeDto detail;
  final Object? detailFailure;
  IpaPracticeHistoryEnvelopeDto history;
  Object? historyFailure;
  IpaPracticeHistoryDetailEnvelopeDto historyDetail;
  Object? historyDetailFailure;
  IpaMasteryEnvelopeDto mastery;
  IpaBookmarksEnvelopeDto bookmarks;
  final List<int> ttsBytes;
  int detailCalls = 0;
  int historyCalls = 0;
  final List<({int id, int page, int size, int? exampleWordId})>
  historyRequests = <({int id, int page, int size, int? exampleWordId})>[];
  final List<int> historyDetailCalls = <int>[];
  int masteryCalls = 0;
  int bookmarksCalls = 0;
  Future<void>? personalGate;
  final List<({int exampleWordId, MultipartFile audio})> practiceSubmissions =
      <({int exampleWordId, MultipartFile audio})>[];
  int ttsStreamCalls = 0;
  String? lastTtsText;
  String? lastTtsType;
  String? lastTtsVoice;

  @override
  Future<IpaBookmarksEnvelopeDto> getBookmarks() async {
    bookmarksCalls++;
    await personalGate;
    return bookmarks;
  }

  @override
  Future<IpaMasteryEnvelopeDto> getMastery() async {
    masteryCalls++;
    await personalGate;
    return mastery;
  }

  @override
  Future<IpaMinimalPairsEnvelopeDto> getMinimalPairs() async =>
      const IpaMinimalPairsEnvelopeDto(success: true, data: []);

  @override
  Future<IpaPhonemeDetailEnvelopeDto> getPhonemeDetail(int id) async {
    detailCalls++;
    if (detailFailure != null) throw detailFailure!;
    return detail;
  }

  @override
  Future<IpaPhonemeListEnvelopeDto> getPhonemes({
    String? type,
    bool? isCommonError,
  }) async => phonemes;

  @override
  Future<IpaPracticeHistoryEnvelopeDto> getPhonemeHistory(
    int id, {
    int page = 0,
    int size = 20,
    int? exampleWordId,
  }) async {
    historyCalls++;
    historyRequests.add((
      id: id,
      page: page,
      size: size,
      exampleWordId: exampleWordId,
    ));
    await personalGate;
    if (historyFailure != null) throw historyFailure!;
    return history;
  }

  @override
  Future<IpaPracticeHistoryDetailEnvelopeDto> getPracticeHistoryDetail(
    int practiceId,
  ) async {
    historyDetailCalls.add(practiceId);
    await personalGate;
    if (historyDetailFailure != null) throw historyDetailFailure!;
    return historyDetail;
  }

  @override
  Future<PronunciationRuleDetailEnvelopeDto> getRuleDetail(int id) async =>
      const PronunciationRuleDetailEnvelopeDto(success: true);

  @override
  Future<PronunciationRulesEnvelopeDto> getRules({String? category}) async =>
      const PronunciationRulesEnvelopeDto(success: true, data: []);

  @override
  Future<List<int>> getTtsStream({
    required String text,
    String type = 'WORD',
    String voice = 'MALE',
  }) async {
    ttsStreamCalls++;
    lastTtsText = text;
    lastTtsType = type;
    lastTtsVoice = voice;
    return ttsBytes;
  }

  @override
  Future<IpaPracticeResultEnvelopeDto> submitPractice({
    required int exampleWordId,
    required MultipartFile audio,
  }) async {
    practiceSubmissions.add((exampleWordId: exampleWordId, audio: audio));
    if (submitFailure != null) throw submitFailure!;
    return submitResult;
  }

  @override
  Future<BooleanMapEnvelopeDto> toggleBookmark(int id) async => bookmark;
}

void main() {
  late File audioFile;
  late Directory audioDirectory;
  late TokenManager tokens;

  FakePronunciationLearningRemoteDataSource personalRemote() =>
      FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
        history: const IpaPracticeHistoryEnvelopeDto(
          success: true,
          data: IpaPracticeHistoryPageDto(
            currentPage: 0,
            pageSize: 20,
            totalPages: 1,
            totalElements: 1,
            content: [IpaPracticeHistoryResponseDto(id: 1)],
          ),
        ),
        bookmarks: const IpaBookmarksEnvelopeDto(
          success: true,
          data: [IpaPhonemeBookmarkResponseDto(phonemeId: 1, symbol: 'a')],
        ),
        mastery: const IpaMasteryEnvelopeDto(
          success: true,
          data: IpaMasterySummaryResponseDto(totalPhonemes: 1),
        ),
      );

  for (final transition in [
    'logout',
    'expiry',
    'deletion',
    'replacement',
    'relogin',
  ]) {
    test(
      'account-specific IPA examples and personal caches refresh after $transition',
      () async {
        final remote = personalRemote();
        final repository = PronunciationLearningRepositoryImpl(
          remoteDataSource: remote,
          tokenManager: tokens,
        );
        await repository.getPhonemeDetail(1);
        await repository.getPhonemeHistory(1);
        await repository.getBookmarks();
        await repository.getMastery();
        if (transition != 'replacement') {
          // Logout, accepted deletion and expiry all use TokenManager.clear.
          await tokens.clear();
          expect((await repository.getBookmarks()).isSuccess, isFalse);
          expect((await repository.getMastery()).isSuccess, isFalse);
          expect((await repository.getPhonemeHistory(1)).isSuccess, isFalse);
          expect(remote.bookmarksCalls, 1);
        }
        await tokens.establishSession(
          TokenPair(
            accessToken: transition == 'relogin' ? 'A' : 'B',
            refreshToken: 'new-refresh',
          ),
        );
        remote.history = const IpaPracticeHistoryEnvelopeDto(
          success: true,
          data: IpaPracticeHistoryPageDto(
            currentPage: 0,
            pageSize: 20,
            totalPages: 1,
            totalElements: 1,
            content: [IpaPracticeHistoryResponseDto(id: 2)],
          ),
        );
        remote.bookmarks = const IpaBookmarksEnvelopeDto(
          success: true,
          data: [IpaPhonemeBookmarkResponseDto(phonemeId: 2, symbol: 'b')],
        );
        remote.mastery = const IpaMasteryEnvelopeDto(
          success: true,
          data: IpaMasterySummaryResponseDto(totalPhonemes: 2),
        );
        expect(
          (await repository.getPhonemeHistory(1)).dataOrNull!.single.id,
          2,
        );
        expect(
          (await repository.getBookmarks()).dataOrNull!.single.phonemeId,
          2,
        );
        expect((await repository.getMastery()).dataOrNull!.totalPhonemes, 2);
        await repository.getPhonemeDetail(1);
        expect(remote.detailCalls, 2);
      },
    );
  }

  test(
    'late personal responses cannot return or refill a replacement session',
    () async {
      final remote = personalRemote();
      final gate = Completer<void>();
      remote.personalGate = gate.future;
      final repository = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      );
      final history = repository.getPhonemeHistory(1);
      final bookmarks = repository.getBookmarks();
      final mastery = repository.getMastery();
      await tokens.clear();
      await tokens.establishSession(
        const TokenPair(accessToken: 'B', refreshToken: 'B-refresh'),
      );
      gate.complete();
      expect((await history).isSuccess, isFalse);
      expect((await bookmarks).isSuccess, isFalse);
      expect((await mastery).isSuccess, isFalse);
      await repository.getPhonemeHistory(1);
      await repository.getBookmarks();
      await repository.getMastery();
      expect(remote.historyCalls, 2);
      expect(remote.bookmarksCalls, 2);
      expect(remote.masteryCalls, 2);
    },
  );

  test(
    'same-session cache remains fast across ordinary token rotation',
    () async {
      final remote = personalRemote();
      final repository = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      );
      await repository.getMastery();
      await repository.getBookmarks();
      await repository.getPhonemeHistory(1);
      await tokens.writeTokenPairFromRefresh(
        const TokenPair(
          accessToken: 'rotated',
          refreshToken: 'rotated-refresh',
        ),
        expectedRevision: tokens.sessionRevision,
      );
      await repository.getMastery();
      await repository.getBookmarks();
      await repository.getPhonemeHistory(1);
      expect(remote.masteryCalls, 1);
      expect(remote.bookmarksCalls, 1);
      expect(remote.historyCalls, 1);
    },
  );

  setUp(() async {
    tokens = TokenManager(FakeTokenStorage());
    await tokens.establishSession(
      const TokenPair(accessToken: 'A', refreshToken: 'A-refresh'),
    );
    audioDirectory = Directory.systemTemp.createTempSync('nexlingo-ipa-');
    audioFile = File.fromUri(audioDirectory.uri.resolve('sample.wav'))
      ..writeAsBytesSync(<int>[1, 2, 3]);
  });

  tearDown(() {
    if (audioDirectory.existsSync()) {
      audioDirectory.deleteSync(recursive: true);
    }
  });

  test(
    'maps valid phoneme list into domain entities without DTO leakage',
    () async {
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(
          success: true,
          message: 'OK',
          data: <IpaPhonemeResponseDto>[
            IpaPhonemeResponseDto(
              id: 1,
              symbol: '/i:/',
              phonemeType: 'VOWEL_MONO',
              nameVi: 'Nguyen am don',
              isCommonVnError: true,
            ),
          ],
        ),
        bookmark: const BooleanMapEnvelopeDto(),
      );
      final repository = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      );

      final result = await repository.getPhonemes();

      final phonemes = result.dataOrNull;
      expect(phonemes, hasLength(1));
      expect(phonemes!.single.id, 1);
      expect(phonemes.single.symbol, '/i:/');
      expect(phonemes.single.name.resolve('en'), 'Nguyen am don');
    },
  );

  test('missing execution-critical phoneme id becomes AppFailure', () async {
    final remote = FakePronunciationLearningRemoteDataSource(
      phonemes: const IpaPhonemeListEnvelopeDto(
        success: true,
        message: 'OK',
        data: <IpaPhonemeResponseDto>[IpaPhonemeResponseDto(symbol: '/i:/')],
      ),
      bookmark: const BooleanMapEnvelopeDto(),
    );
    final repository = PronunciationLearningRepositoryImpl(
      remoteDataSource: remote,
      tokenManager: tokens,
    );

    final result = await repository.getPhonemes();

    expect(result.failureOrNull, isNotNull);
  });

  test('verified isBookmarked response maps bookmark mutation state', () async {
    final remote = FakePronunciationLearningRemoteDataSource(
      phonemes: const IpaPhonemeListEnvelopeDto(),
      bookmark: const BooleanMapEnvelopeDto(
        success: true,
        message: 'OK',
        data: <String, bool>{'isBookmarked': true},
      ),
    );
    final repository = PronunciationLearningRepositoryImpl(
      remoteDataSource: remote,
      tokenManager: tokens,
    );

    final result = await repository.toggleBookmark(1);

    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull?.phonemeId, 1);
    expect(result.dataOrNull?.isBookmarked, isTrue);
  });

  test(
    'arbitrary single boolean bookmark key remains a mapper failure',
    () async {
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(
          success: true,
          message: 'OK',
          data: <String, bool>{'bookmarked': true},
        ),
      );
      final repository = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      );

      final result = await repository.toggleBookmark(1);

      expect(result.failureOrNull, isNotNull);
    },
  );

  test(
    'ambiguous bookmark boolean map fails without arbitrary boolean selection',
    () async {
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(
          success: true,
          message: 'OK',
          data: <String, bool>{'bookmarked': true, 'saved': false},
        ),
      );
      final repository = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      );

      final result = await repository.toggleBookmark(1);

      expect(result.failureOrNull, isNotNull);
    },
  );

  test(
    'bookmark response accepts extra metadata with an explicit state',
    () async {
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(
          success: true,
          message: 'OK',
          data: <String, bool>{'isBookmarked': true, 'saved': true},
        ),
      );
      final repository = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      );

      final result = await repository.toggleBookmark(1);

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.isBookmarked, isTrue);
    },
  );

  for (final bookmarked in [true, false]) {
    test(
      'bookmark JSON with phonemeId maps $bookmarked without error',
      () async {
        final remote = FakePronunciationLearningRemoteDataSource(
          phonemes: const IpaPhonemeListEnvelopeDto(),
          bookmark: BooleanMapEnvelopeDto.fromJson({
            'success': true,
            'message': 'OK',
            'data': {
              'phonemeId': 6,
              'bookmarked': bookmarked,
              'isBookmarked': bookmarked,
            },
          }),
        );
        final repository = PronunciationLearningRepositoryImpl(
          remoteDataSource: remote,
          tokenManager: tokens,
        );

        final result = await repository.toggleBookmark(6);

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull?.phonemeId, 6);
        expect(result.dataOrNull?.isBookmarked, bookmarked);
      },
    );
  }

  test(
    'non-success bookmark response fails even with isBookmarked data',
    () async {
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(
          success: false,
          message: 'Nope',
          data: <String, bool>{'isBookmarked': true},
        ),
      );
      final repository = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      );

      final result = await repository.toggleBookmark(1);

      expect(result.failureOrNull, isNotNull);
    },
  );

  for (final accepted in [true, false]) {
    test(
      'learning summaries refresh only after accepted IPA: $accepted',
      () async {
        final cache = SwrCache();
        await cache.activateAccount('learner');
        final metrics = [
          CacheKeys.stats,
          CacheKeys.summary,
          CacheKey(CacheResource.learningProgress),
        ];
        for (final key in [...metrics, CacheKeys.profile]) {
          await cache.put(key, 1);
        }
        final remote = FakePronunciationLearningRemoteDataSource(
          phonemes: const IpaPhonemeListEnvelopeDto(),
          bookmark: const BooleanMapEnvelopeDto(),
          submitResult: IpaPracticeResultEnvelopeDto(
            success: accepted,
            data: const PronunciationResultResponseDto(overallScore: 88),
          ),
        );
        final result = await PronunciationLearningRepositoryImpl(
          remoteDataSource: remote,
          tokenManager: tokens,
          cache: cache,
        ).submitPractice(exampleWordId: 42, audio: _recordedAudio(audioFile));
        expect(result.isSuccess, accepted);
        expect(remote.practiceSubmissions, hasLength(1));
        for (final key in metrics) {
          expect(
            cache.get<int>(key, CachePolicies.metrics)!.invalidated,
            accepted,
          );
        }
        expect(
          cache.get<int>(CacheKeys.profile, CachePolicies.profile)!.invalidated,
          isFalse,
        );
      },
    );
  }

  test(
    'practice upload builds audio part from RecordedAudio file and MIME type',
    () async {
      audioFile.writeAsBytesSync(<int>[8, 6, 7, 5]);
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
        submitResult: const IpaPracticeResultEnvelopeDto(
          success: true,
          data: PronunciationResultResponseDto(overallScore: 88),
        ),
      );
      final repository = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      );

      final result = await repository.submitPractice(
        exampleWordId: 42,
        audio: RecordedAudio(
          filePath: audioFile.path,
          duration: const Duration(seconds: 2),
          format: const AudioFormat(
            mimeType: 'audio/webm',
            sampleRate: 48000,
            channels: 1,
            bitDepth: 16,
          ),
        ),
      );

      expect(result.isSuccess, isTrue);
      expect(remote.practiceSubmissions, hasLength(1));
      expect(remote.practiceSubmissions.single.exampleWordId, 42);
      final multipart = remote.practiceSubmissions.single.audio;
      expect(multipart.filename, 'sample.wav');
      expect(multipart.contentType.toString(), 'audio/webm');
      expect(await _multipartBytes(multipart), <int>[8, 6, 7, 5]);
    },
  );

  test('missing practice audio file fails before API submission', () async {
    audioFile.deleteSync();
    final remote = FakePronunciationLearningRemoteDataSource(
      phonemes: const IpaPhonemeListEnvelopeDto(),
      bookmark: const BooleanMapEnvelopeDto(),
    );
    final repository = PronunciationLearningRepositoryImpl(
      remoteDataSource: remote,
      tokenManager: tokens,
    );

    final result = await repository.submitPractice(
      exampleWordId: 42,
      audio: _recordedAudio(audioFile),
    );

    expect(result.failureOrNull?.code, AppErrorCode.validation);
    expect(remote.practiceSubmissions, isEmpty);
  });

  test(
    'oversized or unsupported practice audio never reaches the backend',
    () async {
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
      );
      final repo = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      );
      final file = audioFile.openSync(mode: FileMode.write);
      file.truncateSync(5 * 1024 * 1024 + 1);
      file.closeSync();
      expect(
        (await repo.submitPractice(
          exampleWordId: 42,
          audio: _recordedAudio(audioFile),
        )).isFailure,
        isTrue,
      );
      audioFile.writeAsBytesSync([1, 2]);
      final audio = RecordedAudio(
        filePath: audioFile.path,
        duration: const Duration(seconds: 1),
        format: const AudioFormat(
          mimeType: 'audio/mp3',
          sampleRate: 16000,
          channels: 1,
          bitDepth: 16,
        ),
      );
      expect(
        (await repo.submitPractice(exampleWordId: 42, audio: audio)).isFailure,
        isTrue,
      );
      expect(remote.practiceSubmissions, isEmpty);
    },
  );

  test(
    'protected TTS URL uses authenticated API bytes instead of player URL',
    () async {
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
      );
      final repo = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      );
      final source = (await repo.prepareAudioSource(
        const PronunciationAudioRequest(
          targetType: PronunciationAudioTargetType.ttsWord,
          text: null,
          ttsUrl:
              'https://backend.example/api/v1/ipa/phonemes/tts/stream?text=hello',
        ),
      )).dataOrNull!;
      expect(source.isTemporaryFile, isTrue);
      expect(remote.ttsStreamCalls, 1);
      expect(remote.lastTtsText, 'hello');
      await repo.releaseTemporaryAudio(source);
    },
  );

  test(
    'AI 429 preserves message and retry seconds without OTP interpretation',
    () async {
      final request = RequestOptions(path: '/api/v1/ipa/phonemes/practice');
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
        submitFailure: DioException(
          requestOptions: request,
          response: Response<dynamic>(
            requestOptions: request,
            statusCode: 429,
            data: {
              'code': 1015,
              'message': 'AI busy',
              'data': {'retryAfterSeconds': 45},
            },
          ),
        ),
      );
      final result = await PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      ).submitPractice(exampleWordId: 42, audio: _recordedAudio(audioFile));
      final limit = result.failureOrNull!.cause! as IpaRateLimit;
      expect(limit.message, 'AI busy');
      expect(limit.retryAfterSeconds, 45);
    },
  );

  test(
    'practice upload status failures map to validation AppFailures',
    () async {
      for (final statusCode in <int>[400, 413, 415, 422]) {
        final requestOptions = RequestOptions(
          path: '/api/v1/ipa/phonemes/practice',
        );
        final remote = FakePronunciationLearningRemoteDataSource(
          phonemes: const IpaPhonemeListEnvelopeDto(),
          bookmark: const BooleanMapEnvelopeDto(),
          submitFailure: DioException(
            requestOptions: requestOptions,
            response: Response<void>(
              requestOptions: requestOptions,
              statusCode: statusCode,
            ),
          ),
        );

        final result = await PronunciationLearningRepositoryImpl(
          remoteDataSource: remote,
          tokenManager: tokens,
        ).submitPractice(exampleWordId: 42, audio: _recordedAudio(audioFile));

        expect(result.failureOrNull?.code, AppErrorCode.validation);
      }
    },
  );

  test('network exception becomes an AppFailure', () async {
    final remote = FakePronunciationLearningRemoteDataSource(
      phonemes: const IpaPhonemeListEnvelopeDto(),
      bookmark: const BooleanMapEnvelopeDto(),
      submitFailure: DioException(
        requestOptions: RequestOptions(path: '/api/v1/ipa/phonemes/practice'),
        type: DioExceptionType.connectionError,
      ),
    );

    final result = await PronunciationLearningRepositoryImpl(
      remoteDataSource: remote,
      tokenManager: tokens,
    ).submitPractice(exampleWordId: 42, audio: _recordedAudio(audioFile));

    expect(result.failureOrNull?.code, AppErrorCode.networkUnavailable);
  });

  test(
    'prefers direct and backend TTS URLs without target text or TTS fetch',
    () async {
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
      );
      final repository = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      );

      final direct = await repository.prepareAudioSource(
        const PronunciationAudioRequest(
          targetType: PronunciationAudioTargetType.exampleWord,
          text: null,
          directUrl: ' https://cdn.example/cat.mp3 ',
        ),
      );
      final backendTts = await repository.prepareAudioSource(
        const PronunciationAudioRequest(
          targetType: PronunciationAudioTargetType.exampleWord,
          text: null,
          ttsUrl: 'https://backend.example/tts/cat.mp3',
        ),
      );

      expect(direct.dataOrNull?.location, 'https://cdn.example/cat.mp3');
      expect(
        backendTts.dataOrNull?.location,
        'https://backend.example/tts/cat.mp3',
      );
      expect(remote.ttsStreamCalls, 0);
    },
  );

  test(
    'fetches authenticated TTS bytes only for non-blank fallback text',
    () async {
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
      );
      final repository = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      );

      final unavailable = await repository.prepareAudioSource(
        const PronunciationAudioRequest(
          targetType: PronunciationAudioTargetType.exampleWord,
          text: '   ',
        ),
      );
      final sourceResult = await repository.prepareAudioSource(
        const PronunciationAudioRequest(
          targetType: PronunciationAudioTargetType.ttsWord,
          text: ' cat ',
          voice: PronunciationAudioVoice.female,
        ),
      );
      final source = sourceResult.dataOrNull;

      expect(unavailable.dataOrNull?.isUnavailable, isTrue);
      expect(source, isNotNull);
      expect(source!.isTemporaryFile, isTrue);
      expect(File(source.location).existsSync(), isTrue);
      expect(remote.ttsStreamCalls, 1);
      expect(remote.lastTtsText, 'cat');
      expect(remote.lastTtsVoice, 'FEMALE');

      await repository.releaseTemporaryAudio(source);
      expect(File(source.location).existsSync(), isFalse);
    },
  );

  test('malformed practice result envelope becomes AppFailure', () async {
    final remote = FakePronunciationLearningRemoteDataSource(
      phonemes: const IpaPhonemeListEnvelopeDto(),
      bookmark: const BooleanMapEnvelopeDto(),
      submitResult: const IpaPracticeResultEnvelopeDto(success: true),
    );

    final result = await PronunciationLearningRepositoryImpl(
      remoteDataSource: remote,
      tokenManager: tokens,
    ).submitPractice(exampleWordId: 42, audio: _recordedAudio(audioFile));

    expect(result.failureOrNull?.code, AppErrorCode.parsing);
  });

  test(
    'skips incomplete optional phoneme scores in practice results',
    () async {
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
        submitResult: const IpaPracticeResultEnvelopeDto(
          success: true,
          data: PronunciationResultResponseDto(
            practiceId: 72,
            overallScore: 91,
            phonemes: <PhonemeScoreDto>[
              PhonemeScoreDto(accuracyScore: 40, color: 'UNKNOWN_COLOR'),
              PhonemeScoreDto(
                phoneme: '/i:/',
                accuracyScore: 91,
                color: 'SERVER_COLOR',
              ),
            ],
          ),
        ),
      );

      final result = await PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      ).submitPractice(exampleWordId: 42, audio: _recordedAudio(audioFile));

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.practiceId, 72);
      expect(result.dataOrNull?.overallScore, 91);
      expect(result.dataOrNull?.phonemeScores, hasLength(1));
      expect(result.dataOrNull?.phonemeScores.single.phoneme, '/i:/');
      expect(result.dataOrNull?.phonemeScores.single.color, 'SERVER_COLOR');
    },
  );

  test(
    'preserves unknown scoreColor without client scoring semantics',
    () async {
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
        history: const IpaPracticeHistoryEnvelopeDto(
          success: true,
          data: IpaPracticeHistoryPageDto(
            currentPage: 0,
            pageSize: 20,
            totalPages: 1,
            totalElements: 1,
            content: <IpaPracticeHistoryResponseDto>[
              IpaPracticeHistoryResponseDto(
                id: 1,
                scoreColor: 'FUTURE_BACKEND_COLOR',
              ),
            ],
          ),
        ),
      );

      final result = await PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      ).getPhonemeHistory(1);

      expect(result.dataOrNull?.single.scoreColor, 'FUTURE_BACKEND_COLOR');
    },
  );

  test('practice invalidation only refreshes affected caches', () async {
    final remote = FakePronunciationLearningRemoteDataSource(
      phonemes: const IpaPhonemeListEnvelopeDto(),
      bookmark: const BooleanMapEnvelopeDto(),
    );
    final repository = PronunciationLearningRepositoryImpl(
      remoteDataSource: remote,
      tokenManager: tokens,
    );

    await repository.getPhonemeDetail(1);
    await repository.getPhonemeHistory(1);
    await repository.getMastery();
    await repository.getBookmarks();
    repository.invalidateAfterPracticeSuccess(phonemeId: 1);
    await repository.getPhonemeDetail(1);
    await repository.getPhonemeHistory(1);
    await repository.getMastery();
    await repository.getBookmarks();

    expect(remote.detailCalls, 2);
    expect(remote.historyCalls, 2);
    expect(remote.masteryCalls, 2);
    expect(remote.bookmarksCalls, 1);
  });

  test(
    'bookmark invalidation only refreshes bookmark and detail caches',
    () async {
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
      );
      final repository = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      );

      await repository.getPhonemeDetail(1);
      await repository.getPhonemeHistory(1);
      await repository.getMastery();
      await repository.getBookmarks();
      repository.invalidateAfterBookmarkSuccess(phonemeId: 1);
      await repository.getPhonemeDetail(1);
      await repository.getPhonemeHistory(1);
      await repository.getMastery();
      await repository.getBookmarks();

      expect(remote.detailCalls, 2);
      expect(remote.historyCalls, 1);
      expect(remote.masteryCalls, 1);
      expect(remote.bookmarksCalls, 2);
    },
  );

  test(
    'paginated history maps page metadata, LocalDateTime, filter, size clamp, and forceRefresh',
    () async {
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
        history: const IpaPracticeHistoryEnvelopeDto(
          success: true,
          data: IpaPracticeHistoryPageDto(
            currentPage: 0,
            pageSize: 20,
            totalPages: 3,
            totalElements: 42,
            content: <IpaPracticeHistoryResponseDto>[
              IpaPracticeHistoryResponseDto(
                id: 52,
                exampleWordId: 20,
                phonemeId: 10,
                word: 'ball',
                ipaTranscription: '/bɔːl/',
                meaningVi: 'quả bóng',
                overallScore: 88,
                scoreLevel: 'GOOD',
                scoreColor: 'GREEN',
                fluencyScore: 85,
                completenessScore: 95,
                stressCorrect: true,
                practicedAt: '2026-11-07T11:45:00',
              ),
            ],
          ),
        ),
      );
      final repository = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      );

      final firstPage = (await repository.getPhonemeHistoryPage(
        10,
        page: 0,
        size: 99,
      )).dataOrNull!;
      // Populate default page-0 (size 20) session cache, then verify second read hits cache.
      await repository.getPhonemeHistoryPage(10, page: 0, size: 20);
      await repository.getPhonemeHistoryPage(10, page: 0, size: 20);
      await repository.getPhonemeHistoryPage(
        10,
        page: 0,
        size: 20,
        forceRefresh: true,
      );
      await repository.getPhonemeHistoryPage(
        10,
        page: 1,
        size: 20,
        exampleWordId: 20,
      );

      expect(firstPage.currentPage, 0);
      expect(firstPage.pageSize, 20);
      expect(firstPage.totalPages, 3);
      expect(firstPage.totalElements, 42);
      expect(firstPage.hasMore, isTrue);
      final item = firstPage.items.single;
      expect(item.id, 52);
      expect(item.exampleWordId, 20);
      expect(item.phonemeId, 10);
      expect(item.meaningVi, 'quả bóng');
      expect(item.scoreLevel, 'GOOD');
      expect(item.scoreColor, 'GREEN');
      expect(item.practicedAt, DateTime(2026, 11, 7, 11, 45, 0));
      expect(item.practicedAt!.isUtc, isFalse);

      expect(remote.historyRequests, hasLength(4));
      expect(remote.historyRequests[0], (
        id: 10,
        page: 0,
        size: 50,
        exampleWordId: null,
      ));
      expect(remote.historyRequests[1], (
        id: 10,
        page: 0,
        size: 20,
        exampleWordId: null,
      ));
      expect(remote.historyRequests[2], (
        id: 10,
        page: 0,
        size: 20,
        exampleWordId: null,
      ));
      expect(remote.historyRequests[3], (
        id: 10,
        page: 1,
        size: 20,
        exampleWordId: 20,
      ));
    },
  );

  test(
    'history detail maps stored assessment, preserves empty syllables, and requires session',
    () async {
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
        historyDetail: const IpaPracticeHistoryDetailEnvelopeDto(
          success: true,
          data: IpaPracticeHistoryDetailResponseDto(
            practiceId: 52,
            exampleWordId: 20,
            phonemeId: 10,
            phonemeSymbol: '/ɔː/',
            word: 'ball',
            ipaTranscription: '/bɔːl/',
            meaningVi: 'quả bóng',
            wordAudioUrl: null,
            ttsUrl: '/api/v1/ipa/phonemes/tts/stream?text=ball&type=WORD',
            overallScore: 88,
            scoreLevel: 'GOOD',
            scoreColor: 'GREEN',
            fluencyScore: 85,
            completenessScore: 95,
            stressCorrect: true,
            practicedAt: '2026-11-07T11:45:00',
            phonemes: <PhonemeScoreDto>[
              PhonemeScoreDto(
                phoneme: 'ɔː',
                expectedPhoneme: 'ɔː',
                recognizedPhoneme: 'ɒ',
                accuracyScore: 72,
                errorType: 'MISPRONUNCIATION',
                correctionHint: 'Round your lips.',
                scoreLevel: 'NEEDS_PRACTICE',
                color: 'ORANGE',
              ),
            ],
            syllables: <SyllableScoreDto>[],
          ),
        ),
      );
      final repository = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      );

      final detail = (await repository.getPracticeHistoryDetail(
        52,
      )).dataOrNull!;
      expect(detail.practiceId, 52);
      expect(detail.exampleWordId, 20);
      expect(detail.phonemeId, 10);
      expect(detail.phonemeSymbol, '/ɔː/');
      expect(detail.word, 'ball');
      expect(detail.wordAudioUrl, isNull);
      expect(
        detail.ttsUrl,
        '/api/v1/ipa/phonemes/tts/stream?text=ball&type=WORD',
      );
      expect(detail.result.overallScore, 88);
      expect(detail.result.syllableScores, isEmpty);
      expect(detail.result.phonemeScores.single.recognizedPhoneme, 'ɒ');
      expect(
        detail.result.phonemeScores.single.correctionHint,
        'Round your lips.',
      );

      await tokens.clear();
      final unauthenticated = await repository.getPracticeHistoryDetail(52);
      expect(unauthenticated.failureOrNull?.code, AppErrorCode.unauthorized);
      expect(remote.historyDetailCalls, <int>[52]);
    },
  );

  test(
    'detail shares in-flight fetch and maps all media from the configured origin',
    () async {
      const cdn = 'https://cdn.example/a%2Fb.mp3?sig=A%2BB';
      const tts =
          '/api/v1/ipa/phonemes/tts/stream?text=%CA%83&type=PHONEME&voice=MALE';
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
        detail: IpaPhonemeDetailEnvelopeDto(
          success: true,
          data: IpaPhonemeDetailResponseDto.fromJson({
            'id': 8,
            'symbol': 'ʃ',
            'audioMaleUrl': '/audio/ipa/us/p08.wav',
            'audioFemaleUrl': '/audio/ipa/uk/p08.mp3',
            'audioMaleTtsUrl': tts,
            'audioFemaleTtsUrl': tts.replaceFirst('MALE', 'FEMALE'),
            'exampleWords': [
              {'id': 1, 'audioUrl': cdn, 'ttsUrl': 'api/v1/example?text=ʃ%20a'},
            ],
          }),
        ),
      );
      final repo = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
        networkConfig: const NetworkConfig(
          baseUrl: 'https://test.example:8443/api/v1',
        ),
      );
      final results = await Future.wait([
        repo.getPhonemeDetail(8),
        repo.getPhonemeDetail(8),
      ]);
      expect(remote.detailCalls, 1);
      final detail = results.first.dataOrNull!;
      const origin = 'https://test.example:8443';
      expect(detail.phoneme.audioMaleUrl, '$origin/audio/ipa/us/p08.wav');
      expect(detail.phoneme.audioFemaleUrl, '$origin/audio/ipa/uk/p08.mp3');
      expect(detail.audioMaleTtsUrl, '$origin$tts');
      expect(
        detail.audioFemaleTtsUrl,
        '$origin${tts.replaceFirst("MALE", "FEMALE")}',
      );
      expect(detail.examples.single.audioUrl, cdn);
      expect(
        detail.examples.single.ttsUrl,
        '$origin/api/v1/example?text=ʃ%20a',
      );
      for (final url in [
        '//other.test/path',
        'https:///bad',
        'file:///etc/file',
        '/invalid%ZZ',
        '',
      ]) {
        final result = await repo.prepareAudioSource(
          PronunciationAudioRequest(
            targetType: PronunciationAudioTargetType.exampleWord,
            text: null,
            directUrl: url,
          ),
        );
        expect(result.dataOrNull?.isUnavailable, isTrue, reason: url);
      }
    },
  );

  test(
    'resolves relative reference URLs safely against baseUrl origin and routes protected relative TTS via stream API',
    () async {
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
      );
      final repository = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
        networkConfig: const NetworkConfig(
          baseUrl: 'https://api.nexlingo.app/api/v1',
        ),
      );

      // Prefers valid wordAudioUrl over ttsUrl and resolves origin without duplicating /api/v1
      final preferredDirect = (await repository.prepareAudioSource(
        const PronunciationAudioRequest(
          targetType: PronunciationAudioTargetType.exampleWord,
          text: 'ball',
          directUrl: '/api/v1/media/ball.mp3?v=2',
          ttsUrl: '/api/v1/ipa/phonemes/tts/stream?text=ball&type=WORD',
        ),
      )).dataOrNull!;
      expect(
        preferredDirect.location,
        'https://api.nexlingo.app/api/v1/media/ball.mp3?v=2',
      );
      expect(remote.ttsStreamCalls, 0);

      // Relative root path without /api/v1 resolves cleanly
      final rootRelative = (await repository.prepareAudioSource(
        const PronunciationAudioRequest(
          targetType: PronunciationAudioTargetType.exampleWord,
          text: null,
          directUrl: '/static/audio/ball.mp3',
        ),
      )).dataOrNull!;
      expect(
        rootRelative.location,
        'https://api.nexlingo.app/static/audio/ball.mp3',
      );

      // Falls back to relative protected TTS stream with bearer auth when directUrl is null
      final relativeProtectedTts = (await repository.prepareAudioSource(
        const PronunciationAudioRequest(
          targetType: PronunciationAudioTargetType.exampleWord,
          text: null,
          directUrl: null,
          ttsUrl:
              '/api/v1/ipa/phonemes/tts/stream?text=ball&type=WORD&voice=FEMALE',
        ),
      )).dataOrNull!;
      expect(relativeProtectedTts.isTemporaryFile, isTrue);
      expect(remote.ttsStreamCalls, 1);
      expect(remote.lastTtsText, 'ball');
      expect(remote.lastTtsVoice, 'FEMALE');
      await repository.releaseTemporaryAudio(relativeProtectedTts);

      for (final voice in ['MALE', 'FEMALE']) {
        final sample = (await repository.prepareAudioSource(
          PronunciationAudioRequest(
            targetType: PronunciationAudioTargetType.phoneme,
            text: null,
            directUrl:
                'https://api.nexlingo.app/api/v1/ipa/phonemes/tts/stream?text=%C9%94%CB%90&type=PHONEME&voice=$voice',
          ),
        )).dataOrNull!;
        expect(sample.isTemporaryFile, isTrue);
        expect(remote.lastTtsText, 'ɔː');
        expect(remote.lastTtsType, 'PHONEME');
        expect(remote.lastTtsVoice, voice);
        await repository.releaseTemporaryAudio(sample);
      }
      expect(remote.ttsStreamCalls, 3);
    },
  );

  test(
    'rejects < 0.5s or empty recordings locally with 5012 and unsupported format with 5010',
    () async {
      final remote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
      );
      final repository = PronunciationLearningRepositoryImpl(
        remoteDataSource: remote,
        tokenManager: tokens,
      );

      final tooShort = await repository.submitPractice(
        exampleWordId: 20,
        audio: RecordedAudio(
          filePath: audioFile.path,
          duration: const Duration(milliseconds: 499),
          format: AudioFormat.standard(),
        ),
      );
      expect(tooShort.failureOrNull?.code, AppErrorCode.validation);
      expect((tooShort.failureOrNull?.cause as IpaApiError?)?.code, 5012);

      final unsupported = await repository.submitPractice(
        exampleWordId: 20,
        audio: RecordedAudio(
          filePath: audioFile.path,
          duration: const Duration(seconds: 2),
          format: const AudioFormat(
            mimeType: 'audio/aac',
            sampleRate: 16000,
            channels: 1,
            bitDepth: 16,
          ),
        ),
      );
      expect(unsupported.failureOrNull?.code, AppErrorCode.validation);
      expect((unsupported.failureOrNull?.cause as IpaApiError?)?.code, 5010);
      expect(remote.practiceSubmissions, isEmpty);
    },
  );

  test(
    'maps all backend IPA error codes (8112, 5010, 5012, 4029, 6001, 5013, 9101, 9105) accurately',
    () async {
      DioException backendError({
        required String path,
        required int statusCode,
        required int code,
        required String message,
        Map<String, Object?>? data,
      }) {
        final req = RequestOptions(path: path);
        return DioException(
          requestOptions: req,
          response: Response<dynamic>(
            requestOptions: req,
            statusCode: statusCode,
            data: <String, Object?>{
              'success': false,
              'code': code,
              'message': message,
              'data': ?data,
            },
          ),
        );
      }

      for (final spec in <({int status, int code, AppErrorCode appCode})>[
        (status: 400, code: 8112, appCode: AppErrorCode.validation),
        (status: 415, code: 5010, appCode: AppErrorCode.validation),
        (status: 400, code: 5012, appCode: AppErrorCode.validation),
        (status: 403, code: 6001, appCode: AppErrorCode.unauthorized),
        (status: 503, code: 5013, appCode: AppErrorCode.server),
        (status: 404, code: 9101, appCode: AppErrorCode.unknown),
      ]) {
        final remote = FakePronunciationLearningRemoteDataSource(
          phonemes: const IpaPhonemeListEnvelopeDto(),
          bookmark: const BooleanMapEnvelopeDto(),
          submitFailure: backendError(
            path: '/api/v1/ipa/phonemes/practice',
            statusCode: spec.status,
            code: spec.code,
            message: 'Error ${spec.code}',
          ),
        );
        final result = await PronunciationLearningRepositoryImpl(
          remoteDataSource: remote,
          tokenManager: tokens,
        ).submitPractice(exampleWordId: 20, audio: _recordedAudio(audioFile));

        expect(result.failureOrNull?.code, spec.appCode);
        final cause = result.failureOrNull?.cause as IpaApiError;
        expect(cause.code, spec.code);
      }

      // 4029 rate limit preserves IpaRateLimit with code 4029
      final rateLimitRemote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
        submitFailure: backendError(
          path: '/api/v1/ipa/phonemes/practice',
          statusCode: 429,
          code: 4029,
          message: 'Too many requests',
          data: <String, Object?>{'retryAfterSeconds': 12},
        ),
      );
      final rateLimitResult = await PronunciationLearningRepositoryImpl(
        remoteDataSource: rateLimitRemote,
        tokenManager: tokens,
      ).submitPractice(exampleWordId: 20, audio: _recordedAudio(audioFile));
      final rateLimit = rateLimitResult.failureOrNull?.cause as IpaRateLimit;
      expect(rateLimit.code, 4029);
      expect(rateLimit.retryAfterSeconds, 12);

      // 9105 on history detail maps to AppErrorCode.unknown with IpaApiError(code: 9105)
      final detailNotFoundRemote = FakePronunciationLearningRemoteDataSource(
        phonemes: const IpaPhonemeListEnvelopeDto(),
        bookmark: const BooleanMapEnvelopeDto(),
        historyDetailFailure: backendError(
          path: '/api/v1/ipa/phonemes/history/999',
          statusCode: 404,
          code: 9105,
          message: 'Practice log not found',
        ),
      );
      final detailResult = await PronunciationLearningRepositoryImpl(
        remoteDataSource: detailNotFoundRemote,
        tokenManager: tokens,
      ).getPracticeHistoryDetail(999);
      expect(detailResult.failureOrNull?.code, AppErrorCode.unknown);
      expect((detailResult.failureOrNull?.cause as IpaApiError).code, 9105);
    },
  );
}

RecordedAudio _recordedAudio(File file) => RecordedAudio(
  filePath: file.path,
  duration: const Duration(seconds: 2),
  format: const AudioFormat(
    mimeType: 'audio/wav',
    sampleRate: 16000,
    channels: 1,
    bitDepth: 16,
  ),
);

Future<List<int>> _multipartBytes(MultipartFile file) async {
  final chunks = await file.finalize().toList();
  return chunks.expand((chunk) => chunk).toList(growable: false);
}
