import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/skill_practice/data/skill_exercise_api.dart';
import 'package:nexlingo/features/skill_practice/data/skill_exercise_repository_impl.dart';
import 'package:nexlingo/features/skill_practice/domain/skill_exercise.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/minigame_repository.dart';

import '../../helpers/fakes/fake_token_storage.dart';
import 'fixtures.dart';

class _Assignments extends Mock implements MinigameRepository {}

class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  Map<String, dynamic> payload = {'success': true, 'data': exerciseJson()};
  int status = 200;
  Completer<void>? delay;
  Map<String, dynamic> Function(RequestOptions)? response;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    requests.add(options);
    await delay?.future;
    return ResponseBody.fromString(
      jsonEncode(response?.call(options) ?? payload),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Adapter adapter;
  late TokenManager tokens;
  late SkillExerciseRepositoryImpl repo;
  late _Assignments assignments;
  setUp(() {
    adapter = _Adapter();
    assignments = _Assignments();
    tokens = TokenManager(FakeTokenStorage());
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    final refresh = TokenRefreshCoordinator(
      tokenManager: tokens,
      sessionExpirationNotifier: SessionExpirationNotifier(),
      refresh: (_) async =>
          const TokenPair(accessToken: 'new', refreshToken: 'refresh'),
    );
    repo = SkillExerciseRepositoryImpl(
      SkillExerciseApi(dio),
      tokens,
      assignments,
      refresh,
    );
    addTearDown(() => dio.close(force: true));
  });
  test(
    'start uses POST without body; submit sends exact whole batch and no synthetic keys',
    () async {
      expect((await repo.start(12)).isSuccess, isTrue);
      expect(
        adapter.requests.single.path,
        '/api/v1/skill-exercises/12/attempts',
      );
      expect(adapter.requests.single.data, isNull);
      adapter.payload = {'success': true, 'data': resultJson()};
      await repo.submit(
        ExerciseSubmission(501, {101: 'B', 102: 'FALSE'}, listenCount: 2),
      );
      final request = adapter.requests.last;
      expect(request.method, 'POST');
      expect(request.path, '/api/v1/skill-exercises/attempts/501/submit');
      expect(request.data, {
        'answers': [
          {'itemId': 101, 'answer': 'B'},
          {'itemId': 102, 'answer': 'FALSE'},
        ],
        'listenCount': 2,
      });
    },
  );
  test(
    'catalog request pagination is zero based and all documented filters pass through',
    () async {
      adapter.payload = {
        'success': true,
        'data': {'currentPage': 1, 'totalPages': 3, 'content': <Object?>[]},
      };
      final result = await repo.catalog(
        ExerciseSkill.grammar,
        cefr: 'A2',
        topicId: 3,
        grammarPointId: 7,
        page: 1,
      );
      expect(result.dataOrNull!.page, 1);
      expect(adapter.requests.single.queryParameters, {
        'skill': 'GRAMMAR',
        'cefr': 'A2',
        'topicId': 3,
        'grammarPointId': 7,
        'page': 1,
        'size': 20,
      });
    },
  );
  for (final status in [200, 409]) {
    for (final code in [9201, 9202, 9205, 9208, 4001]) {
      test('reads business code $code from HTTP $status', () async {
        adapter.status = status;
        adapter.payload = {
          'success': false,
          'code': code,
          'message': 'Business error',
        };
        final response = await repo.start(12);
        expect((response.failureOrNull!.cause! as ExerciseFailure).code, code);
      });
    }
  }
  test('responses from an old account are never accepted', () async {
    adapter.delay = Completer();
    final response = repo.start(12);
    await Future<void>.delayed(Duration.zero);
    await tokens.clear();
    adapter.delay!.complete();
    expect((await response).isFailure, isTrue);
  });
  test('result identity must match submitted attempt', () async {
    adapter.payload = {'success': true, 'data': resultJson(attemptId: 999)};
    expect(
      (await repo.submit(ExerciseSubmission(501, {101: 'B'}))).isFailure,
      isTrue,
    );
  });
  test('current lookup uses the backend current exercise id', () async {
    adapter.payload = {
      'success': true,
      'data': {'currentExerciseId': 14},
    };
    expect((await repo.currentExerciseId(12)).dataOrNull, 14);
    expect(adapter.requests.single.path, '/api/v1/skill-exercises/12/current');
  });
  test(
    'first assignment result scans zero-based pages and ignores pre-assignment results',
    () async {
      when(() => assignments.assignments(page: 0)).thenAnswer(
        (_) async => Result.success(
          VocabPage<WordAssignment>(
            page: 0,
            totalPages: 1,
            totalElements: 1,
            items: [
              WordAssignment(
                id: 3,
                courseId: 1,
                title: 'Reading',
                moduleType: 'READING',
                refId: 12,
                createdAt: DateTime(2026, 10, 20),
              ),
            ],
          ),
        ),
      );
      Map<String, Object?> entry(int id, String date) => {
        'attemptId': id,
        'exerciseId': 12,
        'skill': 'READING',
        'title': 'Reading',
        'cefrLevel': 'A2',
        'score': 50,
        'submittedAt': date,
      };
      adapter.response = (request) => {
        'success': true,
        'data': request.path.endsWith('/attempts')
            ? {
                'currentPage': request.queryParameters['page'],
                'totalPages': 2,
                'content': request.queryParameters['page'] == 0
                    ? [entry(600, '2026-10-22T10:00:00')]
                    : [
                        entry(501, '2026-10-21T10:00:00'),
                        entry(400, '2026-10-19T10:00:00'),
                      ],
              }
            : resultJson(),
      };
      final response = await repo.firstAssignmentResult(
        const ExerciseAssignment(1, 3),
        12,
      );
      expect(response.dataOrNull!.attemptId, 501);
      expect(adapter.requests.take(2).map((r) => r.queryParameters['page']), [
        0,
        1,
      ]);
      expect(
        adapter.requests.last.path,
        '/api/v1/skill-exercises/attempts/501',
      );
    },
  );
}
