import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/features/vocabulary/data/api/vocabulary_api.dart';
import 'package:nexlingo/features/vocabulary/data/data_sources/vocabulary_remote_data_source.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/vocabulary_repository_impl.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_review_failure.dart';
import '../../../helpers/fakes/fake_token_storage.dart';

void main() {
  late Dio dio;
  late VocabularyRepositoryImpl repository;
  late List<RequestOptions> requests;
  Object? response;
  DioExceptionType? failure;
  int? failureStatus;
  setUp(() {
    requests = [];
    response = {'success': true, 'data': <String, Object?>{}};
    failure = null;
    failureStatus = null;
    dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          if (failure != null) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: failure!,
                response: failureStatus == null
                    ? null
                    : Response<Object?>(
                        requestOptions: options,
                        statusCode: failureStatus,
                        data: response,
                      ),
              ),
            );
          } else {
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: response,
              ),
            );
          }
        },
      ),
    );
    final manager = TokenManager(FakeTokenStorage());
    final notifier = SessionExpirationNotifier();
    addTearDown(notifier.dispose);
    repository = VocabularyRepositoryImpl(
      remoteDataSource: ApiVocabularyRemoteDataSource(
        VocabularyApi(dio),
        tokenManager: manager,
        refreshCoordinator: TokenRefreshCoordinator(
          tokenManager: manager,
          sessionExpirationNotifier: notifier,
          refresh: (_) async => throw StateError('Unexpected refresh'),
        ),
      ),
    );
  });
  tearDown(() => dio.close());

  test(
    'ordered word types and attribution reach domain for detail and list',
    () async {
      final word = <String, dynamic>{
        'id': 4,
        'word': 'run',
        'partsOfSpeech': ['VERB', 'NOUN', 'UNKNOWN'],
        'attribution': {'partOfSpeech': 'EDITOR'},
      };
      response = {'success': true, 'data': word};
      final detail = (await repository.getWord(4)).dataOrNull!;
      expect(detail.partsOfSpeech, ['VERB', 'NOUN']);
      expect(detail.attribution['partOfSpeech'], 'EDITOR');
      response = {
        'success': true,
        'data': _page([word]),
      };
      final list = (await repository.getWords()).dataOrNull!;
      expect(list.items.single.partsOfSpeech, detail.partsOfSpeech);
      expect(list.items.single.attribution, detail.attribution);
    },
  );

  for (final code in ['VERB', 'PHRASAL_VERB', 'MODAL_VERB']) {
    test('filter sends exact singular partOfSpeech=$code', () async {
      response = {'success': true, 'data': _page([])};
      await repository.getWords(partOfSpeech: code);
      expect(requests.single.queryParameters['partOfSpeech'], code);
      expect(
        requests.single.queryParameters.containsKey('partsOfSpeech'),
        false,
      );
      expect(requests, hasLength(1));
    });
  }

  test(
    '404/8005 maps missing progress without inventing an initialization write',
    () async {
      failure = DioExceptionType.badResponse;
      failureStatus = 404;
      response = {'code': 8005, 'message': 'Missing vocabulary progress'};
      final result = await repository.submitReview(
        vocabularyId: 4,
        rating: ReviewRating.good,
        attemptId: _attempt,
        durationSeconds: 6,
      );
      expect(
        result.failureOrNull!.cause,
        VocabularyReviewFailure.progressMissing,
      );
      expect(requests, hasLength(1));
      expect((requests.single.data as Map<String, dynamic>)['vocabularyId'], 4);
    },
  );

  for (final rating in ReviewRating.values) {
    test(
      'review JSON sends ${rating.backendValue} and preserves schedule/status',
      () async {
        response = {
          'success': true,
          'data': {
            'vocabularyId': 4,
            'previousStatus': 'MASTERED',
            'newStatus': 'LEARNING',
            'nextReviewAt': '2030-06-01T10:00:00Z',
            'intervalDays': 17,
            'xpEarned': 0,
          },
        };
        final result = await repository.submitReview(
          vocabularyId: 4,
          rating: rating,
          attemptId: _attempt,
          durationSeconds: 6,
        );
        expect(requests.single.data, {
          'vocabularyId': 4,
          'rating': rating.backendValue,
          'attemptId': _attempt,
          'durationSeconds': 6,
        });
        expect(result.dataOrNull!.newStatus, VocabularyStatus.learning);
        expect(result.dataOrNull!.nextReviewAt, DateTime.utc(2030, 6, 1, 10));
        expect(result.dataOrNull!.intervalDays, 17);
      },
    );
  }

  test('summary is a single server read of all six counts', () async {
    response = {
      'success': true,
      'data': {
        'total': 100,
        'newCount': 10,
        'learningCount': 20,
        'reviewingCount': 30,
        'masteredCount': 40,
        'dueTodayCount': 7,
      },
    };
    final summary = (await repository.getSummary()).dataOrNull!;
    expect(
      [
        summary.total,
        summary.newCount,
        summary.learningCount,
        summary.reviewingCount,
        summary.masteredCount,
        summary.dueTodayCount,
      ],
      [100, 10, 20, 30, 40, 7],
    );
    expect(requests.single.path, '/api/v1/gamification/vocabulary-summary');
  });

  for (final status in VocabularyStatus.values.where(
    (v) => v != VocabularyStatus.unknown,
  )) {
    test(
      'progress sends ${status.backendValue} and dueOnly to server',
      () async {
        response = {'success': true, 'data': _page([])};
        await repository.getProgress(status: status, dueOnly: true);
        expect(
          requests.single.path,
          '/api/v1/gamification/vocabulary-progress',
        );
        expect(requests.single.queryParameters, {
          'page': 0,
          'size': 20,
          'status': status.backendValue,
          'dueOnly': true,
        });
      },
    );
  }

  test('absent userProgress stays absent, not NEW', () async {
    response = {
      'success': true,
      'data': {'id': 4, 'word': 'tea'},
    };
    expect((await repository.getWord(4)).dataOrNull!.progress, isNull);
  });

  test(
    'inconsistent nonzero due queue is an error, never caught-up success',
    () async {
      response = {
        'success': true,
        'data': {
          'dueCount': 5,
          'items': <Object>[],
          'page': 0,
          'size': 20,
          'totalPages': 1,
          'totalElements': 5,
        },
      };
      expect(
        (await repository.getDueReviews()).failureOrNull!.code,
        AppErrorCode.parsing,
      );
    },
  );

  test(
    'word page maps typed context and preserves unknown status without inventing NEW',
    () async {
      response = {
        'success': true,
        'data': _page([
          {
            'id': 8,
            'word': ' run ',
            'topic': {'id': 2, 'nameEn': 'Sport'},
            'cefrLevel': 'A2',
            'userProgress': {'status': 'FUTURE_STATUS'},
            'exampleSentences': [
              {'sentence': 'I run.', 'translationVi': 'Toi chay.'},
            ],
            'collocations': [
              {'phrase': 'run fast'},
            ],
            'dialogue': [
              {'speaker': 'A', 'text': 'Run!'},
            ],
          },
        ]),
      };
      final result = await repository.getWords(
        topicId: 2,
        cefrLevel: CefrLevel.a2,
        wordSearch: 'run',
      );
      expect(result.isSuccess, isTrue);
      final word = result.dataOrNull!.items.single;
      expect(word.word, 'run');
      expect(word.topicId, 2);
      expect(word.progress!.status, VocabularyStatus.unknown);
      expect(word.imageUrl, isNull);
      expect(word.audioUsUrl, isNull);
      expect(word.exampleSentences.single.sentence, 'I run.');
      expect(word.collocations.single.phrase, 'run fast');
      expect(word.dialogue.single.text, 'Run!');
      expect(requests.single.path, '/api/v1/vocabulary');
      expect(requests.single.queryParameters, {
        'page': 0,
        'size': 20,
        'topicId': 2,
        'cefrLevel': 'A2',
        'wordSearch': 'run',
      });
    },
  );
  test(
    'topic query requests only active topics and accepts missing counters',
    () async {
      response = {
        'success': true,
        'data': _page([
          {'id': 1, 'nameEn': 'Food'},
        ]),
      };
      final result = await repository.getTopics(nameSearch: 'Food');
      expect(result.dataOrNull!.items.single.masteredCount, isNull);
      expect(requests.single.path, '/api/v1/topic');
      expect(requests.single.queryParameters['isActive'], isTrue);
    },
  );
  test(
    'due queue maps flattened item with separate pagination contract',
    () async {
      response = {
        'success': true,
        'data': {
          'items': [
            {
              'vocabularyId': 4,
              'word': 'tea',
              'partsOfSpeech': ['NOUN', 'VERB'],
              'attribution': {'partOfSpeech': 'EDITOR'},
              'progressId': 9,
              'status': 'REVIEWING',
              'nextReviewAt': '2026-09-11T10:00:00Z',
            },
          ],
          'dueCount': 5,
          'page': 0,
          'size': 20,
          'totalElements': 1,
          'totalPages': 1,
        },
      };
      final result = await repository.getDueReviews();
      expect(result.dataOrNull!.dueCount, 5);
      expect(result.dataOrNull!.items.single.id, 4);
      expect(result.dataOrNull!.items.single.partsOfSpeech, ['NOUN', 'VERB']);
      expect(
        result.dataOrNull!.items.single.attribution['partOfSpeech'],
        'EDITOR',
      );
      expect(
        result.dataOrNull!.items.single.progress!.status,
        VocabularyStatus.reviewing,
      );
      expect(
        requests.single.path,
        '/api/v1/gamification/vocabulary-reviews/due',
      );
    },
  );
  test(
    'review serializes FAIR and immutable attempt payload; awards come from receipt',
    () async {
      response = {
        'success': true,
        'data': {
          'vocabularyId': 4,
          'newStatus': 'REVIEWING',
          'xpEarned': 7,
          'totalXp': 113,
          'currentStreak': 2,
        },
      };
      final result = await repository.submitReview(
        vocabularyId: 4,
        rating: ReviewRating.fair,
        attemptId: _attempt,
        durationSeconds: 3,
      );
      expect(requests.single.method, 'POST');
      expect(
        requests.single.path,
        '/api/v1/gamification/vocabulary-reviews/submit',
      );
      expect(requests.single.data, {
        'vocabularyId': 4,
        'rating': 'FAIR',
        'attemptId': _attempt,
        'durationSeconds': 3,
      });
      expect(result.dataOrNull!.xpEarned, 7);
      expect(result.dataOrNull!.totalXp, 113);
    },
  );
  test(
    'game serializes exact backend type without automatic retry flags',
    () async {
      response = {
        'success': true,
        'data': {'xpEarned': 0, 'levelUp': false},
      };
      final result = await repository.submitGame(
        vocabularyId: 4,
        gameType: MiniGameType.fillContext,
        isCorrect: false,
        attemptId: _attempt,
        durationSeconds: 5,
      );
      expect(requests.single.path, '/api/v1/vocabularies/minigames/submit');
      expect(requests.single.data, {
        'vocabularyId': 4,
        'gameType': 'FILL_CONTEXT',
        'isCorrect': false,
        'attemptId': _attempt,
        'durationSeconds': 5,
      });
      expect(requests.single.extra, isEmpty);
      expect(result.dataOrNull!.xpEarned, 0);
      expect(result.dataOrNull!.levelUp, isFalse);
    },
  );
  test('malformed UUID is rejected before any network request', () async {
    final result = await repository.submitReview(
      vocabularyId: 4,
      rating: ReviewRating.good,
      attemptId: 'not-an-id',
      durationSeconds: 1,
    );
    expect(result.failureOrNull!.code, AppErrorCode.validation);
    expect(requests, isEmpty);
  });
  test('null summary metrics stay null, not fake zero', () async {
    final result = await repository.getSummary();
    expect(result.dataOrNull!.total, isNull);
    expect(result.dataOrNull!.dueTodayCount, isNull);
  });
  test('success false is a server failure even on HTTP 200', () async {
    response = {'success': false, 'data': null};
    expect(
      (await repository.getSummary()).failureOrNull!.code,
      AppErrorCode.server,
    );
  });
  test(
    'fractional identity is parsing failure instead of truncated ID',
    () async {
      response = {
        'success': true,
        'data': {'id': 4.5, 'word': 'tea'},
      };
      expect(
        (await repository.getWord(4)).failureOrNull!.code,
        AppErrorCode.parsing,
      );
    },
  );
  test(
    'missing word identity and mismatched word identity are rejected',
    () async {
      for (final id in [null, 5]) {
        response = {
          'success': true,
          'data': {'id': id, 'word': 'tea'},
        };
        expect(
          (await repository.getWord(4)).failureOrNull!.code,
          AppErrorCode.parsing,
        );
      }
    },
  );
  test(
    'connection failure returns AppFailure without a hidden retry',
    () async {
      failure = DioExceptionType.connectionError;
      expect(
        (await repository.getSummary()).failureOrNull!.code,
        AppErrorCode.networkUnavailable,
      );
      expect(requests, hasLength(1));
    },
  );
  test(
    'invalid page metadata is not treated as an empty completed list',
    () async {
      response = {
        'success': true,
        'data': {'content': <Object>[], 'currentPage': 0, 'pageSize': 20},
      };
      expect(
        (await repository.getWords()).failureOrNull!.code,
        AppErrorCode.parsing,
      );
    },
  );
}

const _attempt = 'ba043b8c-40e1-4b87-9f52-a116b42bb15e';
Map<String, Object?> _page(List<Object> content) => {
  'content': content,
  'currentPage': 0,
  'pageSize': 20,
  'totalPages': 1,
  'totalElements': content.length,
};
