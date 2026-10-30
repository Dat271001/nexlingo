import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/features/vocabulary/data/api/minigame_api.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/minigame_repository_impl.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_round.dart';
import '../../../helpers/fakes/fake_token_storage.dart';
import '../round_fixtures.dart';

void main() {
  late _Adapter adapter;
  late MinigameRepositoryImpl repo;
  late TokenManager tokens;
  var refreshes = 0;
  setUp(() async {
    adapter = _Adapter();
    refreshes = 0;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    addTearDown(dio.close);
    tokens = TokenManager(FakeTokenStorage());
    await tokens.writeTokenPair(
      const TokenPair(accessToken: 'test', refreshToken: 'test-refresh'),
    );
    final notifier = SessionExpirationNotifier();
    addTearDown(notifier.dispose);
    repo = MinigameRepositoryImpl(
      MinigameApi(dio),
      tokens,
      TokenRefreshCoordinator(
        tokenManager: tokens,
        sessionExpirationNotifier: notifier,
        refresh: (_) async {
          refreshes++;
          return const TokenPair(
            accessToken: 'new',
            refreshToken: 'new-refresh',
          );
        },
      ),
    );
  });
  test('start and complete use new word round endpoints', () async {
    adapter.data = roundJson();
    expect((await repo.start(3)).isSuccess, isTrue);
    expect(
      adapter.requests.single.path,
      '/api/v1/vocabularies/minigames/rounds',
    );
    expect(adapter.requests.single.data, {'vocabularyId': 3});
    adapter.data = roundJson(completed: true);
    expect((await repo.complete(41)).isSuccess, isTrue);
    expect(
      adapter.requests.last.path,
      '/api/v1/vocabularies/minigames/rounds/41/complete',
    );
    expect(adapter.requests.last.data, isNull);
  });
  test(
    'answer sends raw answer and UUID, never local grade or duration',
    () async {
      adapter.data = {
        'answered': questionJson(1, answered: true),
        'speedBonus': true,
        'totalXp': 15,
        'currentStreak': 1,
        'nextQuestion': questionJson(2),
      };
      const answer = FrozenRoundAnswer(
        roundId: 41,
        questionId: 161,
        answer: 'B',
        attemptId: '12345678-1234-4123-8123-123456789abc',
      );
      expect((await repo.answer(answer)).isSuccess, isTrue);
      expect(adapter.requests.single.data, {
        'answer': 'B',
        'attemptId': answer.attemptId,
      });
      expect(
        adapter.requests.single.path,
        endsWith('/41/questions/161/answer'),
      );
    },
  );
  test('history filters and zero-based pagination map correctly', () async {
    adapter.data = {
      'currentPage': 1,
      'pageSize': 20,
      'totalPages': 3,
      'totalElements': 41,
      'content': [roundJson()],
    };
    final r = await repo.history(topicId: 1, vocabularyId: 3, page: 1);
    expect(r.dataOrNull!.page, 1);
    expect(r.dataOrNull!.hasMore, isTrue);
    expect(adapter.requests.single.queryParameters, {
      'topicId': 1,
      'vocabularyId': 3,
      'page': 1,
      'size': 20,
    });
  });
  test(
    'vocabulary submission sends an empty body without a round ID',
    () async {
      adapter.data = {'id': 7, 'assignmentId': 6, 'status': 'SUBMITTED'};
      expect((await repo.submitAssignment(3, 6)).isSuccess, isTrue);
      expect(
        adapter.requests.single.path,
        '/api/v1/student/courses/3/assignments/6/submit',
      );
      expect(adapter.requests.single.data, isEmpty);
    },
  );
  test(
    'speaking and pronunciation submission includes backend resultRefId',
    () async {
      adapter.data = {
        'id': 7,
        'assignmentId': 6,
        'resultRefId': 41,
        'status': 'SUBMITTED',
      };
      expect((await repo.submitAssignment(3, 6, 41)).isSuccess, isTrue);
      expect(
        adapter.requests.single.path,
        '/api/v1/student/courses/3/assignments/6/submit',
      );
      expect(adapter.requests.single.data, {'resultRefId': 41});
    },
  );
  test(
    'business error retains typed missing word IDs without Dio leakage',
    () async {
      adapter.status = 409;
      adapter.error = {
        'code': 9014,
        'data': {
          'missingVocabularyIds': [2, 4],
        },
      };
      final r = await repo.submitAssignment(3, 6, 41);
      final details = r.failureOrNull!.cause as RoundFailureDetails;
      expect(details.code, 9014);
      expect(details.missingVocabularyIds, [2, 4]);
    },
  );
  test('401 recovers credentials without replaying POST', () async {
    adapter.status = 401;
    adapter.error = {'message': 'Expired'};
    expect((await repo.start(3)).isFailure, isTrue);
    expect(refreshes, 1);
    expect(adapter.requests.length, 1);
    expect(tokens.accessToken, 'new');
  });
  test('unknown question and mismatched identity fail closed', () async {
    adapter.data = {...roundJson(), 'vocabularyId': 99};
    expect((await repo.start(3)).isFailure, isTrue);
    adapter.data = {
      ...roundJson(),
      'currentQuestion': {...questionJson(1), 'gameType': 'OTHER'},
    };
    expect((await repo.start(3)).isFailure, isTrue);
  });
  test('invalid empty or overlong answer never reaches transport', () async {
    for (final value in ['', ' ' * 3, 'a' * 256]) {
      expect(
        (await repo.answer(
          FrozenRoundAnswer(
            roundId: 41,
            questionId: 161,
            answer: value,
            attemptId: 'a',
          ),
        )).isFailure,
        isTrue,
      );
    }
    expect(adapter.requests, isEmpty);
  });
}

class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  Object? data, error;
  int status = 200;
  @override
  void close({bool force = false}) {}
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(status == 200 ? {'success': true, 'data': data} : error),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}
