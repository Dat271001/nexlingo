import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/data/data_sources/onboarding_remote_data_source.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_api_envelopes.dart';
import 'package:nexlingo/features/placement_test/data/placement_test_repository_impl.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

void main() {
  group('PlacementTestRepositoryImpl', () {
    test(
      'skipPlacementTest maps backend success to void and does not request placement result',
      () async {
        final remote = _FakePlacementRemoteDataSource();
        final repository = PlacementTestRepositoryImpl(
          remoteDataSource: remote,
        );

        final result = await repository.skipPlacementTest();

        expect(result, isA<Success<void>>());
        expect(remote.skipCalls, 1);
        expect(remote.resultCalls, 0);
      },
    );

    test(
      'startPlacementTest delegates to backend start endpoint without local question fabrication',
      () async {
        final remote = _FakePlacementRemoteDataSource(
          startQuestion: _questionDto(questionId: 23),
        );
        final repository = PlacementTestRepositoryImpl(
          remoteDataSource: remote,
        );

        final result = await repository.startPlacementTest();

        expect(result, isA<Success<PlacementQuestion>>());
        expect(result.dataOrNull!.id, 23);
        expect(result.dataOrNull!.content.prompt, 'Choose the correct answer.');
        expect(remote.startCalls, 1);
      },
    );

    test(
      'completePlacementTest delegates to backend complete endpoint without local result calculation',
      () async {
        final remote = _FakePlacementRemoteDataSource();
        final repository = PlacementTestRepositoryImpl(
          remoteDataSource: remote,
        );

        final result = await repository.completePlacementTest(91);

        expect(result, isA<Success<void>>());
        expect(remote.completeCalls, 1);
        expect(remote.completedSessionIds, <int>[91]);
        expect(remote.resultCalls, 0);
      },
    );

    test(
      'start accepts completed result without session or question IDs',
      () async {
        final remote = _FakePlacementRemoteDataSource(
          startQuestionEnvelopeJson: _completedSessionEnvelopeJson(
            sessionId: null,
            submittedQuestionId: null,
          ),
        );
        final repository = PlacementTestRepositoryImpl(
          remoteDataSource: remote,
        );

        final result = await repository.startPlacementTest();

        expect(result, isA<Success<PlacementQuestion>>());
        final completed = result.dataOrNull!;
        expect(completed.isCompleted, isTrue);
        expect(completed.sessionId, isNull);
        expect(completed.id, isNull);
        expect(completed.result?.cefrLevel, 'A1');
        expect(completed.progress.total, 14);
        expect(remote.startCalls, 1);
        expect(remote.completeCalls, 0);
        expect(remote.resultCalls, 0);
      },
    );

    for (final field in ['sessionId', 'questionId']) {
      for (final value in <int?>[null, 0, -1]) {
        test('active start rejects $field=$value', () async {
          final json = _questionDto().toJson()..[field] = value;
          final remote = _FakePlacementRemoteDataSource(
            startQuestionEnvelopeJson: {'success': true, 'data': json},
          );
          final repository = PlacementTestRepositoryImpl(
            remoteDataSource: remote,
          );

          final result = await repository.startPlacementTest();

          expect(result, isA<Failure<PlacementQuestion>>());
          expect(result.failureOrNull?.code, AppErrorCode.parsing);
          expect(remote.startCalls, 1);
          expect(remote.completeCalls, 0);
        });
      }
    }

    test(
      'completed start without result still requires a real session',
      () async {
        final json = _completedSessionEnvelopeJson(sessionId: null);
        (json['data']! as Map<String, Object?>)['placementResult'] = null;
        final repository = PlacementTestRepositoryImpl(
          remoteDataSource: _FakePlacementRemoteDataSource(
            startQuestionEnvelopeJson: json,
          ),
        );

        final result = await repository.startPlacementTest();

        expect(result, isA<Failure<PlacementQuestion>>());
        expect(result.failureOrNull?.code, AppErrorCode.parsing);
      },
    );

    test(
      'getPlacementResult maps backend result without local scoring',
      () async {
        final remote = _FakePlacementRemoteDataSource(
          result: _resultDto(cefrLevel: 'B2', correctAnswers: 9),
        );
        final repository = PlacementTestRepositoryImpl(
          remoteDataSource: remote,
        );

        final result = await repository.getPlacementResult();

        expect(result, isA<Success<PlacementResult>>());
        expect(result.dataOrNull!.cefrLevel, 'B2');
        expect(result.dataOrNull!.correctAnswers, 9);
        expect(result.dataOrNull!.strengths, <String>['Grammar']);
        expect(remote.resultCalls, 1);
      },
    );

    for (final completed in [false, true]) {
      test(
        'pronunciation forwards UUID and maps POST response (done=$completed)',
        () async {
          final directory = await Directory.systemTemp.createTemp(
            'placement-id-',
          );
          final audio = await File(
            '${directory.path}/answer.wav',
          ).writeAsBytes([1, 2, 3]);
          addTearDown(() => directory.delete(recursive: true));
          final remote = _FakePlacementRemoteDataSource(
            submitQuestion: PlacementQuestionResponseDto(
              sessionId: 91,
              cefrLevel: null,
              skill: null,
              timeoutSeconds: null,
              submittedQuestionId: 13,
              testCompleted: completed,
              nextQuestion: completed ? null : _questionDto(questionId: 14),
              placementResult: completed ? _resultDto() : null,
            ),
          );
          final repository = PlacementTestRepositoryImpl(
            remoteDataSource: remote,
          );
          final submission = PlacementPronunciationSubmission(
            submissionId: '550e8400-e29b-41d4-a716-446655440004',
            sessionId: 91,
            questionId: 13,
            audio: RecordedAudio(
              filePath: audio.path,
              duration: const Duration(seconds: 2),
              format: AudioFormat.standard(),
            ),
          );

          final result = await repository.submitPlacementPronunciationAnswer(
            submission,
          );

          expect(result, isA<Success<PlacementQuestion>>());
          expect(remote.lastPronunciationSubmissionId, submission.submissionId);
          expect(result.dataOrNull?.isCompleted, completed);
          if (completed) {
            expect(result.dataOrNull?.result?.cefrLevel, 'B1');
          } else {
            expect(result.dataOrNull?.id, 14);
          }
          expect(remote.resultCalls, 0);
        },
      );
    }

    test(
      'submitPlacementAnswer maps completed backend response with inline result',
      () async {
        final remote = _FakePlacementRemoteDataSource(
          submitQuestionEnvelopeJson: _completedSessionEnvelopeJson(),
        );
        final repository = PlacementTestRepositoryImpl(
          remoteDataSource: remote,
        );

        final result = await repository.submitPlacementAnswer(
          const PlacementAnswerSubmission(
            submissionId: '550e8400-e29b-41d4-a716-446655440000',
            sessionId: 91,
            questionId: 68,
            answer: 'fastest',
            timeSpentMs: 1324,
          ),
        );

        final completed = result.dataOrNull;
        expect(result, isA<Success<PlacementQuestion>>());
        expect(completed!.sessionId, 91);
        expect(completed.id, 68);
        expect(completed.isCompleted, true);
        expect(completed.type, PlacementQuestionType.unknown);
        expect(completed.result!.cefrLevel, 'A1');
        expect(completed.result!.totalQuestions, 14);
        expect(completed.result!.correctAnswers, 5);
        expect(remote.resultCalls, 0);
        expect(
          remote.lastAnswer?.submissionId,
          '550e8400-e29b-41d4-a716-446655440000',
        );
      },
    );
  });
}

