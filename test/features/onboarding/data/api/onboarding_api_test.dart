import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/onboarding/data/api/onboarding_api.dart';
import 'package:nexlingo/features/onboarding/data/data_sources/onboarding_remote_data_source.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_repository_impl.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';

import '../../../../helpers/network/fake_dio_adapter.dart';

void main() {
  group('OnboardingApi', () {
    test(
      'roadmap progress GET preserves contract values and typed statuses',
      () async {
        final fixture = _ApiFixture.response({
          'success': true,
          'data': {
            'roadmapVersion': 2,
            'cefrLevel': 'A2',
            'totalWeeks': 6,
            'completedWeeks': 1,
            'currentWeek': 2,
            'totalModules': 8,
            'completedModules': 2,
            'percentCompleted': 35.5,
            'nextSuggestedModule': 'opaque-value',
            'milestones': [
              {
                'weekNumber': 2,
                'title': 'Week title',
                'description': 'Description',
                'modules': [
                  for (final status in [
                    'COMPLETED',
                    'IN_PROGRESS',
                    'AVAILABLE',
                    'LOCKED',
                    'FUTURE_STATUS',
                  ])
                    {
                      'type': 'VOCABULARY',
                      'title': 'Daily routines',
                      'topicId': 9,
                      'itemCount': 15,
                      'cefrLevel': 'A2',
                      'moduleKey': 'vocab-9',
                      'contentItemIds': [42],
                      'contentVersion': 'v1',
                      'status': status,
                      'doneCount': 2,
                      'totalCount': 15,
                      'progressPercent': 64.0,
                    },
                  {
                    'type': 'NEW_TYPE',
                    'status': 'AVAILABLE',
                    'isAccessible': true,
                  },
                  {'type': 'PRONUNCIATION', 'status': 'AVAILABLE'},
                  {'type': 'SPEAKING', 'status': 'AVAILABLE'},
                ],
              },
            ],
          },
        });
        final repository = OnboardingRepositoryImpl(
          remoteDataSource: ApiOnboardingRemoteDataSource(fixture.api),
        );
        final data = (await repository.getRoadmapProgress()).dataOrNull!;
        expect(fixture.singleRequest.method, 'GET');
        expect(
          fixture.singleRequest.path,
          '/api/v1/onboarding/roadmap/progress',
        );
        expect(data.roadmapVersion, 2);
        expect(data.cefrLevel, 'A2');
        expect(data.percentCompleted, 35.5);
        expect(data.nextSuggestedModule, 'opaque-value');
        expect(data.currentWeek, 2);
        expect(data.totalWeeks, 6);
        expect(data.completedWeeks, 1);
        expect(data.totalModules, 8);
        expect(data.completedModules, 2);
        final modules = data.milestones.single.modules;
        expect(
          modules.take(5).map((m) => m.status),
          RoadmapModuleStatus.values,
        );
        expect(modules.first.topicId, 9);
        expect(modules.first.contentItemIds, [42]);
        expect(modules.first.contentVersion, 'v1');
        expect(modules.first.moduleKey, 'vocab-9');
        expect(modules.first.doneCount, 2);
        expect(modules.first.totalCount, 15);
        expect(modules.first.progressPercent, 64);
        expect(modules[5].kind.code, 'NEW_TYPE');
        expect(modules[5].kind.supported, isFalse);
        expect(modules[5].isAccessible, isTrue);
        expect(modules[5].itemCount, isNull);
        expect(modules[6].kind, RoadmapModuleKind.pronunciation);
        expect(modules[7].kind, RoadmapModuleKind.speaking);
        expect(() => data.milestones.clear(), throwsUnsupportedError);
        expect(() => modules.clear(), throwsUnsupportedError);
      },
    );

    test(
      'roadmap progress missing data fails; empty milestones stay empty',
      () async {
        for (final data in [
          null,
          <String, Object?>{},
          {'percentCompleted': 150.0},
        ]) {
          final fixture = _ApiFixture.response({'success': true, 'data': data});
          final repository = OnboardingRepositoryImpl(
            remoteDataSource: ApiOnboardingRemoteDataSource(fixture.api),
          );
          final result = await repository.getRoadmapProgress();
          if (data == null) {
            expect(result.isFailure, isTrue);
          } else {
            expect(result.dataOrNull!.milestones, isEmpty);
            expect(
              result.dataOrNull!.percentCompleted,
              data['percentCompleted'],
            );
          }
        }
      },
    );

    test('roadmap GET maps only real summary fields', () async {
      final fixture = _ApiFixture.response({
        'success': true,
        'data': {
          'cefrLevel': 'B2',
          'totalWeeks': 12,
          'milestones': <Object?>[],
        },
      });
      final repository = OnboardingRepositoryImpl(
        remoteDataSource: ApiOnboardingRemoteDataSource(fixture.api),
      );
      final result = await repository.getRoadmap();
      expect(result.dataOrNull?.cefrLevel, 'B2');
      expect(result.dataOrNull?.totalWeeks, 12);
      expect(fixture.singleRequest.method, 'GET');
      expect(fixture.singleRequest.path, '/api/v1/onboarding/roadmap');
    });
    for (final success in [true, false]) {
      test(
        'roadmap retry uses verified POST and checks envelope success=$success',
        () async {
          final fixture = _ApiFixture.response({
            'success': success,
            'data': {
              'status': 'PENDING',
              'ready': false,
              'attempts': 1,
              'retryAfterMs': 2000,
            },
          });
          final repository = OnboardingRepositoryImpl(
            remoteDataSource: ApiOnboardingRemoteDataSource(fixture.api),
          );
          expect((await repository.retryRoadmap()).isSuccess, success);
          expect(fixture.singleRequest.method, 'POST');
          expect(
            fixture.singleRequest.path,
            '/api/v1/onboarding/roadmap/retry',
          );
          expect(fixture.singleRequest.queryParameters, isEmpty);
          expect(fixture.singleRequest.data, isNull);
        },
      );
    }
    test('missing roadmap data is recoverable and not fabricated', () async {
      final fixture = _ApiFixture.response({'success': true, 'data': null});
      final repository = OnboardingRepositoryImpl(
        remoteDataSource: ApiOnboardingRemoteDataSource(fixture.api),
      );
      expect((await repository.getRoadmap()).isSuccess, false);
    });
    test(
      'start parses COMPLETED with null identity and embedded result',
      () async {
        final fixture = _ApiFixture.response({
          'success': true,
          'data': {
            'sessionId': null,
            'submittedQuestionId': null,
            'sessionStatus': 'COMPLETED',
            'questionId': null,
            'questionIndex': 0,
            'totalQuestions': 0,
            'cefrLevel': null,
            'skill': null,
            'questionType': null,
            'timeoutSeconds': null,
            'content': null,
            'nextQuestion': null,
            'placementResult': _resultJson(
              cefrLevel: 'B2',
              totalQuestions: 2,
              correctAnswers: 2,
            ),
          },
        });

        final completed = (await fixture.api.startPlacementTest())
            .requireData();

        expect(completed.sessionStatus, 'COMPLETED');
        expect(completed.sessionId, isNull);
        expect(completed.questionId, isNull);
        expect(completed.submittedQuestionId, isNull);
        expect(completed.placementResult?.cefrLevel, 'B2');
        expect(completed.placementResult?.totalQuestions, 2);
        expect(completed.placementResult?.correctAnswers, 2);
        expect(fixture.singleRequest.method, 'POST');
        expect(
          fixture.singleRequest.path,
          '/api/v1/onboarding/placement-test/start',
        );
      },
    );

    test('start placement test posts to the backend start endpoint', () async {
      final fixture = _ApiFixture.response(<String, Object?>{
        'success': true,
        'message': 'started',
        'data': _questionJson(testCompleted: false),
        'timestamp': '2026-08-24T00:00:00Z',
      });

      final response = await fixture.api.startPlacementTest();

      expect(fixture.singleRequest.method, 'POST');
      expect(
        fixture.singleRequest.path,
        '/api/v1/onboarding/placement-test/start',
      );
      expect(response.requireData().sessionId, 91);
      expect(response.requireData().questionType, 'MULTIPLE_CHOICE');
    });

    test(
      'skipPlacementTest posts to backend skip endpoint and accepts success envelope',
      () async {
        final fixture = _ApiFixture.response(<String, Object?>{
          'success': true,
          'message': 'skipped',
          'data': _resultJson(),
          'timestamp': '2026-08-24T00:00:00Z',
        });

        final response = await fixture.api.skipPlacementTest();

        expect(fixture.singleRequest.method, 'POST');
        expect(
          fixture.singleRequest.path,
          '/api/v1/onboarding/placement-test/skip',
        );
        expect(response.success, true);
      },
    );

    test('submits an answer and parses the returned next question', () async {
      final fixture = _ApiFixture.response(<String, Object?>{
        'success': true,
        'message': 'next',
        'data': _questionJson(
          questionId: 12,
          questionIndex: 2,
          testCompleted: false,
        ),
        'timestamp': '2026-08-24T00:00:00Z',
      });

      final response = await fixture.api.submitAnswer(
        const PlacementAnswerRequestDto(
          submissionId: '550e8400-e29b-41d4-a716-446655440000',
          sessionId: 91,
          questionId: 11,
          answerGiven: 'went',
          timeSpentMs: 1400,
        ),
      );

      expect(fixture.singleRequest.method, 'POST');
      expect(
        fixture.singleRequest.path,
        '/api/v1/onboarding/placement-test/submit-answer',
      );
      expect(fixture.singleRequest.data, <String, Object?>{
        'submissionId': '550e8400-e29b-41d4-a716-446655440000',
        'sessionId': 91,
        'questionId': 11,
        'answerGiven': 'went',
        'timeSpentMs': 1400,
      });
      expect(response.requireData().questionId, 12);
      expect(response.requireData().testCompleted, false);
    });

    test(
      'submits a final answer and parses the completed session result',
      () async {
        final fixture = _ApiFixture.response(<String, Object?>{
          'success': true,
          'message': 'Thành công',
          'data': <String, Object?>{
            'sessionId': 91,
            'submittedQuestionId': 68,
            'sessionStatus': 'COMPLETED',
            'questionId': null,
            'questionIndex': 0,
            'totalQuestions': 0,
            'cefrLevel': null,
            'skill': null,
            'questionType': null,
            'timeoutSeconds': null,
            'content': null,
            'nextQuestion': null,
            'placementResult': _resultJson(
              cefrLevel: 'A1',
              totalQuestions: 14,
              correctAnswers: 5,
            ),
          },
          'timestamp': '2026-09-10T00:00:00Z',
        });

        final response = await fixture.api.submitAnswer(
          const PlacementAnswerRequestDto(
            submissionId: '550e8400-e29b-41d4-a716-446655440001',
            sessionId: 91,
            questionId: 68,
            answerGiven: 'fastest',
            timeSpentMs: 1324,
          ),
        );

        final completed = response.requireData();
        expect(completed.sessionId, 91);
        expect(completed.questionId, isNull);
        expect(completed.questionType, isNull);
        expect(completed.content, isNull);
        expect(completed.placementResult!.cefrLevel, 'A1');
        expect(completed.placementResult!.totalQuestions, 14);
        expect(completed.placementResult!.correctAnswers, 5);
      },
    );

    test(
      'completes placement test with the sessionId query parameter',
      () async {
        final fixture = _ApiFixture.response(<String, Object?>{
          'success': true,
          'message': 'complete',
          'data': _resultJson(),
          'timestamp': '2026-08-24T00:00:00Z',
        });

        final response = await fixture.api.completePlacementTest(91);

        expect(fixture.singleRequest.method, 'POST');
        expect(
          fixture.singleRequest.path,
          '/api/v1/onboarding/placement-test/complete',
        );
        expect(fixture.singleRequest.queryParameters, <String, Object?>{
          'sessionId': 91,
        });
        expect(response.requireData().cefrLevel, 'B1');
      },
    );

    test(
      'getPlacementResult uses GET result endpoint and parses nullable result fields',
      () async {
        final fixture = _ApiFixture.response(<String, Object?>{
          'success': true,
          'message': 'result',
          'data': <String, Object?>{
            'cefrLevel': 'B1',
            'totalQuestions': null,
            'correctAnswers': null,
            'vocabScore': null,
            'grammarScore': null,
            'readingScore': null,
            'listeningScore': null,
            'pronunciationScore': null,
            'radarChartData': null,
            'message': null,
            'cefrDescription': null,
            'strengths': null,
            'weaknesses': null,
            'roadmapGenerated': null,
            'suggestedModules': null,
            'diagnosticTips': null,
          },
          'timestamp': '2026-08-24T00:00:00Z',
        });

        final response = await fixture.api.getPlacementResult();

        expect(fixture.singleRequest.method, 'GET');
        expect(
          fixture.singleRequest.path,
          '/api/v1/onboarding/placement-test/result',
        );
        expect(response.requireData().cefrLevel, 'B1');
        expect(response.requireData().correctAnswers, isNull);
        expect(response.requireData().strengths, isNull);
      },
    );

    test('submits pronunciation answer as audioFile multipart data', () async {
      final fixture = _ApiFixture.response(<String, Object?>{
        'success': true,
        'message': 'pronunciation scored',
        'data': <String, Object?>{
          'sessionId': 91,
          'submittedQuestionId': 13,
          'pronunciationResult': {'word': 'hello', 'overallScore': 82},
          'nextQuestion': _questionJson(questionId: 14, questionIndex: 3),
          'testCompleted': false,
        },
        'timestamp': '2026-08-24T00:00:00Z',
      });

      final response = await fixture.api.submitPronunciationAnswer(
        submissionId: '550e8400-e29b-41d4-a716-446655440002',
        sessionId: 91,
        questionId: 13,
        audioFile: MultipartFile.fromBytes(<int>[
          1,
          2,
          3,
        ], filename: 'placement.wav'),
      );

      expect(fixture.singleRequest.method, 'POST');
      expect(
        fixture.singleRequest.path,
        '/api/v1/onboarding/placement-test/pronunciation/submit-answer',
      );
      expect(fixture.singleRequest.queryParameters, isEmpty);
      final formData = fixture.singleRequest.data as FormData;
      expect(Map<String, String>.fromEntries(formData.fields), {
        'submissionId': '550e8400-e29b-41d4-a716-446655440002',
        'sessionId': '91',
        'questionId': '13',
      });
      expect(formData.files.single.key, 'audioFile');
      expect(formData.files.single.value.filename, 'placement.wav');
      expect(response.requireData().nextQuestion?.questionId, 14);
    });

    test('gets onboarding status and keeps active placement fields', () async {
      final fixture = _ApiFixture.response(<String, Object?>{
        'success': true,
        'message': 'status',
        'data': <String, Object?>{
          'goalSurveyCompleted': false,
          'placementTestCompleted': false,
          'settingsCompleted': false,
          'onboardingCompleted': false,
          'nextStep': 'PLACEMENT_TEST',
          'stepNumber': 1,
          'totalSteps': 3,
          'userName': 'Demo Learner',
          'placementCefrLevel': null,
          'dailyGoalXp': null,
          'roadmapGenerated': false,
        },
        'timestamp': '2026-08-24T00:00:00Z',
      });

      final response = await fixture.api.getStatus();

      expect(fixture.singleRequest.method, 'GET');
      expect(fixture.singleRequest.path, '/api/v1/onboarding/status');
      expect(response.requireData().nextStep, 'PLACEMENT_TEST');
      expect(response.requireData().roadmapGenerated, false);
    });
  });
}

