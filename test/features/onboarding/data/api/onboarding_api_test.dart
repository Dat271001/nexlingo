import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/onboarding/data/api/onboarding_api.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';

import '../../../../helpers/network/fake_dio_adapter.dart';

void main() {
  group('OnboardingApi', () {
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
          'word': 'hello',
          'overallScore': 82,
          'accuracyScore': 80,
          'fluencyScore': 84,
          'completenessScore': 90,
          'scoreColor': 'green',
          'status': 'GOOD',
        },
        'timestamp': '2026-08-24T00:00:00Z',
      });

      final response = await fixture.api.submitPronunciationAnswer(
        sessionId: 91,
        questionId: 13,
        word: 'hello',
        wordIndex: 0,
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
      expect(fixture.singleRequest.queryParameters, <String, Object?>{
        'sessionId': 91,
        'questionId': 13,
        'word': 'hello',
        'wordIndex': 0,
      });
      final formData = fixture.singleRequest.data as FormData;
      expect(formData.files.single.key, 'audioFile');
      expect(response.requireData().overallScore, 82);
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
