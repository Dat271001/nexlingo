import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/data/data_sources/onboarding_remote_data_source.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_api_envelopes.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_failure_mapper.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_repository_impl.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_failure.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_submissions.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_generation_status.dart';
import 'package:nexlingo/features/placement_test/data/placement_test_repository_impl.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';

void main() {
  test(
    'maps all explicit onboarding backend failures without transport in domain',
    () {
      const codes = {
        4000: OnboardingFailure.invalidPayload,
        4001: OnboardingFailure.invalidPayload,
        5012: OnboardingFailure.invalidAudio,
        5013: OnboardingFailure.pronunciationUnavailable,
        5016: OnboardingFailure.questionMismatch,
        5017: OnboardingFailure.incompleteTest,
        5018: OnboardingFailure.roadmapGenerating,
        5019: OnboardingFailure.roadmapFailed,
        5020: OnboardingFailure.submissionConflict,
        5021: OnboardingFailure.submissionProcessing,
        5022: OnboardingFailure.goalRequired,
        5023: OnboardingFailure.goalLocked,
      };
      for (final entry in codes.entries) {
        final options = RequestOptions(path: '/onboarding');
        final failure = mapOnboardingFailure(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response<Object?>(
              requestOptions: options,
              statusCode: 400,
              data: {'code': entry.key, 'message': 'private fixture'},
            ),
          ),
        );
        expect(failure.cause, entry.value);
      }
    },
  );
  test(
    'settings accepts dynamic positive XP and rejects non-positive input',
    () async {
      final remote = _FakeOnboardingRemoteDataSource();
      final repository = OnboardingRepositoryImpl(remoteDataSource: remote);
      for (final xp in [-1, 0]) {
        expect(
          (await repository.saveSettings(
            OnboardingSettingsSubmission(dailyGoalXp: xp),
          )).isFailure,
          true,
        );
      }
      expect(remote.settingsCalls, 0);
      for (final xp in [15, 100, 12, 42]) {
        expect(
          (await repository.saveSettings(
            OnboardingSettingsSubmission(dailyGoalXp: xp),
          )).isSuccess,
          true,
        );
      }
      expect(remote.settingsCalls, 4);
    },
  );
  test(
    'roadmap status maps typed lifecycle and preserves retry delay',
    () async {
      final remote = _FakeOnboardingRemoteDataSource();
      final repository = OnboardingRepositoryImpl(remoteDataSource: remote);
      for (final kind in RoadmapGenerationKind.values) {
        remote.generationStatus = kind.name.toUpperCase();
        final result = await repository.getRoadmapStatus();
        expect(result.dataOrNull?.kind, kind);
        expect(result.dataOrNull?.retryAfterMs, 3200);
      }
    },
  );

  group('OnboardingRepositoryImpl', () {
    test('status JSON preserves optional roadmap polling metadata', () async {
      final dto = OnboardingStatusResponseDto.fromJson({
        'goalSurveyCompleted': true,
        'placementTestCompleted': true,
        'settingsCompleted': false,
        'onboardingCompleted': false,
        'nextStep': 'ROADMAP_GENERATING',
        'stepNumber': 3,
        'totalSteps': 4,
        'roadmapGenerated': false,
        'roadmapStatus': 'PENDING',
        'roadmapRetryAfterMs': 5000,
        'activePlacementSessionId': 123,
      });
      final repository = OnboardingRepositoryImpl(
        remoteDataSource: _FakeOnboardingRemoteDataSource(status: dto),
      );
      final status = (await repository.getStatus()).dataOrNull!;
      expect(status.nextStep.rawValue, 'ROADMAP_GENERATING');
      expect(status.roadmapStatus, 'PENDING');
      expect(status.roadmapRetryAfterMs, 5000);
      expect(status.activePlacementSessionId, 123);
      final legacy = OnboardingStatusResponseDto.fromJson(
        dto.toJson()
          ..remove('roadmapStatus')
          ..remove('roadmapRetryAfterMs'),
      );
      expect(legacy.roadmapRetryAfterMs, isNull);
      expect(legacy.roadmapStatus, isNull);
    });
    test('start maps completed result without fabricated identities', () async {
      final json =
          Map<String, dynamic>.from(
              _completedSessionEnvelopeJson()['data']! as Map,
            )
            ..['sessionId'] = null
            ..['submittedQuestionId'] = null;
      final repository = PlacementTestRepositoryImpl(
        remoteDataSource: _FakeOnboardingRemoteDataSource(
          startQuestion: PlacementQuestionResponseDto.fromJson(json),
        ),
      );

      final result = await repository.startPlacementTest();

      expect(result, isA<Success<PlacementQuestion>>());
      expect(result.dataOrNull!.isCompleted, isTrue);
      expect(result.dataOrNull!.sessionId, isNull);
      expect(result.dataOrNull!.id, isNull);
      expect(result.dataOrNull!.result?.cefrLevel, 'A1');
    });

    for (final field in ['sessionId', 'questionId']) {
      for (final value in <int?>[null, 0, -1]) {
        test('active start rejects $field=$value', () async {
          final json = _questionDto().toJson()..[field] = value;
          final repository = PlacementTestRepositoryImpl(
            remoteDataSource: _FakeOnboardingRemoteDataSource(
              startQuestion: PlacementQuestionResponseDto.fromJson(json),
            ),
          );

          final result = await repository.startPlacementTest();

          expect(result, isA<Failure<PlacementQuestion>>());
          expect(result.failureOrNull?.code, AppErrorCode.parsing);
        });
      }
    }

    test('maps backend multiple-choice content into domain answers', () async {
      final repository = PlacementTestRepositoryImpl(
        remoteDataSource: _FakeOnboardingRemoteDataSource(
          startQuestion: _questionDto(),
        ),
      );

      final result = await repository.startPlacementTest();

      final question = result.dataOrNull;
      expect(result, isA<Success<PlacementQuestion>>());
      expect(question!.id, 11);
      expect(question.sessionId, 91);
      expect(question.type, PlacementQuestionType.multipleChoice);
      expect(question.content.prompt, 'What is the past tense of go?');
      expect(question.answers.map((answer) => answer.value), <String>[
        'went',
        'goed',
        'gone',
        'going',
      ]);
      expect(question.progress.current, 1);
      expect(question.progress.total, 12);
    });

    test(
      'submit answer uses the returned next question without fetching again',
      () async {
        final remote = _FakeOnboardingRemoteDataSource(
          submitQuestion: PlacementQuestionResponseDto(
            sessionId: 91,
            cefrLevel: null,
            skill: null,
            timeoutSeconds: null,
            submittedQuestionId: 11,
            nextQuestion: _questionDto(questionId: 12, questionIndex: 2),
          ),
        );
        final repository = PlacementTestRepositoryImpl(
          remoteDataSource: remote,
        );

        final result = await repository.submitPlacementAnswer(
          const PlacementAnswerSubmission(
            submissionId: '550e8400-e29b-41d4-a716-446655440000',
            sessionId: 91,
            questionId: 11,
            answer: 'went',
            timeSpentMs: 1400,
          ),
        );

        expect(result.dataOrNull!.id, 12);
        expect(remote.submitAnswerCalls, 1);
        expect(remote.nextQuestionCalls, 0);
        expect(
          remote.lastAnswer?.submissionId,
          '550e8400-e29b-41d4-a716-446655440000',
        );
      },
    );

    test(
      'submit answer maps backend completion result without client scoring',
      () async {
        final repository = PlacementTestRepositoryImpl(
          remoteDataSource: _FakeOnboardingRemoteDataSource(
            submitQuestion: _questionDto(
              testCompleted: true,
              placementResult: _resultDto(),
            ),
          ),
        );

        final result = await repository.submitPlacementAnswer(
          const PlacementAnswerSubmission(
            submissionId: '550e8400-e29b-41d4-a716-446655440001',
            sessionId: 91,
            questionId: 12,
            answer: 'school',
            timeSpentMs: 1800,
          ),
        );

        final completed = result.dataOrNull!;
        expect(completed.isCompleted, true);
        expect(completed.result!.cefrLevel, 'B1');
        expect(completed.result!.correctAnswers, 8);
      },
    );

    test(
      'submit answer maps completed session response with nullable question fields',
      () async {
        final repository = PlacementTestRepositoryImpl(
          remoteDataSource: _FakeOnboardingRemoteDataSource(
            submitQuestionEnvelopeJson: _completedSessionEnvelopeJson(),
          ),
        );

        final result = await repository.submitPlacementAnswer(
          const PlacementAnswerSubmission(
            submissionId: '550e8400-e29b-41d4-a716-446655440002',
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
        expect(completed.answers, isEmpty);
        expect(completed.content.prompt, isEmpty);
        expect(completed.result!.cefrLevel, 'A1');
        expect(completed.result!.totalQuestions, 14);
        expect(completed.result!.correctAnswers, 5);
      },
    );

    test(
      'submits pronunciation UUID and uses next question in POST response',
      () async {
        final audioFile = File(
          '${Directory.systemTemp.path}/placement_repository_test.wav',
        );
        await audioFile.writeAsBytes(<int>[1, 2, 3]);
        addTearDown(() async {
          if (await audioFile.exists()) {
            await audioFile.delete();
          }
        });
        final remote = _FakeOnboardingRemoteDataSource(
          submitQuestion: PlacementQuestionResponseDto(
            sessionId: 91,
            cefrLevel: null,
            skill: null,
            timeoutSeconds: null,
            submittedQuestionId: 13,
            nextQuestion: _questionDto(questionId: 14, questionIndex: 3),
          ),
        );
        final repository = PlacementTestRepositoryImpl(
          remoteDataSource: remote,
        );

        final result = await repository.submitPlacementPronunciationAnswer(
          PlacementPronunciationSubmission(
            submissionId: '550e8400-e29b-41d4-a716-446655440003',
            sessionId: 91,
            questionId: 13,
            audio: RecordedAudio(
              filePath: audioFile.path,
              duration: const Duration(seconds: 2),
              format: AudioFormat.standard(),
            ),
          ),
        );

        expect(result, isA<Success<PlacementQuestion>>());
        expect(result.dataOrNull!.id, 14);
        expect(remote.submitPronunciationCalls, 1);
        expect(remote.nextQuestionCalls, 0);
        expect(
          remote.lastPronunciationSubmissionId,
          '550e8400-e29b-41d4-a716-446655440003',
        );
      },
    );

    test(
      'roadmap serializes and maps verified optional milestone fields',
      () async {
        final dto = OnboardingRoadmapDto.fromJson({
          'cefrLevel': 'A2',
          'totalWeeks': 2,
          'milestones': [
            {
              'weekNumber': 1,
              'title': 'Daily routines',
              'description': 'Talk about everyday activities.',
              'modules': [
                {
                  'type': 'VOCABULARY',
                  'title': 'At home',
                  'topicId': 7,
                  'itemCount': 12,
                  'cefrLevel': 'A2',
                },
                {'type': 'NEW_TYPE'},
              ],
            },
            {'weekNumber': 2, 'modules': null},
          ],
        });
        final roundTrip = OnboardingRoadmapDto.fromJson(dto.toJson());
        expect(roundTrip.milestones.first.modules.first.itemCount, 12);
        final repository = OnboardingRepositoryImpl(
          remoteDataSource: _FakeOnboardingRemoteDataSource(roadmap: dto),
        );
        final roadmap = (await repository.getRoadmap()).dataOrNull!;
        expect(roadmap.cefrLevel, 'A2');
        expect(roadmap.totalWeeks, 2);
        expect(roadmap.milestones.first.weekNumber, 1);
        expect(roadmap.milestones.first.title, 'Daily routines');
        expect(
          roadmap.milestones.first.description,
          'Talk about everyday activities.',
        );
        final module = roadmap.milestones.first.modules.first;
        expect(module.type, 'VOCABULARY');
        expect(module.title, 'At home');
        expect(module.topicId, 7);
        expect(module.itemCount, 12);
        expect(module.cefrLevel, 'A2');
        expect(roadmap.milestones.first.modules.last.title, isNull);
        expect(roadmap.milestones.last.modules, isEmpty);
        expect(OnboardingRoadmapDto.fromJson({}).milestones, isEmpty);
        expect(
          OnboardingRoadmapDto.fromJson({'milestones': null}).milestones,
          isEmpty,
        );
      },
    );

    test('maps onboarding status next step without inventing enums', () async {
      final repository = OnboardingRepositoryImpl(
        remoteDataSource: _FakeOnboardingRemoteDataSource(
          status: const OnboardingStatusResponseDto(
            goalSurveyCompleted: false,
            placementTestCompleted: false,
            settingsCompleted: false,
            onboardingCompleted: false,
            nextStep: 'PLACEMENT_TEST',
            stepNumber: 1,
            totalSteps: 3,
            userName: 'Demo Learner',
            roadmapGenerated: false,
          ),
        ),
      );

      final result = await repository.getStatus();

      final status = result.dataOrNull;
      expect(result, isA<Success<OnboardingStatus>>());
      expect(status!.nextStep.rawValue, 'PLACEMENT_TEST');
      expect(status.nextStep.kind, OnboardingStepKind.placementTest);
      expect(status.onboardingCompleted, false);
    });
  });
}

final class _FakeOnboardingRemoteDataSource
    implements OnboardingRemoteDataSource {
  @override
  Future<RoadmapGenerationStatusDto> getRoadmapStatus() async =>
      RoadmapGenerationStatusDto(status: generationStatus, retryAfterMs: 3200);
  @override
  Future<RoadmapProgressDto> getRoadmapProgress() async =>
      const RoadmapProgressDto();

  @override
  Future<OnboardingRoadmapDto> getRoadmap() async => roadmap;
  @override
  Future<void> retryRoadmap() async {}
  _FakeOnboardingRemoteDataSource({
    this.roadmap = const OnboardingRoadmapDto(cefrLevel: 'B1', totalWeeks: 12),
    PlacementQuestionResponseDto? startQuestion,
    PlacementQuestionResponseDto? submitQuestion,
    Map<String, Object?>? submitQuestionEnvelopeJson,
    OnboardingStatusResponseDto? status,
  }) : startQuestion = startQuestion ?? _questionDto(),
       submitQuestion = submitQuestion ?? _questionDto(questionId: 12),
       submitQuestionEnvelopeJson = submitQuestionEnvelopeJson,
       status =
           status ??
           const OnboardingStatusResponseDto(
             goalSurveyCompleted: false,
             placementTestCompleted: false,
             settingsCompleted: false,
             onboardingCompleted: false,
             nextStep: 'PLACEMENT_TEST',
             stepNumber: 1,
             totalSteps: 3,
           );

  final PlacementQuestionResponseDto startQuestion;
  final OnboardingRoadmapDto roadmap;
  final PlacementQuestionResponseDto submitQuestion;
  final Map<String, Object?>? submitQuestionEnvelopeJson;
  final OnboardingStatusResponseDto status;
  String generationStatus = 'PROCESSING';
  int settingsCalls = 0;
  int submitAnswerCalls = 0;
  int submitPronunciationCalls = 0;
  int nextQuestionCalls = 0;
  PlacementAnswerRequestDto? lastAnswer;
  String? lastPronunciationSubmissionId;

  @override
  Future<PlacementQuestionResponseDto> startPlacementTest() async {
    return startQuestion;
  }

  @override
  Future<void> skipPlacementTest() async {}

  @override
  Future<PlacementQuestionResponseDto> submitPlacementAnswer(
    PlacementAnswerRequestDto request,
  ) async {
    lastAnswer = request;
    submitAnswerCalls++;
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
    submitPronunciationCalls++;
    lastPronunciationSubmissionId = submissionId;
    return submitQuestion;
  }

  @override
  Future<PlacementResultResponseDto> completePlacementTest(
    int sessionId,
  ) async {
    return _resultDto();
  }

  @override
  Future<PlacementResultResponseDto> getPlacementResult() async {
    return _resultDto();
  }

  @override
  Future<OnboardingStatusResponseDto> getStatus() async {
    return status;
  }

  @override
  Future<void> submitGoalSurvey(GoalSurveyRequestDto request) async {}

  @override
  Future<void> saveSettings(OnboardingSettingsRequestDto request) async {
    settingsCalls++;
  }

  @override
  Future<void> completeOnboarding() async {}
}

PlacementQuestionResponseDto _questionDto({
  int questionId = 11,
  int questionIndex = 1,
  bool testCompleted = false,
  PlacementResultResponseDto? placementResult,
}) {
  return PlacementQuestionResponseDto(
    sessionId: 91,
    questionId: questionId,
    questionIndex: questionIndex,
    totalQuestions: 12,
    cefrLevel: 'A2',
    skill: 'GRAMMAR',
    questionType: 'MULTIPLE_CHOICE',
    timeoutSeconds: 30,
    content: <String, dynamic>{
      'question': 'What is the past tense of go?',
      'options': <String>['went', 'goed', 'gone', 'going'],
      'explanation': 'Irregular verb: go -> went',
    },
    testCompleted: testCompleted,
    placementResult: placementResult,
  );
}

PlacementResultResponseDto _resultDto() {
  return const PlacementResultResponseDto(
    cefrLevel: 'B1',
    totalQuestions: 12,
    correctAnswers: 8,
    vocabScore: 2,
    grammarScore: 3,
    readingScore: 2,
    listeningScore: 1,
    pronunciationScore: 0,
    message: 'Nice work',
    cefrDescription: 'Intermediate',
    strengths: <String>['Grammar'],
    weaknesses: <String>['Listening'],
    roadmapGenerated: true,
    suggestedModules: <String>['Listening basics'],
    diagnosticTips: <String>['Practice listening daily'],
  );
}

Map<String, Object?> _completedSessionEnvelopeJson() {
  return <String, Object?>{
    'success': true,
    'message': 'Thành công',
    'data': <String, Object?>{
      'sessionId': 91,
      'submittedQuestionId': 68,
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