final class _FakePlacementRemoteDataSource
    implements OnboardingRemoteDataSource {
  @override
  Future<RoadmapGenerationStatusDto> getRoadmapStatus() async =>
      const RoadmapGenerationStatusDto(status: 'PROCESSING');
  @override
  Future<RoadmapProgressDto> getRoadmapProgress() async =>
      const RoadmapProgressDto();

  @override
  Future<OnboardingRoadmapDto> getRoadmap() async =>
      throw StateError('Placement must not load roadmap');
  @override
  Future<void> retryRoadmap() async =>
      throw StateError('Placement must not retry roadmap');
  _FakePlacementRemoteDataSource({
    PlacementQuestionResponseDto? startQuestion,
    this.startQuestionEnvelopeJson,
    PlacementQuestionResponseDto? submitQuestion,
    Map<String, Object?>? submitQuestionEnvelopeJson,
    PlacementResultResponseDto? result,
  }) : startQuestion = startQuestion ?? _questionDto(),
       submitQuestion = submitQuestion ?? _questionDto(questionId: 24),
       submitQuestionEnvelopeJson = submitQuestionEnvelopeJson,
       result = result ?? _resultDto();

  final PlacementQuestionResponseDto startQuestion;
  final Map<String, Object?>? startQuestionEnvelopeJson;
  final PlacementQuestionResponseDto submitQuestion;
  final Map<String, Object?>? submitQuestionEnvelopeJson;
  final PlacementResultResponseDto result;

  int startCalls = 0;
  int skipCalls = 0;
  int completeCalls = 0;
  int resultCalls = 0;
  PlacementAnswerRequestDto? lastAnswer;
  String? lastPronunciationSubmissionId;
  final List<int> completedSessionIds = <int>[];

  @override
  Future<void> completeOnboarding() async {}

  @override
  Future<PlacementResultResponseDto> completePlacementTest(
    int sessionId,
  ) async {
    completeCalls += 1;
    completedSessionIds.add(sessionId);
    return result;
  }

  @override
  Future<PlacementResultResponseDto> getPlacementResult() async {
    resultCalls += 1;
    return result;
  }

  @override
  Future<OnboardingStatusResponseDto> getStatus() async {
    return const OnboardingStatusResponseDto(
      goalSurveyCompleted: false,
      placementTestCompleted: false,
      settingsCompleted: false,
      onboardingCompleted: false,
      nextStep: 'PLACEMENT_TEST',
      stepNumber: 1,
      totalSteps: 3,
    );
  }

  @override
  Future<void> saveSettings(OnboardingSettingsRequestDto request) async {}

  @override
  Future<void> skipPlacementTest() async {
    skipCalls += 1;
  }

  @override
  Future<PlacementQuestionResponseDto> startPlacementTest() async {
    startCalls += 1;
    final json = startQuestionEnvelopeJson;
    if (json != null) {
      return ApiResponsePlacementQuestionResponseDto.fromJson(
        json,
      ).requireData();
    }
    return startQuestion;
  }

  @override
  Future<void> submitGoalSurvey(GoalSurveyRequestDto request) async {}

  @override
  Future<PlacementQuestionResponseDto> submitPlacementAnswer(
    PlacementAnswerRequestDto request,
  ) async {
    lastAnswer = request;
    final envelopeJson = submitQuestionEnvelopeJson;
    if (envelopeJson != null) {
      return ApiResponsePlacementQuestionResponseDto.fromJson(
        Map<String, dynamic>.from(envelopeJson),
      ).requireData();
    }
    return submitQuestion;
  }

  @override
  Future<PlacementQuestionResponseDto> submitPronunciationAnswer({
    required String submissionId,
    required int sessionId,
    required int questionId,
    required MultipartFile audioFile,
  }) async {
    lastPronunciationSubmissionId = submissionId;
    return submitQuestion;
  }
}

