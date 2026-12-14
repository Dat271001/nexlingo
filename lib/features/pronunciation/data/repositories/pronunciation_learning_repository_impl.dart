import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/network/network_config.dart';
import 'package:nexlingo/features/pronunciation/data/data_sources/pronunciation_learning_remote_data_source.dart';
import 'package:nexlingo/features/pronunciation/data/dto/pronunciation_learning_dtos.dart';
import 'package:nexlingo/features/pronunciation/data/media/pronunciation_tts_temp_file_store.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_audio_source.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_bookmark.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_example_word.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_mastery.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_minimal_pair.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_rule.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';

@LazySingleton(as: PronunciationLearningRepository)
final class PronunciationLearningRepositoryImpl
    implements PronunciationLearningRepository {
  PronunciationLearningRepositoryImpl({
    required PronunciationLearningRemoteDataSource remoteDataSource,
    required TokenManager tokenManager,
    SwrCache? cache,
    NetworkConfig? networkConfig,
    PronunciationTtsTempFileStore ttsTempFileStore =
        const PronunciationTtsTempFileStore(),
  }) : _remoteDataSource = remoteDataSource,
       _tokens = tokenManager,
       _cache = cache,
       _networkConfig = networkConfig,
       _ttsTempFileStore = ttsTempFileStore;

  static const Duration minPracticeRecordingDuration = Duration(
    milliseconds: 500,
  );
  static const int defaultHistoryPageSize = 20;
  static const int maxHistoryPageSize = 50;

  final TokenManager _tokens;
  final SwrCache? _cache;
  final NetworkConfig? _networkConfig;
  int? _personalRevision;
  final PronunciationLearningRemoteDataSource _remoteDataSource;
  final PronunciationTtsTempFileStore _ttsTempFileStore;
  final _detailCache = <int, Future<Result<IpaPhonemeDetail>>>{};
  int? _detailRevision;
  final Map<int, IpaPracticeHistoryPage> _historyCache = {};
  List<IpaBookmark>? _bookmarksCache;
  IpaMasterySummary? _masteryCache;

  @override
  Future<Result<List<IpaPhoneme>>> getPhonemes({
    IpaPhonemeTypeValue? type,
    bool? isCommonError,
  }) => _mapCall(() async {
    final value = await _remoteDataSource.getPhonemes(
      type: type?.backendValue,
      isCommonError: isCommonError,
    );
    return _list(value.success, value.data, value.message, _phoneme);
  });

  @override
  Future<Result<IpaPhonemeDetail>> getPhonemeDetail(int id) {
    final revision = _tokens.sessionRevision;
    if (_detailRevision != revision) {
      _detailRevision = revision;
      _detailCache.clear();
    }
    return _detailCache.putIfAbsent(id, () {
      late final Future<Result<IpaPhonemeDetail>> pending;
      pending =
          _mapCall(() async {
            final value = await _remoteDataSource.getPhonemeDetail(id);
            if (_tokens.sessionRevision != revision) {
              throw const AppFailure(
                code: AppErrorCode.unauthorized,
                message: 'Session changed.',
              );
            }
            final dto = _data(value.success, value.data, value.message);
            final result = IpaPhonemeDetail(
              phoneme: _phoneme(
                IpaPhonemeResponseDto(
                  id: dto.id,
                  symbol: dto.symbol,
                  phonemeType: dto.phonemeType,
                  nameVi: dto.nameVi,
                  audioMaleUrl: dto.audioMaleUrl,
                  audioFemaleUrl: dto.audioFemaleUrl,
                  isCommonVnError: dto.isCommonVnError,
                  cefrIntroLevel: dto.cefrIntroLevel,
                ),
              ),
              examples:
                  (dto.exampleWords ?? const <IpaExampleWordResponseDto>[])
                      .map(_exampleWord)
                      .toList(growable: false),
              audioMaleTtsUrl: _resolveBackendUrl(dto.audioMaleTtsUrl),
              audioFemaleTtsUrl: _resolveBackendUrl(dto.audioFemaleTtsUrl),
              videoMouthUrl: dto.videoMouthUrl,
              pronunciationTip: dto.pronunciationTipVi == null
                  ? null
                  : BackendLocalizedText(vi: dto.pronunciationTipVi),
            );
            return result;
          }).then((result) {
            if (result.isFailure && identical(_detailCache[id], pending)) {
              _detailCache.remove(id);
            }
            return result;
          });
      return pending;
    });
  }

  @override
  Future<Result<IpaBookmarkState>> toggleBookmark(
    int phonemeId,
  ) => _personalCall((revision) async {
    final value = await _remoteDataSource.toggleBookmark(phonemeId);
    _requireSession(revision);
    if (value.success != true) throw _contract(value.message);
    final data = value.data;
    if (data == null) {
      throw _contract('Bookmark response shape is not verified.');
    }
    final isBookmarked = data['isBookmarked'];
    if (isBookmarked is! bool ||
        (data['bookmarked'] != null && data['bookmarked'] != isBookmarked)) {
      throw _contract('Bookmark response semantics are not verified.');
    }
    if (data['phonemeId'] != null && data['phonemeId'] != phonemeId) {
      throw _contract('Bookmark response belongs to a different phoneme.');
    }
    return IpaBookmarkState(phonemeId: phonemeId, isBookmarked: isBookmarked);
  });

  @override
  Future<Result<List<IpaPracticeHistoryItem>>> getPhonemeHistory(
    int phonemeId,
  ) async {
    final pageResult = await getPhonemeHistoryPage(phonemeId);
    return pageResult.fold(
      onSuccess: (page) => Result.success(page.items),
      onFailure: Result.failure,
    );
  }

  @override
  Future<Result<IpaPracticeHistoryPage>> getPhonemeHistoryPage(
    int phonemeId, {
    int page = 0,
    int size = defaultHistoryPageSize,
    int? exampleWordId,
    bool forceRefresh = false,
  }) {
    if (phonemeId <= 0) {
      return Future.value(
        Result.failure(_validation('A valid phoneme ID is required.')),
      );
    }
    final normalizedPage = page < 0 ? 0 : page;
    final normalizedSize = size.clamp(1, maxHistoryPageSize);
    final normalizedExampleWordId = exampleWordId != null && exampleWordId > 0
        ? exampleWordId
        : null;
    final canUseDefaultFirstPageCache =
        normalizedPage == 0 &&
        normalizedSize == defaultHistoryPageSize &&
        normalizedExampleWordId == null;

    return _personalCall((revision) async {
      if (forceRefresh) {
        _historyCache.remove(phonemeId);
      } else if (canUseDefaultFirstPageCache) {
        final cached = _historyCache[phonemeId];
        if (cached != null) return cached;
      }

      final value = await _remoteDataSource.getPhonemeHistory(
        phonemeId,
        page: normalizedPage,
        size: normalizedSize,
        exampleWordId: normalizedExampleWordId,
      );
      _requireSession(revision);
      final dto = _data(value.success, value.data, value.message);
      final items = (dto.content ?? const <IpaPracticeHistoryResponseDto>[])
          .map(_history)
          .toList(growable: false);
      final resolvedCurrentPage = dto.currentPage ?? normalizedPage;
      final resolvedPageSize = dto.pageSize ?? normalizedSize;
      final resolvedTotalPages =
          dto.totalPages ?? (items.isEmpty ? 0 : resolvedCurrentPage + 1);
      final resolvedTotalElements = dto.totalElements ?? items.length;
      final result = IpaPracticeHistoryPage(
        currentPage: resolvedCurrentPage,
        pageSize: resolvedPageSize,
        totalPages: resolvedTotalPages,
        totalElements: resolvedTotalElements,
        items: items,
      );
      if (canUseDefaultFirstPageCache) {
        _historyCache[phonemeId] = result;
      }
      return result;
    });
  }

  @override
  Future<Result<IpaPracticeHistoryDetail>> getPracticeHistoryDetail(
    int practiceId,
  ) {
    if (practiceId <= 0) {
      return Future.value(
        Result.failure(_validation('A valid practice ID is required.')),
      );
    }
    return _personalCall((revision) async {
      final value = await _remoteDataSource.getPracticeHistoryDetail(
        practiceId,
      );
      _requireSession(revision);
      final dto = _data(value.success, value.data, value.message);
      final resolvedId = _id(
        dto.practiceId ?? practiceId,
        'practice history detail',
      );
      final result = IpaPracticeResult(
        practiceId: resolvedId,
        exampleWordId: dto.exampleWordId,
        phonemeId: dto.phonemeId,
        overallScore: dto.overallScore,
        scoreLevel: dto.scoreLevel,
        fluencyScore: dto.fluencyScore,
        completenessScore: dto.completenessScore,
        stressCorrect: dto.stressCorrect,
        syllableScores: _syllableScores(dto.syllables),
        phonemeScores: _phonemeScores(dto.phonemes),
      );
      return IpaPracticeHistoryDetail(
        practiceId: resolvedId,
        exampleWordId: dto.exampleWordId,
        phonemeId: dto.phonemeId,
        phonemeSymbol: dto.phonemeSymbol,
        word: dto.word,
        ipaTranscription: dto.ipaTranscription,
        meaningVi: dto.meaningVi,
        wordAudioUrl: dto.wordAudioUrl,
        ttsUrl: dto.ttsUrl,
        scoreColor: dto.scoreColor,
        practicedAt: _date(dto.practicedAt),
        result: result,
      );
    });
  }

  @override
  Future<Result<List<IpaBookmark>>> getBookmarks() => _personalCall((
    revision,
  ) async {
    final cached = _bookmarksCache;
    if (cached != null) return cached;
    final value = await _remoteDataSource.getBookmarks();
    _requireSession(revision);
    final result = _list(value.success, value.data, value.message, _bookmark);
    _bookmarksCache = result;
    return result;
  });

  @override
  Future<Result<IpaMasterySummary>> getMastery() =>
      _personalCall((revision) async {
        final cached = _masteryCache;
        if (cached != null) return cached;
        final value = await _remoteDataSource.getMastery();
        _requireSession(revision);
        final dto = _data(value.success, value.data, value.message);
        final result = IpaMasterySummary(
          totalPhonemes: dto.totalPhonemes,
          masteredCount: dto.masteredCount,
          learningCount: dto.learningCount,
          needsPracticeCount: dto.needsPracticeCount,
          unlearnedCount: dto.unlearnedCount,
          overallMasteryPercent: dto.overallMasteryPercent,
          phonemes: (dto.phonemes ?? const <IpaPhonemeMasteryDto>[])
              .map(_mastery)
              .toList(growable: false),
        );
        _masteryCache = result;
        return result;
      });

  @override
  Future<Result<List<IpaMinimalPair>>> getMinimalPairs() => _mapCall(() async {
    final value = await _remoteDataSource.getMinimalPairs();
    return _list(value.success, value.data, value.message, _minimalPair);
  });

  @override
  Future<Result<IpaPracticeResult>> submitPractice({
    required int exampleWordId,
    required RecordedAudio audio,
  }) {
    if (exampleWordId <= 0) {
      return Future.value(
        Result.failure(_validation('A valid example word is required.')),
      );
    }
    return _personalCall((revision) async {
      final file = File(audio.filePath);
      if (audio.filePath.trim().isEmpty || !await file.exists()) {
        throw _validation('A valid recorded audio file is required.');
      }
      if (!const {
        'audio/wav',
        'audio/webm',
        'audio/ogg',
      }.contains(audio.format.mimeType)) {
        throw const AppFailure(
          code: AppErrorCode.validation,
          message: 'Recording must be WAV, WEBM or OGG, at most 5 MB.',
          cause: IpaApiError(httpStatus: 415, code: 5010),
        );
      }
      if (audio.duration < minPracticeRecordingDuration) {
        throw const AppFailure(
          code: AppErrorCode.validation,
          message: 'Recording must be at least 0.5 seconds.',
          cause: IpaApiError(
            httpStatus: 400,
            code: 5012,
            symbolicCode: 'SPEAKING_AUDIO_EMPTY_OR_CORRUPTED',
          ),
        );
      }
      final size = await file.length();
      if (size == 0) {
        throw const AppFailure(
          code: AppErrorCode.validation,
          message: 'Recording must be WAV, WEBM or OGG, at most 5 MB.',
          cause: IpaApiError(
            httpStatus: 400,
            code: 5012,
            symbolicCode: 'SPEAKING_AUDIO_EMPTY_OR_CORRUPTED',
          ),
        );
      }
      if (size > 5 * 1024 * 1024) {
        throw _validation('Recording must be WAV, WEBM or OGG, at most 5 MB.');
      }
      final multipart = await MultipartFile.fromFile(
        audio.filePath,
        filename: file.uri.pathSegments.last,
        contentType: DioMediaType.parse(audio.format.mimeType),
      );
      _requireSession(revision);
      final value = await _remoteDataSource.submitPractice(
        exampleWordId: exampleWordId,
        audio: multipart,
      );
      _requireSession(revision);
      final dto = _data(value.success, value.data, value.message);
      final result = IpaPracticeResult(
        practiceId: dto.practiceId,
        exampleWordId: dto.exampleWordId,
        phonemeId: dto.phonemeId,
        overallScore: dto.overallScore,
        fluencyScore: dto.fluencyScore,
        completenessScore: dto.completenessScore,
        stressCorrect: dto.stressCorrect,
        scoreLevel: dto.scoreLevel,
        syllableScores: _syllableScores(dto.syllables),
        phonemeScores: _phonemeScores(dto.phonemes),
      );
      try {
        await _cache?.invalidateWhere(
          (resource, _) => const {
            CacheResource.stats,
            CacheResource.summary,
            CacheResource.learningProgress,
          }.contains(resource),
        );
      } on Object {
        // Accepted practice is never turned into a failed submission by caching.
      }
      return result;
    });
  }

  @override
  Future<Result<List<PronunciationRule>>> getRules({
    PronunciationRuleCategoryValue? category,
  }) => _mapCall(() async {
    final value = await _remoteDataSource.getRules(
      category: category?.backendValue,
    );
    return _list(value.success, value.data, value.message, _rule);
  });

  @override
  Future<Result<PronunciationRuleDetail>> getRuleDetail(int id) =>
      _mapCall(() async {
        final value = await _remoteDataSource.getRuleDetail(id);
        final dto = _data(value.success, value.data, value.message);
        return PronunciationRuleDetail(
          id: _id(dto.id, 'pronunciation rule'),
          category: PronunciationRuleCategoryValue.fromRaw(dto.category),
          title: BackendLocalizedText(vi: dto.titleVi),
          summary: dto.summaryVi == null
              ? null
              : BackendLocalizedText(vi: dto.summaryVi),
          contentMarkdown: dto.contentMarkdown,
          examples: (dto.examples ?? const <PronunciationRuleExampleDto>[])
              .map(
                (example) => PronunciationRuleExample(
                  word: example.word,
                  ipa: example.ipa,
                  meaning: example.meaning,
                  audioUrl: example.audioUrl,
                ),
              )
              .toList(growable: false),
          orderIndex: dto.orderIndex,
        );
      });

  @override
  Future<Result<PlayableAudioSource>> prepareAudioSource(
    PronunciationAudioRequest request,
  ) async {
    final rawDirectUrl = _usableUrl(request.directUrl);
    if (rawDirectUrl != null && !_isProtectedTts(rawDirectUrl)) {
      final resolvedDirect = _resolveBackendUrl(rawDirectUrl);
      if (resolvedDirect != null) {
        return Result.success(PlayableAudioSource.url(resolvedDirect));
      }
    }

    final rawTtsUrl = _usableUrl(request.ttsUrl);
    if (rawTtsUrl != null && !_isProtectedTts(rawTtsUrl)) {
      final resolvedTts = _resolveBackendUrl(rawTtsUrl);
      if (resolvedTts != null) {
        return Result.success(PlayableAudioSource.url(resolvedTts));
      }
    }

    final protectedCandidate = _isProtectedTts(rawDirectUrl)
        ? rawDirectUrl
        : (_isProtectedTts(rawTtsUrl) ? rawTtsUrl : null);
    final ttsUri = protectedCandidate == null
        ? null
        : Uri.tryParse(
            protectedCandidate.startsWith('/') ||
                    protectedCandidate.contains('://')
                ? protectedCandidate
                : '/$protectedCandidate',
          );
    final Map<String, String>? parameters;
    try {
      parameters = ttsUri?.queryParameters;
    } on FormatException {
      return const Result.success(PlayableAudioSource.unavailable());
    }
    final queryText = _usableUrl(parameters?['text']);
    final text = queryText ?? _usableUrl(request.text);
    if (text == null) {
      return const Result.success(PlayableAudioSource.unavailable());
    }
    final queryType = _usableUrl(parameters?['type']);
    final queryVoice = _usableUrl(parameters?['voice']);
    final resolvedVoice =
        queryVoice?.toUpperCase() ??
        (request.voice == PronunciationAudioVoice.male ? 'MALE' : 'FEMALE');

    return _personalCall((revision) async {
      final bytes = await _remoteDataSource.getTtsStream(
        text: text,
        type: queryType ?? 'WORD',
        voice: resolvedVoice,
      );
      _requireSession(revision);
      final result = await _ttsTempFileStore.writeMpegBytes(
        cacheKey: '$revision-${request.targetType.name}-$resolvedVoice-$text',
        bytes: bytes,
      );
      if (_tokens.sessionRevision != revision && result.dataOrNull != null) {
        await releaseTemporaryAudio(result.dataOrNull!);
        _requireSession(revision);
      }
      return result.fold(
        onSuccess: (source) => source,
        onFailure: (failure) => throw failure,
      );
    });
  }

  @override
  Future<Result<void>> releaseTemporaryAudio(PlayableAudioSource source) async {
    if (!source.isTemporaryFile) return const Result<void>.success(null);
    return _ttsTempFileStore.delete(source);
  }

  @override
  void invalidateAfterPracticeSuccess({required int phonemeId}) {
    _historyCache.remove(phonemeId);
    _masteryCache = null;
    _detailCache.remove(phonemeId);
  }

  @override
  void invalidateAfterBookmarkSuccess({required int phonemeId}) {
    _bookmarksCache = null;
    _detailCache.remove(phonemeId);
  }

  Future<Result<T>> _personalCall<T>(Future<T> Function(int) action) {
    final revision = _tokens.sessionRevision;
    if (_personalRevision != revision) {
      _historyCache.clear();
      _bookmarksCache = null;
      _masteryCache = null;
      _personalRevision = revision;
    }
    return _mapCall(() async {
      _requireSession(revision);
      final value = await action(revision);
      _requireSession(revision);
      return value;
    });
  }

  void _requireSession(int revision) {
    if (_tokens.sessionRevision != revision ||
        _tokens.currentTokenPair == null) {
      throw const AppFailure(
        code: AppErrorCode.unauthorized,
        message: 'The originating session is no longer active.',
      );
    }
  }

  Future<Result<T>> _mapCall<T>(Future<T> Function() action) async {
    try {
      return Result.success(await action());
    } on AppFailure catch (failure) {
      return Result.failure(failure);
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      final body = _parseErrorBody(error.response?.data);
      final apiError = _extractIpaApiError(statusCode: statusCode, body: body);
      if (statusCode == 429 || apiError?.code == 4029) {
        final data = body?['data'];
        final seconds =
            int.tryParse(error.response?.headers.value('retry-after') ?? '') ??
            (data is Map ? int.tryParse('${data['retryAfterSeconds']}') : null);
        return Result.failure(
          AppFailure(
            code: AppErrorCode.server,
            message: 'Pronunciation temporarily rate limited',
            cause: IpaRateLimit(
              code: apiError?.code,
              message: apiError?.message,
              retryAfterSeconds: seconds != null && seconds >= 0
                  ? seconds
                  : null,
            ),
          ),
        );
      }
      if (statusCode == 400 ||
          statusCode == 413 ||
          statusCode == 415 ||
          statusCode == 422) {
        return Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'The request could not be validated.',
            cause: apiError ?? error,
          ),
        );
      }
      final mapped = ExceptionMapper.toFailure(error);
      if (apiError != null) {
        return Result.failure(
          AppFailure(
            code: mapped.code,
            message: mapped.message,
            cause: apiError,
          ),
        );
      }
      return Result.failure(mapped);
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  Map<String, dynamic>? _parseErrorBody(Object? rawData) {
    try {
      var body = rawData;
      if (body is List<int> && body.isNotEmpty) {
        body = jsonDecode(utf8.decode(body));
      } else if (body is String && body.trim().isNotEmpty) {
        body = jsonDecode(body);
      }
      if (body is Map<String, dynamic>) return body;
      if (body is Map) {
        return body.map((key, value) => MapEntry('$key', value));
      }
    } on Object {
      // Proxy and binary error bodies need not be application JSON.
    }
    return null;
  }

  IpaApiError? _extractIpaApiError({
    required int? statusCode,
    required Map<String, dynamic>? body,
  }) {
    int? code;
    String? symbolicCode;
    String? message;
    if (body != null) {
      final rawCode = body['code'];
      if (rawCode is int) {
        code = rawCode;
      } else if (rawCode != null) {
        code = int.tryParse('$rawCode');
      }
      final rawSymbolic = body['errorCode'] ?? body['code'];
      if (rawSymbolic is String &&
          RegExp(r'^[A-Z0-9_]{1,100}$').hasMatch(rawSymbolic.trim())) {
        symbolicCode = rawSymbolic.trim();
      }
      if (body['message'] is String) {
        final trimmed = (body['message'] as String).trim();
        if (trimmed.isNotEmpty) message = trimmed;
      }
    }
    if (code == null &&
        symbolicCode == null &&
        message == null &&
        statusCode == null) {
      return null;
    }
    return IpaApiError(
      httpStatus: statusCode,
      code: code,
      symbolicCode: symbolicCode,
      message: message,
    );
  }

  T _data<T>(bool? success, T? data, String? message) {
    if (success != true || data == null) throw _contract(message);
    return data;
  }

  List<T> _list<T, D>(
    bool? success,
    List<D>? data,
    String? message,
    T Function(D) mapper,
  ) {
    if (success != true || data == null) throw _contract(message);
    return data.map(mapper).toList(growable: false);
  }

  IpaPhoneme _phoneme(IpaPhonemeResponseDto dto) => IpaPhoneme(
    id: _id(dto.id, 'phoneme'),
    symbol: _text(dto.symbol, 'phoneme symbol'),
    type: IpaPhonemeTypeValue.fromRaw(dto.phonemeType),
    name: BackendLocalizedText(vi: dto.nameVi),
    isCommonVietnameseError: dto.isCommonVnError,
    audioMaleUrl: _resolveBackendUrl(dto.audioMaleUrl),
    audioFemaleUrl: _resolveBackendUrl(dto.audioFemaleUrl),
    cefrIntroLevel: dto.cefrIntroLevel == null
        ? null
        : IpaCefrLevelValue.fromRaw(dto.cefrIntroLevel),
  );

  IpaExampleWord _exampleWord(IpaExampleWordResponseDto dto) => IpaExampleWord(
    id: _id(dto.id, 'example word'),
    word: dto.word,
    ipaTranscription: dto.ipaTranscription,
    audioUrl: _resolveBackendUrl(dto.audioUrl),
    ttsUrl: _resolveBackendUrl(dto.ttsUrl),
  );

  IpaPracticeHistoryItem _history(IpaPracticeHistoryResponseDto dto) =>
      IpaPracticeHistoryItem(
        id: _id(dto.id, 'practice history'),
        exampleWordId: dto.exampleWordId,
        phonemeId: dto.phonemeId,
        word: dto.word,
        ipaTranscription: dto.ipaTranscription,
        meaningVi: dto.meaningVi,
        overallScore: dto.overallScore,
        scoreLevel: dto.scoreLevel,
        fluencyScore: dto.fluencyScore,
        completenessScore: dto.completenessScore,
        stressCorrect: dto.stressCorrect,
        scoreColor: dto.scoreColor,
        practicedAt: _date(dto.practicedAt),
      );

  IpaBookmark _bookmark(IpaPhonemeBookmarkResponseDto dto) => IpaBookmark(
    phonemeId: _id(dto.phonemeId, 'bookmark phoneme'),
    symbol: _text(dto.symbol, 'bookmark phoneme symbol'),
    type: dto.phonemeType == null
        ? null
        : IpaPhonemeTypeValue.fromRaw(dto.phonemeType),
    name: dto.nameVi == null ? null : BackendLocalizedText(vi: dto.nameVi),
    audioMaleUrl: _resolveBackendUrl(dto.audioMaleUrl),
    audioFemaleUrl: _resolveBackendUrl(dto.audioFemaleUrl),
    isCommonVietnameseError: dto.isCommonVnError,
    cefrIntroLevel: dto.cefrIntroLevel == null
        ? null
        : IpaCefrLevelValue.fromRaw(dto.cefrIntroLevel),
    pronunciationTip: dto.pronunciationTipVi == null
        ? null
        : BackendLocalizedText(vi: dto.pronunciationTipVi),
    bookmarkedAt: _date(dto.bookmarkedAt),
  );

  IpaPhonemeMastery _mastery(IpaPhonemeMasteryDto dto) => IpaPhonemeMastery(
    id: _id(dto.id, 'mastery phoneme'),
    symbol: _text(dto.symbol, 'mastery phoneme symbol'),
    status: IpaMasteryStatusValue.fromRaw(dto.masteryStatus),
    name: dto.nameVi == null ? null : BackendLocalizedText(vi: dto.nameVi),
    type: dto.phonemeType == null
        ? null
        : IpaPhonemeTypeValue.fromRaw(dto.phonemeType),
    averageScore: dto.averageScore,
    maxScore: dto.maxScore,
    practiceCount: dto.practiceCount,
    isCommonVietnameseError: dto.isCommonVnError,
  );

  IpaMinimalPair _minimalPair(IpaMinimalPairResponseDto dto) => IpaMinimalPair(
    id: _id(dto.id, 'minimal pair'),
    title: dto.title,
    description: dto.description,
    phoneme1Id: dto.phoneme1Id,
    phoneme1Symbol: dto.phoneme1Symbol,
    word1: dto.word1,
    ipa1: dto.ipa1,
    audio1Url: dto.audio1Url,
    phoneme2Id: dto.phoneme2Id,
    phoneme2Symbol: dto.phoneme2Symbol,
    word2: dto.word2,
    ipa2: dto.ipa2,
    audio2Url: dto.audio2Url,
  );

  List<IpaSyllableScore> _syllableScores(List<SyllableScoreDto>? dtos) => [
    for (final syllable in dtos ?? const <SyllableScoreDto>[])
      if (syllable.syllable?.trim().isNotEmpty ?? false)
        IpaSyllableScore(
          syllable: syllable.syllable!,
          accuracyScore: syllable.accuracyScore,
          scoreLevel: syllable.scoreLevel,
          color: syllable.color,
        ),
  ];

  List<IpaPhonemeScore> _phonemeScores(List<PhonemeScoreDto>? dtos) =>
      (dtos ?? const <PhonemeScoreDto>[])
          .map(_score)
          .whereType<IpaPhonemeScore>()
          .toList(growable: false);

  IpaPhonemeScore? _score(PhonemeScoreDto dto) {
    final phoneme = dto.phoneme;
    if (phoneme == null || phoneme.trim().isEmpty) {
      return null;
    }
    return IpaPhonemeScore(
      phoneme: phoneme,
      accuracyScore: dto.accuracyScore,
      color: dto.color,
      expectedPhoneme: dto.expectedPhoneme,
      recognizedPhoneme: dto.recognizedPhoneme,
      errorType: dto.errorType,
      correctionHint: dto.correctionHint,
      scoreLevel: dto.scoreLevel,
    );
  }

  PronunciationRule _rule(PronunciationRuleResponseDto dto) =>
      PronunciationRule(
        id: _id(dto.id, 'pronunciation rule'),
        category: PronunciationRuleCategoryValue.fromRaw(dto.category),
        title: BackendLocalizedText(vi: dto.titleVi),
        summary: dto.summaryVi == null
            ? null
            : BackendLocalizedText(vi: dto.summaryVi),
        orderIndex: dto.orderIndex,
      );

  int _id(int? value, String label) {
    if (value == null || value <= 0) throw _contract('Missing $label ID.');
    return value;
  }

  String _text(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      throw _contract('Missing $label.');
    }
    return value;
  }

  DateTime? _date(String? value) {
    final trimmed = _usableUrl(value);
    return trimmed == null ? null : DateTime.tryParse(trimmed);
  }

  AppFailure _validation(String message) =>
      AppFailure(code: AppErrorCode.validation, message: message);

  AppFailure _contract([String? message]) => AppFailure(
    code: AppErrorCode.parsing,
    message: message ?? 'Response data could not be parsed.',
  );

  String? _usableUrl(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  bool _isProtectedTts(String? raw) {
    final usable = _usableUrl(raw);
    if (usable == null) return false;
    final normalized = usable.startsWith('/') || usable.contains('://')
        ? usable
        : '/$usable';
    return Uri.tryParse(normalized)?.path == '/api/v1/ipa/phonemes/tts/stream';
  }

  String? _resolveBackendUrl(String? raw) {
    final usable = _usableUrl(raw);
    if (usable == null) return null;
    final uri = Uri.tryParse(usable);
    if (uri == null ||
        uri.userInfo.isNotEmpty ||
        usable.contains(r'\') ||
        RegExp(r'%(?![0-9a-fA-F]{2})').hasMatch(usable)) {
      return null;
    }
    if (uri.hasScheme) {
      if (uri.host.isEmpty || uri.host.contains('%')) return null;
      final scheme = uri.scheme.toLowerCase();
      return scheme == 'http' || scheme == 'https' ? usable : null;
    }
    if (uri.hasAuthority || uri.path.isEmpty || uri.path == '/') return null;
    final baseRaw = _usableUrl(_networkConfig?.baseUrl);
    if (baseRaw == null) return null;
    final baseUri = Uri.tryParse(baseRaw);
    if (baseUri == null || !baseUri.hasScheme || baseUri.host.isEmpty) {
      return null;
    }
    if (baseUri.scheme != 'http' && baseUri.scheme != 'https') return null;
    final path = usable.startsWith('/') ? usable : '/$usable';
    return '${baseUri.origin}$path';
  }
}