final class _ApiFixture {
  _ApiFixture.response(Map<String, Object?> response)
    : adapter = FakeDioAdapter(responseData: (_) => response),
      dio = Dio(BaseOptions(baseUrl: 'https://example.test')) {
    dio.httpClientAdapter = adapter;
    api = OnboardingApi(dio);
  }

  final FakeDioAdapter adapter;
  final Dio dio;
  late final OnboardingApi api;

  RequestOptions get singleRequest {
    expect(adapter.requests, hasLength(1));
    return adapter.requests.single;
  }
}

Map<String, Object?> _questionJson({
  int questionId = 11,
  int questionIndex = 1,
  bool testCompleted = false,
}) {
  return <String, Object?>{
    'sessionId': 91,
    'questionId': questionId,
    'questionIndex': questionIndex,
    'totalQuestions': 12,
    'cefrLevel': 'A2',
    'skill': 'GRAMMAR',
    'questionType': 'MULTIPLE_CHOICE',
    'timeoutSeconds': 30,
    'content': <String, Object?>{
      'question': 'What is the past tense of go?',
      'options': <String>['went', 'goed', 'gone', 'going'],
      'explanation': 'Irregular verb: go -> went',
    },
    'testCompleted': testCompleted,
  };
}

Map<String, Object?> _resultJson({
  String cefrLevel = 'B1',
  int totalQuestions = 12,
  int correctAnswers = 8,
}) {
  return <String, Object?>{
    'cefrLevel': cefrLevel,
    'totalQuestions': totalQuestions,
    'correctAnswers': correctAnswers,
    'vocabScore': 2,
    'grammarScore': 3,
    'readingScore': 2,
    'listeningScore': 1,
    'pronunciationScore': 0,
    'radarChartData': <String, Object?>{'grammar': 3},
    'message': 'Nice work',
    'cefrDescription': 'Intermediate',
    'strengths': <String>['Grammar'],
    'weaknesses': <String>['Listening'],
    'roadmapGenerated': true,
    'suggestedModules': <String>['Listening basics'],
    'diagnosticTips': <String>['Practice listening daily'],
  };
}