PlacementQuestionResponseDto _questionDto({int questionId = 11}) {
  return PlacementQuestionResponseDto(
    sessionId: 91,
    questionId: questionId,
    questionIndex: 1,
    totalQuestions: 12,
    cefrLevel: 'A2',
    skill: 'GRAMMAR',
    questionType: 'MULTIPLE_CHOICE',
    timeoutSeconds: 30,
    content: <String, dynamic>{
      'question': 'Choose the correct answer.',
      'options': <String>['went', 'goed'],
      'explanation': 'Irregular verb.',
    },
  );
}

PlacementResultResponseDto _resultDto({
  String cefrLevel = 'B1',
  int correctAnswers = 8,
}) {
  return PlacementResultResponseDto(
    cefrLevel: cefrLevel,
    totalQuestions: 12,
    correctAnswers: correctAnswers,
    vocabScore: 2,
    grammarScore: 3,
    readingScore: 2,
    listeningScore: 1,
    pronunciationScore: 0,
    radarChartData: const <String, int>{'grammar': 3},
    message: 'Nice work',
    cefrDescription: 'Intermediate',
    strengths: const <String>['Grammar'],
    weaknesses: const <String>['Listening'],
    roadmapGenerated: true,
    suggestedModules: const <String>['Listening basics'],
    diagnosticTips: const <String>['Practice listening daily'],
  );
}

Map<String, Object?> _completedSessionEnvelopeJson({
  int? sessionId = 91,
  int? submittedQuestionId = 68,
}) {
  return <String, Object?>{
    'success': true,
    'message': 'Thành công',
    'data': <String, Object?>{
      'sessionId': sessionId,
      'submittedQuestionId': submittedQuestionId,
      'sessionStatus': 'COMPLETED',
      'isTestCompleted': true,
      'questionId': null,
      'questionIndex': 0,
      'totalQuestions': 0,
      'cefrLevel': null,
      'skill': null,
      'questionType': null,
      'timeoutSeconds': null,
      'content': null,
      'nextQuestion': null,
      'placementResult': <String, Object?>{
        'cefrLevel': 'A1',
        'totalQuestions': 14,
        'correctAnswers': 5,
        'vocabScore': 0,
        'grammarScore': 50,
        'readingScore': 0,
        'listeningScore': 0,
        'pronunciationScore': 0,
        'radarChartData': <String, Object?>{'grammar': 50},
        'message': 'Nice work',
        'cefrDescription': 'Beginner',
        'strengths': <String>['Grammar'],
        'weaknesses': <String>['Listening'],
        'roadmapGenerated': true,
        'suggestedModules': <String>['Basics'],
        'diagnosticTips': <String>['Keep practicing'],
      },
    },
    'timestamp': '2026-09-10T00:00:00Z',
  };
}
