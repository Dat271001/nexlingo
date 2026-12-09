import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/network/expected_cancellation.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/speaking_event.dart';
import '../../domain/entities/speaking_models.dart';
import '../../domain/entities/speaking_report_summary.dart';
import '../../domain/repositories/speaking_repository.dart';
import '../api/speaking_api.dart';
import '../dto/speaking_dtos.dart';
import '../stream/speaking_sse_parser.dart';

final class SpeakingRepositoryImpl
    implements SpeakingRepository, SpeakingRequestScope {
  SpeakingRepositoryImpl({
    required Dio dio,
    required TokenManager tokenManager,
    required TokenRefreshCoordinator refreshCoordinator,
    AppLogger logger = const NoopAppLogger(),
    Future<Directory> Function()? temporaryDirectory,
    SwrCache? cache,
    Set<(int, int)>? observedReportAwards,
  }) : _dio = dio,
       _api = SpeakingApi(dio),
       _tokens = tokenManager,
       _refresh = refreshCoordinator,
       _logger = logger,
       _temporaryDirectory = temporaryDirectory ?? getTemporaryDirectory,
       _cache = cache,
       _observedReportAwards = observedReportAwards ?? {};
  final Dio _dio;
  final SpeakingApi _api;
  final TokenManager _tokens;
  final TokenRefreshCoordinator _refresh;
  final AppLogger _logger;
  final Future<Directory> Function() _temporaryDirectory;
  final SwrCache? _cache;
  final Set<(int, int)> _observedReportAwards;
  final Set<String> _ownedMedia = {};
  final Set<CancelToken> _requests = {};

  @override
  SpeakingRepository createScope() => SpeakingRepositoryImpl(
    dio: _dio,
    tokenManager: _tokens,
    refreshCoordinator: _refresh,
    logger: _logger,
    temporaryDirectory: _temporaryDirectory,
    cache: _cache,
    observedReportAwards: _observedReportAwards,
  );

  @override
  void cancelRequests() {
    final pending = _requests.toList();
    _requests.clear();
    for (final request in pending) {
      request.cancel();
    }
    if (kDebugMode) _logger.debug('Speaking local requests cancelled');
  }

  static const _cancelled = AppFailure(
    code: AppErrorCode.unknown,
    message: 'Speaking request cancelled.',
    cause: SpeakingRequestCancelled(),
  );

  T _data<T>(SpeakingEnvelopeDto<T> envelope) {
    if (envelope.success != true || envelope.data == null) {
      throw const FormatException('Invalid Speaking acknowledgement.');
    }
    return envelope.data as T;
  }

  Future<Result<T>> _call<T>(Future<T> Function(CancelToken) call) async {
    final revision = _tokens.sessionRevision;
    final cancel = CancelToken();
    _requests.add(cancel);
    try {
      final data = await call(cancel);
      if (cancel.isCancelled) {
        if (data is SpeakingMedia) await releaseAudio(data);
        return const Result.failure(_cancelled);
      }
      if (revision != _tokens.sessionRevision) {
        if (data is SpeakingMedia) await releaseAudio(data);
        return Result.failure(_expired);
      }
      if (data is SpeakingSession &&
          data.hasGeneratedReport &&
          data.xpEarned != null &&
          _observedReportAwards.add((revision, data.id))) {
        await _cache?.invalidateWhere(
          (resource, _) => const {
            CacheResource.stats,
            CacheResource.summary,
            CacheResource.learningProgress,
          }.contains(resource),
        );
      }
      return Result.success(data);
    } on Object catch (error) {
      if (isExpectedCancellation(error) || cancel.isCancelled) {
        if (kDebugMode) {
          _logger.debug('Speaking request cancelled during local cleanup');
        }
        return const Result.failure(_cancelled);
      }
      return Result.failure(_failure(error));
    } finally {
      _requests.remove(cancel);
    }
  }

  Future<T> _mutation<T>(Future<T> Function() call) async {
    final revision = _tokens.sessionRevision;
    final access = _tokens.accessToken;
    try {
      return await call();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 &&
          revision == _tokens.sessionRevision &&
          access == _tokens.accessToken) {
        try {
          await _refresh.refreshOnce();
        } on Object {
          /* Existing session owner handles expiry. */
        }
      }
      rethrow; // Refresh credentials only, never replay a mutation.
    }
  }

  void _key(String key) {
    if (!RegExp(r'^[A-Za-z0-9_-]{8,100}$').hasMatch(key)) {
      throw const FormatException('Invalid operation identity.');
    }
  }

  @override
  Future<Result<SpeakingInputAccepted>> submitText(
    int sessionId,
    String key,
    String text,
  ) => _call((cancel) async {
    speakingId(sessionId);
    _key(key);
    if (text.trim().isEmpty || text.length > 4000) {
      throw const FormatException('Invalid text length.');
    }
    return _data(
      await _mutation(
        () => _api.textInput(
          sessionId,
          key,
          SpeakingTextRequestDto(text),
          cancelToken: cancel,
        ),
      ),
    ).toDomain();
  });

  @override
  Future<Result<List<String>>> hints(int sessionId, String key) => _call((
    cancel,
  ) async {
    speakingId(sessionId);
    _key(key);
    final phrases = _data(
      await _mutation(() => _api.hints(sessionId, key, cancelToken: cancel)),
    ).phrases;
    if (phrases == null) throw const FormatException('Unsupported hints.');
    return List.unmodifiable(phrases.where((value) => value.trim().isNotEmpty));
  });

  @override
  Future<Result<void>> retrySession(int sessionId) => _call((cancel) async {
    speakingId(sessionId);
    final receipt = await _mutation(
      () => _api.retrySession(sessionId, cancelToken: cancel),
    );
    if (receipt.success != true) {
      throw const FormatException('Retry not acknowledged.');
    }
  });

  @override
  Future<Result<SpeakingSession>> end(int sessionId) => _call((cancel) async {
    speakingId(sessionId);
    final result = _data(
      await _mutation(() => _api.end(sessionId, cancelToken: cancel)),
    ).toDomain();
    if (result.id != sessionId) {
      throw const FormatException('Session mismatch.');
    }
    return result;
  });

  @override
  Future<Result<SpeakingScenarioPage>> scenarios({
    int page = 0,
    String? title,
  }) => _call((cancel) async {
    if (page < 0) throw const FormatException('Invalid page.');
    final dto = _data(
      await _api.scenarios(page, 20, true, title: title, cancelToken: cancel),
    );
    if (dto.currentPage != page ||
        dto.totalPages == null ||
        dto.content == null) {
      throw const FormatException('Invalid page.');
    }
    final items = dto.content!
        .map((e) {
          speakingId(e.id);
          return e.toDomain();
        })
        .toList(growable: false);
    return SpeakingScenarioPage(
      items: items,
      page: page,
      totalPages: dto.totalPages!,
    );
  });

  @override
  Future<Result<SpeakingReportPageResult>> reports({
    int page = 0,
    int size = 20,
  }) => _call((cancel) async {
    if (page < 0 || size < 1) throw const FormatException('Invalid page.');
    final dto = _data(await _api.reports(page, size, cancelToken: cancel));
    if (dto.currentPage != page) throw const FormatException('Page mismatch.');
    return dto.toDomain();
  });

  @override
  Future<Result<SpeakingSession>> start(int scenarioId, String key) =>
      _call((cancel) async {
        speakingId(scenarioId);
        _key(key);
        final value = _data(
          await _mutation(
            () => _api.start(
              key,
              SpeakingStartRequestDto(scenarioId),
              cancelToken: cancel,
            ),
          ),
        ).toDomain();
        if (value.scenarioId != scenarioId) {
          throw const FormatException('Scenario mismatch.');
        }
        return value;
      });
  @override
  Future<Result<SpeakingSession>> recover(String startKey) => _call((
    cancel,
  ) async {
    _key(startKey);
    return _data(await _api.recover(startKey, cancelToken: cancel)).toDomain();
  });
  @override
  Future<Result<List<SpeakingSession>>> active() => _call(
    (cancel) async => _data(
      await _api.active(cancelToken: cancel),
    ).map((e) => e.toDomain()).toList(growable: false),
  );
  @override
  Future<Result<SpeakingSession>> report(int sessionId) => _call((
    cancel,
  ) async {
    speakingId(sessionId);
    final value = _data(
      await _api.report(sessionId, cancelToken: cancel),
    ).toDomain();
    if (value.id != sessionId) throw const FormatException('Session mismatch.');
    if (kDebugMode) {
      _logger.debug(
        'Speaking report sessionId=$sessionId status=${value.status.name} '
        'turns=${value.turns.length}',
      );
      for (final turn in value.turns.take(200)) {
        if (const bool.fromEnvironment('NETWORK_LOG_VERBOSE_SSE') ||
            turn.status == SpeakingTurnStatus.failed ||
            turn.audioStatus == SpeakingAudioStatus.failed ||
            turn.evaluationStatus == SpeakingEvaluationStatus.failed) {
          _traceTurn(sessionId, 'report', turn);
        }
      }
    }
    return value;
  });

  void _traceTurn(int sessionId, String source, SpeakingTurn turn) {
    if (!kDebugMode) return;
    _logger.debug(
      'Speaking $source sessionId=$sessionId turnId=${turn.id} '
      'turnIndex=${turn.turnIndex} speaker=${turn.speaker.name} '
      'status=${turn.status.name} audio=${turn.audioStatus.name} '
      'evaluation=${turn.evaluationStatus.name} '
      'errorCode=${_safeSymbolic(turn.errorCode)} '
      'audioErrorCode=${_safeSymbolic(turn.audioErrorCode)}',
    );
  }

  @override
  Future<Result<void>> retryTurn(int sessionId, int turnId) async {
    final result = await _call<void>((cancel) async {
      speakingId(sessionId);
      speakingId(turnId);
      final receipt = await _mutation(
        () => _api.retryTurn(sessionId, turnId, cancelToken: cancel),
      );
      if (receipt.success != true) {
        throw const FormatException('Invalid Speaking retry acknowledgement.');
      }
    });
    final error = result.failureOrNull?.cause;
    if (kDebugMode && error is SpeakingError) {
      _logger.debug(
        'Speaking retryFailure sessionId=$sessionId turnId=$turnId '
        'status=${error.httpStatus ?? 'none'} code=${error.code ?? 'none'}',
      );
    }
    return result;
  }

  String _safeSymbolic(String? value) => value == null
      ? 'none'
      : RegExp(r'^[A-Z0-9_]{1,100}$').hasMatch(value)
      ? value
      : 'UNKNOWN';

  @override
  Future<Result<SpeakingInputAccepted>> upload(
    int sessionId,
    String key,
    String path,
  ) => _call((cancel) async {
    speakingId(sessionId);
    _key(key);
    final file = File(path);
    final size = await file.length();
    if (size <= 44 || size > 5 * 1024 * 1024) {
      throw const FormatException('Invalid recording size.');
    }
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        path,
        filename: 'recording.wav',
        contentType: DioMediaType('audio', 'wav'),
      ),
    });
    final response = await _mutation(
      () => _dio.post<Object?>(
        '/api/v1/speaking-session/$sessionId/audio-input',
        data: form,
        cancelToken: cancel,
        options: Options(headers: {'Idempotency-Key': key}),
      ),
    );
    return _data(
      SpeakingEnvelopeDto<SpeakingInputDto>.fromJson(
        speakingObject(response.data),
        (e) => SpeakingInputDto.fromJson(speakingObject(e)),
      ),
    ).toDomain();
  });

  @override
  Stream<Result<SpeakingEvent>> watch(int sessionId) {
    final cancel = CancelToken();
    final revision = _tokens.sessionRevision;
    StreamSubscription<SpeakingEvent>? subscription;
    var cancelled = false;
    late final StreamController<Result<SpeakingEvent>> controller;
    Future<void> open() async {
      try {
        speakingId(sessionId);
        final response = await _dio.get<ResponseBody>(
          '/api/v1/speaking-session/$sessionId/stream-response',
          cancelToken: cancel,
          options: Options(
            responseType: ResponseType.stream,
            receiveTimeout: const Duration(seconds: 130),
            headers: {'Accept': 'text/event-stream'},
          ),
        );
        final isEventStream = (response.headers.value('content-type') ?? '')
            .startsWith('text/event-stream');
        if (kDebugMode) {
          _logger.debug(
            'Speaking stream sessionId=$sessionId eventStream=$isEventStream',
          );
        }
        if (!isEventStream) {
          throw const FormatException('Expected event stream.');
        }
        if (cancelled) {
          // Attach an error consumer even when headers arrive after detachment.
          await response.data!.stream
              .listen((_) {}, onError: (Object _) {})
              .cancel();
          return;
        }
        subscription = const SpeakingSseParser()
            .parse(response.data!.stream)
            .listen(
              (event) {
                if (cancelled || controller.isClosed) return;
                if (revision != _tokens.sessionRevision) {
                  controller.add(const Result.failure(_expired));
                  unawaited(controller.close());
                  return;
                }
                controller.add(Result.success(event));
                if (kDebugMode) {
                  switch (event) {
                    case SpeakingHeartbeatEvent():
                      break;
                    case SpeakingTurnEvent():
                      _traceTurn(
                        sessionId,
                        event.textFinal ? 'text-final' : 'snapshot',
                        event.turn,
                      );
                    case SpeakingSessionEvent():
                      _logger.debug(
                        'Speaking session sessionId=$sessionId status=${event.status.name}',
                      );
                    case SpeakingAudioEvent():
                      _logger.debug(
                        'Speaking audio sessionId=$sessionId turnId=${event.turnId}',
                      );
                    case SpeakingDoneEvent():
                      _logger.debug(
                        'Speaking done sessionId=$sessionId turnId=${event.turnId}',
                      );
                    case SpeakingErrorEvent():
                      _logger.debug(
                        'Speaking error sessionId=$sessionId turnId=${event.turnId} code=${_safeSymbolic(event.errorCode)}',
                      );
                  }
                }
                if (event is SpeakingDoneEvent || event is SpeakingErrorEvent) {
                  unawaited(controller.close());
                }
              },
              onError: (Object error) {
                if (cancelled || controller.isClosed) return;
                if (isExpectedCancellation(error)) {
                  unawaited(controller.close());
                  return;
                }
                if (kDebugMode) {
                  _logger.warning(
                    'Speaking streamFailure sessionId=$sessionId kind=${error.runtimeType}'
                    '${error is SpeakingSseException ? ' problem=${error.problem.name}' : ''}',
                  );
                }
                controller.add(Result.failure(_failure(error)));
                unawaited(controller.close());
              },
              onDone: () {
                if (kDebugMode && !cancelled && !controller.isClosed) {
                  _logger.warning(
                    'Speaking SSE disconnected unexpectedly sessionId=$sessionId',
                  );
                }
                if (!controller.isClosed) unawaited(controller.close());
              },
            );
      } on Object catch (error) {
        if (!cancelled && !controller.isClosed) {
          if (isExpectedCancellation(error)) {
            unawaited(controller.close());
            return;
          }
          if (kDebugMode) {
            _logger.warning(
              'Speaking streamOpenFailure sessionId=$sessionId kind=${error.runtimeType}',
            );
          }
          controller.add(Result.failure(_failure(error)));
          unawaited(controller.close());
        }
      }
    }

    controller = StreamController<Result<SpeakingEvent>>(
      onListen: () {
        _requests.add(cancel);
        unawaited(open());
      },
      onCancel: () {
        if (cancelled) return;
        if (kDebugMode && !controller.isClosed) {
          _logger.debug('Speaking SSE cancelled locally sessionId=$sessionId');
        }
        cancelled = true;
        _requests.remove(cancel);
        // Detach the parser first; transport teardown must not gate route exit.
        final cleanup = subscription?.cancel();
        cancel.cancel();
        if (cleanup != null) {
          unawaited(
            cleanup.catchError((Object error) {
              if (kDebugMode) {
                _logger.debug(
                  'Speaking stream detached (${error.runtimeType})',
                );
              }
            }),
          );
        }
      },
    );
    return controller.stream;
  }

  @override
  Future<Result<SpeakingMedia>> prepareAudio(int sessionId, int turnId) =>
      _call((cancel) async {
        speakingId(sessionId);
        speakingId(turnId);
        final revision = _tokens.sessionRevision;
        final response = await _dio.get<List<int>>(
          '/api/v1/speaking-session/$sessionId/turns/$turnId/audio',
          cancelToken: cancel,
          options: Options(
            responseType: ResponseType.bytes,
            followRedirects: false,
          ),
        );
        final mime = response.headers
            .value('content-type')
            ?.split(';')
            .first
            .trim();
        final bytes = response.data;
        final extension = switch (mime) {
          'audio/mpeg' => 'mp3',
          'audio/wav' => 'wav',
          'audio/webm' => 'webm',
          'audio/ogg' => 'ogg',
          'audio/mp4' => 'm4a',
          _ => null,
        };
        if (revision != _tokens.sessionRevision) {
          throw const FormatException('Session changed.');
        }
        if (bytes == null || bytes.isEmpty || extension == null) {
          throw const FormatException('Unsupported Speaking media.');
        }
        final root = await _temporaryDirectory();
        final dir = await root.createTemp('speaking_response_');
        final file = File('${dir.path}/response.$extension');
        try {
          await file.writeAsBytes(bytes, flush: true);
          if (revision != _tokens.sessionRevision) {
            throw const FormatException('Session changed.');
          }
        } on Object {
          await dir.delete(recursive: true);
          rethrow;
        }
        _ownedMedia.add(file.path);
        return SpeakingMedia(file.path);
      });
  @override
  Future<void> releaseAudio(SpeakingMedia media) async {
    if (!_ownedMedia.contains(media.path)) return;
    try {
      final file = File(media.path);
      if (await file.exists()) await file.delete();
      if (await file.parent.exists()) await file.parent.delete();
      _ownedMedia.remove(media.path);
    } on FileSystemException {
      // Keep ownership for later cleanup; never fail navigation on temp cleanup.
    }
  }

  AppFailure _failure(Object error) {
    final mapped = ExceptionMapper.toFailure(error);
    int? code, status;
    String? symbolicCode;
    if (error is DioException) {
      status = error.response?.statusCode;
      try {
        var body = error.response?.data;
        if (body is List<int>) body = jsonDecode(utf8.decode(body));
        if (body is Map<String, dynamic>) {
          code = body['code'] is int ? body['code'] as int : null;
          final symbolic = body['errorCode'] ?? body['code'];
          if (symbolic is String &&
              RegExp(r'^[A-Z0-9_]{1,100}$').hasMatch(symbolic)) {
            symbolicCode = symbolic;
          }
        }
      } on Object {
        /* Proxy and binary error bodies need not be application JSON. */
      }
    }
    return AppFailure(
      code: mapped.code,
      message: 'Speaking request could not complete.',
      cause: SpeakingError(
        httpStatus: status,
        code: code,
        symbolicCode: symbolicCode,
      ),
    );
  }

  static const _expired = AppFailure(
    code: AppErrorCode.unauthorized,
    message: 'Session changed.',
  );
}
