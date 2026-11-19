import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/cache_policy.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/network/interceptors/safe_logging_interceptor.dart';
import 'package:nexlingo/features/speaking/data/repositories/speaking_repository_impl.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_repository.dart';

import '../../../helpers/fakes/fake_session_expiration_notifier.dart';
import '../../../helpers/fakes/fake_token_storage.dart';
import '../speaking_fixtures.dart';

void main() {
  late Directory root;
  late Dio dio;
  late _Adapter adapter;
  late SpeakingRepositoryImpl repo;
  late TokenManager tokens;
  late _Logger logger;
  Future<Directory> Function()? prepareDirectory;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('speaking-http-test-');
    dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    adapter = _Adapter();
    dio.httpClientAdapter = adapter;
    tokens = TokenManager(FakeTokenStorage());
    prepareDirectory = null;
    logger = _Logger();
    repo = SpeakingRepositoryImpl(
      dio: dio,
      tokenManager: tokens,
      logger: logger,
      refreshCoordinator: TokenRefreshCoordinator(
        tokenManager: tokens,
        sessionExpirationNotifier: FakeSessionExpirationNotifier(),
        refresh: (_) async => throw StateError('No refresh expected'),
      ),
      temporaryDirectory: () async =>
          prepareDirectory == null ? root : await prepareDirectory!(),
    );
  });
  tearDown(() async {
    dio.close(force: true);
    await root.delete(recursive: true);
  });
  test('report history uses backend page schema and nullable values', () async {
    adapter.json = {
      'success': true,
      'data': {
        'currentPage': 1,
        'pageSize': 20,
        'totalPages': 2,
        'totalElements': 21,
        'content': [
          {
            'sessionId': 42,
            'scenarioTitleEn': 'Interview',
            'scenarioTitleVi': null,
            'cefrLevel': 'B1',
            'fluencyScore': null,
            'taskCompletionScore': 0,
            'startedAt': '2026-10-02T20:14:00',
          },
        ],
      },
    };
    final result = await repo.reports(page: 1);
    expect(result.isSuccess, true);
    expect(adapter.requests.single.path, '/api/v1/speaking-session/reports');
    expect(adapter.requests.single.queryParameters, {'page': 1, 'size': 20});
    expect(result.dataOrNull!.items.single.fluencyScore, isNull);
    expect(result.dataOrNull!.items.single.taskCompletionScore, 0);
    expect(result.dataOrNull!.hasMore, false);
    adapter.json = {
      'success': true,
      'data': {
        'currentPage': 0,
        'pageSize': 20,
        'totalPages': 0,
        'totalElements': 0,
        'content': <Object>[],
      },
    };
    expect((await repo.reports(page: 1)).isFailure, true);
  });
  test(
    'server XP report invalidates only affected summaries once across scopes',
    () async {
      final cache = SwrCache();
      await cache.activateAccount('learner');
      await cache.put(CacheKeys.stats, 12);
      await cache.put(CacheKeys.profile, 'profile');
      final progressKey = CacheKey(CacheResource.learningProgress, ['summary']);
      await cache.put(progressKey, 10);
      final repository = SpeakingRepositoryImpl(
        dio: dio,
        tokenManager: tokens,
        cache: cache,
        refreshCoordinator: TokenRefreshCoordinator(
          tokenManager: tokens,
          sessionExpirationNotifier: FakeSessionExpirationNotifier(),
          refresh: (_) async => throw StateError('No refresh expected'),
        ),
      );
      adapter.json = {
        'success': true,
        'data': {'sessionId': 42, 'status': 'COMPLETED', 'xpEarned': 73},
      };
      expect((await repository.report(42)).dataOrNull?.xpEarned, 73);
      expect(
        cache.get<int>(CacheKeys.stats, CachePolicies.metrics)?.invalidated,
        true,
      );
      expect(
        cache.get<int>(progressKey, CachePolicies.metrics)?.invalidated,
        true,
      );
      expect(
        cache
            .get<String>(CacheKeys.profile, CachePolicies.metrics)
            ?.invalidated,
        false,
      );
      await cache.put(CacheKeys.stats, 85);
      await repository.createScope().report(42);
      expect(
        cache.get<int>(CacheKeys.stats, CachePolicies.metrics)?.invalidated,
        false,
      );
      expect(cache.get<int>(CacheKeys.stats, CachePolicies.metrics)?.data, 85);
    },
  );
  test(
    'owner cancellation is typed, silent and does not cancel another scope',
    () async {
      dio.interceptors.add(SafeLoggingInterceptor(logger));
      adapter.waitForCancel = true;
      final session = repo.scoped();
      final media = repo.scoped();
      final input = session.submitText(42, 'stable-input-key', 'private reply');
      await adapter.requestArrived.future;
      final audio = media.prepareAudio(42, 10);
      while (adapter.requests.length < 2) {
        await Future<void>.delayed(Duration.zero);
      }
      session.cancelPendingRequests();
      session.cancelPendingRequests();
      expect(isSpeakingCancellation((await input).failureOrNull), true);
      expect(adapter.requests.last.cancelToken!.isCancelled, false);
      media.cancelPendingRequests();
      expect(isSpeakingCancellation((await audio).failureOrNull), true);
      expect(logger.warnings, isEmpty);
      expect(logger.messages.join(), contains('private reply'));
      expect(logger.messages.join(), isNot(contains('stable-input-key')));
      expect(logger.messages.join(), isNot(contains('X API ERROR')));
      final cancellations = logger.messages.where(
        (message) => message.contains('Request cancelled intentionally'),
      );
      expect(cancellations, hasLength(2));
      expect(cancellations.join(), isNot(contains('private reply')));
      adapter.waitForCancel = false;
      adapter.json = {
        'success': true,
        'data': {'turnId': 102, 'status': 'PENDING', 'transcript': 'reply'},
      };
      expect(
        (await session.submitText(42, 'stable-input-key', 'reply')).isSuccess,
        true,
      );
      expect(adapter.requests.last.cancelToken!.isCancelled, false);
      expect(
        adapter.requests.first.headers['Idempotency-Key'],
        adapter.requests.last.headers['Idempotency-Key'],
      );
    },
  );

  for (final cancelScope in [false, true]) {
    test('cancel an open SSE body silently (scope=$cancelScope)', () async {
      final body = StreamController<Uint8List>();
      adapter.body = body.stream;
      adapter.mime = 'text/event-stream';
      final events = <Object>[];
      final first = Completer<void>();
      final done = Completer<void>();
      final sub = repo.watch(42).listen((event) {
        events.add(event);
        if (!first.isCompleted) first.complete();
      }, onDone: done.complete);
      await adapter.requestArrived.future;
      body.add(
        Uint8List.fromList(
          utf8.encode(
            'event: session\ndata: {"sessionId":42,"status":"ONGOING"}\n\n',
          ),
        ),
      );
      await first.future;
      if (cancelScope) {
        repo.cancelRequests();
        await done.future;
      }
      await sub.cancel();
      await sub.cancel();
      expect(events, hasLength(1));
      await body.close();
    });
  }
  test('Start uses typed body/key; 202 remains pending', () async {
    adapter.json = {
      'success': true,
      'data': {
        'id': 42,
        'scenarioId': 1,
        'greetingTurnId': 10,
        'status': 'ONGOING',
        'turns': <Object>[],
      },
    };
    adapter.status = 202;
    final result = await repo.start(1, 'stable-start-key');
    expect(result.dataOrNull!.turns, isEmpty);
    expect(result.dataOrNull!.canSubmit, false);
    expect(adapter.requests.single.data, {'scenarioId': 1});
    expect(
      adapter.requests.single.headers['Idempotency-Key'],
      'stable-start-key',
    );
  });
  test(
    'processing retry accepts 202/null without parsing a new turn',
    () async {
      adapter.status = 202;
      adapter.json = {'success': true, 'data': null};
      expect((await repo.retryTurn(42, 10)).isSuccess, true);
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/api/v1/speaking-session/42/turns/10/retry');
      expect(request.headers.containsKey('Idempotency-Key'), false);
      expect(request.queryParameters, isEmpty);
      expect(request.data, isNull);
    },
  );
  test('processing retry rejects an unsuccessful 202 envelope', () async {
    adapter.status = 202;
    adapter.json = {'success': false, 'data': null, 'message': 'private reply'};
    final result = await repo.retryTurn(42, 10);
    expect(result.isFailure, true);
    expect(result.failureOrNull.toString(), isNot(contains('private')));
    expect(adapter.requests, hasLength(1));
  });
  for (final status in [401, 500]) {
    test('processing retry $status is not automatically replayed', () async {
      adapter.status = status;
      adapter.json = {'code': 9999, 'message': 'private provider content'};
      final result = await repo.retryTurn(42, 10);
      expect(result.isFailure, true);
      expect((result.failureOrNull!.cause as SpeakingError).httpStatus, status);
      expect(result.failureOrNull.toString(), isNot(contains('private')));
      expect(logger.messages.join(), contains('status=$status code=9999'));
      expect(logger.messages.join(), isNot(contains('private')));
      expect(adapter.requests, hasLength(1));
    });
  }
  test('invalid processing retry identity never reaches transport', () async {
    expect((await repo.retryTurn(0, 10)).isFailure, true);
    expect((await repo.retryTurn(42, -1)).isFailure, true);
    expect(adapter.requests, isEmpty);
  });
  for (final key in ['code', 'errorCode']) {
    test('HTTP no-speech $key keeps safe symbolic recovery code', () async {
      adapter.status = 400;
      adapter.json = {
        key: 'SPEAKING_AUDIO_NO_SPEECH',
        'message': 'private text',
      };
      final result = await repo.retryTurn(42, 102);
      expect(result.isFailure, true);
      expect(
        (result.failureOrNull!.cause as SpeakingError).symbolicCode,
        'SPEAKING_AUDIO_NO_SPEECH',
      );
      expect(result.failureOrNull.toString(), isNot(contains('private')));
      expect(adapter.requests, hasLength(1));
    });
  }
  test(
    '200 EVALUATING with null scores and pending AI remains a report',
    () async {
      adapter.json = {
        'success': true,
        'data': {
          'sessionId': 42,
          'status': 'EVALUATING',
          'fluencyScore': null,
          'taskCompletionScore': null,
          'intonationScore': null,
          'xpEarned': null,
          'evaluation': null,
          'hintUsedCount': 5,
          'turns': [
            speakingTurnJson(id: 102, index: 2, speaker: 'STUDENT'),
            speakingTurnJson(
              id: 103,
              index: 3,
              status: 'PENDING',
              text: '',
              audio: 'PENDING',
            ),
          ],
        },
      };
      final session = (await repo.report(42)).dataOrNull!;
      expect(session.hasReport, true);
      expect(session.canSubmit, false);
      expect(session.xpEarned, isNull);
      expect(session.taskCompletionScore, isNull);
      expect(session.evaluation, isNull);
      expect(session.turns.last.status, SpeakingTurnStatus.pending);
    },
  );
  test(
    'text, hints, session retry and End follow distinct DTO contracts',
    () async {
      adapter.status = 202;
      adapter.json = {
        'success': true,
        'data': {'turnId': 203, 'status': 'PENDING', 'transcript': 'Hello'},
      };
      final input = await repo.submitText(42, 'frozen-text-key', ' Hello ');
      expect(input.dataOrNull!.turnId, 203);
      expect(adapter.requests.last.data, {'transcript': ' Hello '});
      expect(
        adapter.requests.last.headers['Idempotency-Key'],
        'frozen-text-key',
      );
      adapter.status = 200;
      adapter.json = {
        'success': true,
        'data': {
          'phrases': ['A room please.'],
        },
      };
      expect((await repo.hints(42, 'frozen-hints-key')).dataOrNull, [
        'A room please.',
      ]);
      expect(adapter.requests.last.data, isNull);
      expect(
        adapter.requests.last.headers['Idempotency-Key'],
        'frozen-hints-key',
      );
      adapter.status = 202;
      adapter.json = {'success': true, 'data': null};
      expect((await repo.retrySession(42)).isSuccess, true);
      expect(adapter.requests.last.path, '/api/v1/speaking-session/42/retry');
      adapter.json = {
        'success': true,
        'data': {'sessionId': 42, 'status': 'EVALUATING', 'turns': <Object>[]},
      };
      final report = await repo.end(42);
      expect(report.dataOrNull!.status, SpeakingSessionStatus.evaluating);
      expect(report.dataOrNull!.xpEarned, isNull);
      expect(
        adapter.requests.last.headers.containsKey('Idempotency-Key'),
        false,
      );
      adapter.json = {
        'success': true,
        'data': {'sessionId': 99, 'status': 'COMPLETED', 'turns': <Object>[]},
      };
      expect((await repo.end(42)).isFailure, true);
    },
  );
  test(
    'secondary mutation failures neither replay nor leak conversation',
    () async {
      adapter.status = 500;
      adapter.json = {'code': 9999, 'message': 'private conversation'};
      final results = [
        await repo.submitText(42, 'frozen-text-key', 'private transcript'),
        await repo.hints(42, 'frozen-hints-key'),
        await repo.end(42),
        await repo.retrySession(42),
      ];
      expect(results.every((r) => r.isFailure), true);
      expect(adapter.requests, hasLength(4));
      expect(logger.messages.join(), isNot(contains('private')));
    },
  );
  test(
    'upload builds new multipart with same key/file bytes on explicit retry',
    () async {
      final file = File('${root.path}/input.wav');
      final bytes = List.generate(256, (i) => i);
      await file.writeAsBytes(bytes);
      adapter.status = 202;
      adapter.json = {
        'success': true,
        'data': {'turnId': 102, 'status': 'PENDING', 'transcript': ''},
      };
      expect(
        (await repo.upload(42, 'same-input-key', file.path)).isSuccess,
        true,
      );
      expect(
        (await repo.upload(42, 'same-input-key', file.path)).isSuccess,
        true,
      );
      expect(adapter.requests, hasLength(2));
      final first = adapter.requests[0].data as FormData;
      final second = adapter.requests[1].data as FormData;
      expect(identical(first, second), false);
      for (final request in adapter.requests) {
        expect(request.headers['Idempotency-Key'], 'same-input-key');
        final part = (request.data as FormData).files.single;
        expect(part.key, 'file');
        expect(part.value.filename, 'recording.wav');
        expect(part.value.contentType.toString(), 'audio/wav');
      }
      expect(await file.readAsBytes(), bytes);
    },
  );
  for (final (status, code) in [
    (415, 5010),
    (409, 8106),
    (409, 8107),
    (404, 8108),
    (404, 8103),
  ]) {
    test(
      'binary error normalizes $status/$code without sensitive cause',
      () async {
        adapter.status = status;
        adapter.json = {'code': code, 'message': 'private conversation'};
        final result = await repo.prepareAudio(42, 10);
        expect(result.isFailure, true);
        final error = result.failureOrNull!.cause as SpeakingError;
        expect(error.code, code);
        expect(error.httpStatus, status);
        expect(result.failureOrNull.toString(), isNot(contains('private')));
        expect(adapter.requests, hasLength(1));
      },
    );
  }
  for (final (mime, extension) in [
    ('audio/webm', 'webm'),
    ('audio/ogg', 'ogg'),
    ('audio/mp4', 'm4a'),
  ]) {
    test('student output keeps updated contract MIME $mime', () async {
      adapter.raw = [1, 2, 3, 4];
      adapter.mime = mime;
      final result = await repo.prepareAudio(42, 102);
      expect(result.isSuccess, true);
      expect(result.dataOrNull!.path, endsWith('.$extension'));
      expect(await File(result.dataOrNull!.path).readAsBytes(), adapter.raw);
      await repo.releaseAudio(result.dataOrNull!);
    });
  }
  test(
    'raw media stays below presentation and only owned temp file is deleted',
    () async {
      adapter.raw = [73, 68, 51, 0, 1, 2, 3];
      adapter.mime = 'audio/mpeg';
      final media = (await repo.prepareAudio(42, 10)).dataOrNull!;
      expect(await File(media.path).readAsBytes(), adapter.raw);
      final foreign = File('${root.path}/other.mp3');
      await foreign.writeAsBytes([1]);
      await repo.releaseAudio(SpeakingMedia(foreign.path));
      expect(await foreign.exists(), true);
      await repo.releaseAudio(media);
      expect(await File(media.path).exists(), false);
      expect(adapter.requests.single.followRedirects, false);
    },
  );
  test(
    'cancel stream before HTTP headers cancels underlying request',
    () async {
      adapter.waitForCancel = true;
      final sub = repo.watch(42).listen((_) {});
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await sub.cancel();
      await adapter.cancelObserved.future.timeout(const Duration(seconds: 1));
    },
  );
  test(
    'account change during media preparation removes private output',
    () async {
      adapter.raw = [73, 68, 51, 0, 1];
      adapter.mime = 'audio/mpeg';
      prepareDirectory = () async {
        await tokens.clear();
        return root;
      };
      expect((await repo.prepareAudio(42, 10)).isFailure, true);
      expect(await root.list().toList(), isEmpty);
    },
  );
  test(
    'stream diagnostics log typed metadata without conversation or URLs',
    () async {
      adapter.mime = 'text/event-stream';
      adapter.raw = utf8.encode(
        'event: text-final\ndata: ${jsonEncode(speakingTurnJson(text: 'secret conversation'))}\n\n'
        'event: audio\ndata: {"turnId":103,"audioUrl":"https://media.test/secret"}\n\n'
        'event: done\ndata: {"sessionId":42,"turnId":103}\n\n',
      );
      final events = await repo.watch(42).toList();
      expect(events, hasLength(3));
      expect(events.every((event) => event.isSuccess), true);
      final diagnostic = logger.messages.join('\n');
      expect(
        diagnostic,
        contains('Speaking text-final sessionId=42 turnId=103'),
      );
      expect(diagnostic, contains('Speaking done sessionId=42 turnId=103'));
      expect(diagnostic, isNot(contains('secret')));
      expect(diagnostic, isNot(contains('https://')));
      expect(adapter.requests, hasLength(1));
    },
  );
  test(
    'malformed stream diagnostics retain only the fixed parser stage',
    () async {
      adapter.mime = 'text/event-stream';
      adapter.raw = utf8.encode(
        'event: session\ndata: {"sessionId":"secret token"}\n\n',
      );
      final result = await repo.watch(42).toList();
      expect(result.single.isFailure, true);
      expect(logger.messages.join('\n'), contains('problem=session'));
      expect(logger.messages.join('\n'), isNot(contains('secret')));
    },
  );
  test(
    'unexpected stream MIME never prints untrusted header content',
    () async {
      adapter.mime = 'application/secret';
      final result = await repo.watch(42).toList();
      expect(result.single.isFailure, true);
      expect(logger.messages.join('\n'), contains('eventStream=false'));
      expect(logger.messages.join('\n'), isNot(contains('secret')));
    },
  );
  test(
    'report diagnostics allow only symbolic processing error metadata',
    () async {
      adapter.json = {
        'success': true,
        'data': {
          'sessionId': 42,
          'status': 'ONGOING',
          'turns': [
            {
              ...speakingTurnJson(
                status: 'FAILED',
                text: 'private conversation',
              ),
              'errorCode': 'SPEAKING_TTS_UNAVAILABLE',
              'audioErrorCode': 'private provider response',
            },
          ],
        },
      };
      expect((await repo.report(42)).isSuccess, true);
      final diagnostic = logger.messages.join('\n');
      expect(diagnostic, contains('errorCode=SPEAKING_TTS_UNAVAILABLE'));
      expect(diagnostic, contains('audioErrorCode=UNKNOWN'));
      expect(diagnostic, isNot(contains('private')));
    },
  );
}

class _Logger implements AppLogger {
  final messages = <String>[];
  final warnings = <String>[];
  @override
  void debug(String message) => messages.add(message);
  @override
  void info(String message) => messages.add(message);
  @override
  void warning(String message) {
    messages.add(message);
    warnings.add(message);
  }

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      messages.add('$message $error $stackTrace');
}

class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  Object json = const <String, Object>{};
  int status = 200;
  List<int>? raw;
  String mime = 'application/json';
  bool waitForCancel = false;
  final cancelObserved = Completer<void>();
  final requestArrived = Completer<void>();
  Stream<Uint8List>? body;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? body,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (!requestArrived.isCompleted) requestArrived.complete();
    if (waitForCancel) {
      await cancelFuture;
      if (!cancelObserved.isCompleted) cancelObserved.complete();
    }
    // Consume multipart file streams as a real transport does (Windows file locks).
    await body?.drain<void>();
    if (this.body != null) {
      return ResponseBody(
        this.body!,
        status,
        headers: {
          'content-type': [mime],
        },
      );
    }
    return ResponseBody.fromBytes(
      raw ?? utf8.encode(jsonEncode(json)),
      status,
      headers: {
        'content-type': [mime],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
