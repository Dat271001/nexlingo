import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/cache_policy.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/features/vocabulary/data/api/review_api.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/review_repository_impl.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/review_session.dart';
import '../../../helpers/fakes/fake_token_storage.dart';
import '../review_v2_fixtures.dart';

void main() {
  late _Adapter adapter;
  late ReviewRepositoryImpl repo;
  late SwrCache cache;
  late TokenManager tokens;
  setUp(() async {
    adapter = _Adapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    addTearDown(dio.close);
    tokens = TokenManager(FakeTokenStorage());
    cache = SwrCache();
    await cache.activateAccount('learner');
    await tokens.writeTokenPair(
      const TokenPair(accessToken: 'test', refreshToken: 'test-refresh'),
    );
    final notifier = SessionExpirationNotifier();
    addTearDown(notifier.dispose);
    repo = ReviewRepositoryImpl(
      ReviewApi(dio),
      tokens,
      TokenRefreshCoordinator(
        tokenManager: tokens,
        sessionExpirationNotifier: notifier,
        refresh: (_) async =>
            const TokenPair(accessToken: 'new', refreshToken: 'new-refresh'),
      ),
      cache: cache,
    );
  });
  test('all seven operations use exact transport paths and envelope', () async {
    adapter.data = reviewSessionJson();
    expect((await repo.start()).isSuccess, isTrue);
    expect(adapter.requests.last.data, <String, Object?>{});
    await repo.start(words: 12, topicId: 3);
    expect(adapter.requests.last.data, {'words': 12, 'topicId': 3});
    expect(adapter.requests.last.method, 'POST');
    await repo.session(41);
    expect(adapter.requests.last.method, 'GET');
    expect(adapter.requests.last.path, endsWith('/sessions/41'));
    adapter.data = {
      'position': 1,
      'hint': {
        'removedKeys': ['B'],
      },
    };
    expect((await repo.hint(41, 1)).dataOrNull!.removedKeys, ['B']);
    expect(
      adapter.requests.last.path,
      endsWith('/sessions/41/exercises/1/hint'),
    );
    adapter.data = reviewAnswerJson();
    await repo.answer(
      41,
      1,
      const ReviewSubmission(answer: ' A ', responseMs: 10),
    );
    expect(adapter.requests.last.data, {'answer': ' A ', 'responseMs': 10});
    expect(adapter.requests.last.path, endsWith('/sessions/41/exercises/1'));
    await repo.answer(
      41,
      1,
      const ReviewSubmission(pairs: [ReviewPair(5, 'B')], responseMs: 9000),
    );
    expect(adapter.requests.last.data, {
      'pairs': [
        {'vocabularyId': 5, 'key': 'B'},
      ],
      'responseMs': 9000,
    });
    adapter.data = reviewSummaryJson();
    expect((await repo.complete(41)).dataOrNull!.sessionId, 41);
    expect(adapter.requests.last.path, endsWith('/sessions/41/complete'));
    adapter.data = {...reviewSessionJson(), 'mode': 'KNOWN_CHECK'};
    expect((await repo.known(5)).dataOrNull!.mode, ReviewMode.knownCheck);
    expect(adapter.requests.last.path, endsWith('/known/5'));
    adapter.data = reviewHistoryJson();
    expect((await repo.history(5)).dataOrNull!.word, 'harvest');
    expect(adapter.requests.last.method, 'GET');
    expect(adapter.requests.last.path, endsWith('/words/5/history'));
    expect(
      adapter.requests.every(
        (r) => r.path.startsWith('/api/v1/gamification/vocabulary-reviews/'),
      ),
      isTrue,
    );
    expect(
      adapter.requests.any((r) => r.uri.path.contains('/api/v1/api/v1')),
      isFalse,
    );
  });
  for (var i = 0; i < ReviewProblem.values.length; i++) {
    test('business error ${9600 + i} remains typed', () async {
      adapter.errorCode = 9600 + i;
      adapter.status = 409;
      expect(
        (await repo.start()).failureOrNull!.cause,
        ReviewProblem.values[i],
      );
      expect(adapter.requests.length, 1);
    });
  }
  test('invalid constraints and response correlation fail safely', () async {
    expect((await repo.start(words: 21)).isFailure, isTrue);
    expect(adapter.requests, isEmpty);
    expect(
      (await repo.answer(
        41,
        1,
        const ReviewSubmission(
          answer: 'a',
          pairs: [ReviewPair(1, 'A')],
          responseMs: 1,
        ),
      )).isFailure,
      isTrue,
    );
    expect(
      (await repo.answer(
        41,
        1,
        const ReviewSubmission(answer: 'a', responseMs: -1),
      )).isFailure,
      isTrue,
    );
    expect(adapter.requests, isEmpty);
    adapter.data = {...reviewSessionJson(), 'id': 42};
    expect((await repo.session(41)).isFailure, isTrue);
    adapter.data = {'position': 2, 'hint': <String, Object?>{}};
    expect((await repo.hint(41, 1)).isFailure, isTrue);
    adapter.data = {...reviewAnswerJson(), 'position': 2};
    expect(
      (await repo.answer(
        41,
        1,
        const ReviewSubmission(answer: 'A', responseMs: 1),
      )).isFailure,
      isTrue,
    );
  });
  test(
    'confirmed word results invalidate affected caches without adding XP',
    () async {
      final keys = [
        CacheKeys.stats,
        CacheKeys.summary,
        CacheKeys.word(5),
        CacheKeys.word(6),
        CacheKeys.profile,
      ];
      for (final key in keys) {
        await cache.put(key, 100);
      }
      adapter.data = reviewAnswerJson();
      await repo.answer(
        41,
        1,
        const ReviewSubmission(answer: 'A', responseMs: 10),
      );
      expect(
        cache.get<int>(CacheKeys.stats, CachePolicies.metrics)!.invalidated,
        isTrue,
      );
      expect(cache.get<int>(CacheKeys.stats, CachePolicies.metrics)!.data, 100);
      expect(
        cache.get<int>(CacheKeys.summary, CachePolicies.metrics)!.invalidated,
        isFalse,
      );
      adapter.data = {
        ...reviewAnswerJson(),
        'wordResults': [
          {
            'vocabularyId': 5,
            'word': 'harvest',
            'statusBefore': 'LEARNING',
            'statusAfter': 'REVIEWING',
          },
        ],
      };
      await repo.answer(
        41,
        1,
        const ReviewSubmission(answer: 'A', responseMs: 10),
      );
      expect(
        cache.get<int>(CacheKeys.summary, CachePolicies.metrics)!.invalidated,
        isTrue,
      );
      expect(
        cache
            .get<int>(CacheKeys.word(5), CachePolicies.vocabulary)!
            .invalidated,
        isTrue,
      );
      expect(
        cache
            .get<int>(CacheKeys.word(6), CachePolicies.vocabulary)!
            .invalidated,
        isFalse,
      );
      expect(
        cache.get<int>(CacheKeys.profile, CachePolicies.profile)!.invalidated,
        isFalse,
      );
    },
  );
  test('failed answers do not invalidate; recovered grades do', () async {
    await cache.put(CacheKeys.summary, 100);
    adapter.errorCode = 9605;
    adapter.status = 400;
    await repo.answer(
      41,
      1,
      const ReviewSubmission(answer: 'A', responseMs: 10),
    );
    expect(
      cache.get<int>(CacheKeys.summary, CachePolicies.metrics)!.invalidated,
      isFalse,
    );
    adapter.errorCode = null;
    adapter.status = 200;
    adapter.data = reviewSessionJson(
      exercises: [reviewExerciseJson('TYPE_FROM_MEANING', answered: true)],
    );
    await repo.session(41);
    expect(
      cache.get<int>(CacheKeys.summary, CachePolicies.metrics)!.invalidated,
      isTrue,
    );
  });
  test(
    'unauthorized mutation refreshes credentials without replaying POST',
    () async {
      adapter.status = 401;
      adapter.data = reviewAnswerJson();
      final result = await repo.answer(
        41,
        1,
        const ReviewSubmission(answer: 'A', responseMs: 10),
      );
      expect(result.isFailure, isTrue);
      expect(adapter.requests.length, 1);
      expect(tokens.accessToken, 'new');
    },
  );
}

class _Adapter implements HttpClientAdapter {
  Object? data;
  int status = 200;
  int? errorCode;
  final requests = <RequestOptions>[];
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(
        errorCode == null
            ? {'success': true, 'data': data}
            : {'code': errorCode, 'message': 'private technical message'},
      ),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
