import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/goal_survey/data/goal_survey_repository_impl.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';
import 'package:nexlingo/features/onboarding/data/data_sources/onboarding_remote_data_source.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';

void main() {
  group('GoalSurveyRepositoryImpl', () {
    test(
      'GoalSurveyRequest serialization omits unsupported custom Other text',
      () {
        const request = GoalSurveyRequestDto(
          learningPurpose: 'career',
          focusSkills: <String>['speaking', 'listening'],
          dailyStudyMinutes: 20,
          preferredEnvironment: 'mobile',
          previousExperience: 'beginner',
        );

        final json = request.toJson();

        expect(json, <String, Object?>{
          'learningPurpose': 'career',
          'focusSkills': <String>['speaking', 'listening'],
          'dailyStudyMinutes': 20,
          'preferredEnvironment': 'mobile',
          'previousExperience': 'beginner',
        });
        expect(json.containsKey('other'), false);
        expect(json.containsKey('customText'), false);
        expect(json.containsKey('customGoal'), false);
      },
    );

    test('submitGoalSurvey maps only backend-supported fields', () async {
      final remote = _FakeGoalSurveyRemoteDataSource();
      final repository = GoalSurveyRepositoryImpl(remoteDataSource: remote);

      final result = await repository.submitGoalSurvey(
        const GoalSurveySubmission(
          learningPurpose: 'career',
          focusSkills: <String>['speaking', 'listening'],
          dailyStudyMinutes: 20,
          preferredEnvironment: 'mobile',
          previousExperience: 'beginner',
        ),
      );

      expect(result, isA<Success<void>>());
      expect(remote.submitGoalSurveyCalls, 1);
      expect(remote.statusCalls, 0);
      expect(remote.lastGoalSurveyRequest?.toJson(), <String, Object?>{
        'learningPurpose': 'career',
        'focusSkills': <String>['speaking', 'listening'],
        'dailyStudyMinutes': 20,
        'preferredEnvironment': 'mobile',
        'previousExperience': 'beginner',
      });
    });

    test('submitGoalSurvey sends only OpenAPI-supported fields', () async {
      final remote = _FakeGoalSurveyRemoteDataSource();
      final repository = GoalSurveyRepositoryImpl(remoteDataSource: remote);

      await repository.submitGoalSurvey(
        const GoalSurveySubmission(
          learningPurpose: 'daily_communication',
          focusSkills: <String>[
            'speaking',
            'listening',
            'pronunciation',
            'vocabulary',
            'grammar',
          ],
          dailyStudyMinutes: 60,
          preferredEnvironment: 'practice_first',
          previousExperience: 'returning',
        ),
      );

      final request = remote.lastGoalSurveyRequest;
      expect(request, isNotNull);
      expect(request!.toJson().keys.toSet(), <String>{
        'learningPurpose',
        'focusSkills',
        'dailyStudyMinutes',
        'preferredEnvironment',
        'previousExperience',
      });
      expect(request.toJson(), <String, Object?>{
        'learningPurpose': 'daily_communication',
        'focusSkills': <String>[
          'speaking',
          'listening',
          'pronunciation',
          'vocabulary',
          'grammar',
        ],
        'dailyStudyMinutes': 60,
        'preferredEnvironment': 'practice_first',
        'previousExperience': 'returning',
      });
    });

    test(
      'dailyStudyMinutes null is omitted and never serialized as an empty string',
      () {
        const request = GoalSurveyRequestDto(
          learningPurpose: 'travel',
          focusSkills: <String>['reading'],
          preferredEnvironment: 'balanced',
          previousExperience: 'intermediate',
        );

        final json = request.toJson();

        expect(json.containsKey('dailyStudyMinutes'), false);
        expect(json.values, isNot(contains('')));
      },
    );

    test(
      'submitGoalSurvey rejects focusSkills above verified OpenAPI max of 5 before remote call',
      () async {
        final remote = _FakeGoalSurveyRemoteDataSource();
        final repository = GoalSurveyRepositoryImpl(remoteDataSource: remote);

        final result = await repository.submitGoalSurvey(
          const GoalSurveySubmission(
            learningPurpose: 'daily_communication',
            focusSkills: <String>[
              'speaking',
              'listening',
              'pronunciation',
              'vocabulary',
              'grammar',
              'reading',
            ],
            dailyStudyMinutes: null,
            preferredEnvironment: 'guided',
            previousExperience: 'basic',
          ),
        );

        expect(result, isA<Failure<void>>());
        expect(result.failureOrNull?.code, AppErrorCode.validation);
        expect(remote.submitGoalSurveyCalls, 0);
      },
    );
  });
}

final class _FakeGoalSurveyRemoteDataSource
    implements OnboardingRemoteDataSource {
  @override
  Future<OnboardingRoadmapDto> getRoadmap() async =>
      throw StateError('Goal must not load roadmap');
  @override
  Future<void> retryRoadmap() async =>
      throw StateError('Goal must not retry roadmap');
  int statusCalls = 0;
  int submitGoalSurveyCalls = 0;
  GoalSurveyRequestDto? lastGoalSurveyRequest;

  @override
  Future<void> completeOnboarding() async {}

  @override
  Future<PlacementResultResponseDto> completePlacementTest(
    int sessionId,
  ) async {
    return const PlacementResultResponseDto();
  }

  @override
  Future<PlacementQuestionResponseDto> getNextQuestion(int sessionId) async {
    return _questionDto();
  }

  @override
  Future<PlacementResultResponseDto> getPlacementResult() async {
    return const PlacementResultResponseDto();
  }

  @override
  Future<OnboardingStatusResponseDto> getStatus() async {
    statusCalls += 1;
    return const OnboardingStatusResponseDto(
      goalSurveyCompleted: false,
      placementTestCompleted: true,
      settingsCompleted: false,
      onboardingCompleted: false,
      nextStep: 'GOAL_SURVEY',
      stepNumber: 2,
      totalSteps: 3,
    );
  }

  @override
  Future<void> saveSettings(OnboardingSettingsRequestDto request) async {}

  @override
  Future<void> skipPlacementTest() async {}

  @override
  Future<PlacementQuestionResponseDto> startPlacementTest() async {
    return _questionDto();
  }

  @override
  Future<void> submitGoalSurvey(GoalSurveyRequestDto request) async {
    submitGoalSurveyCalls += 1;
    lastGoalSurveyRequest = request;
  }

  @override
  Future<PlacementQuestionResponseDto> submitPlacementAnswer(
    PlacementAnswerRequestDto request,
  ) async {
    return _questionDto();
  }

  @override
  Future<PlacementQuestionResponseDto> submitPronunciationAnswer({
    required String submissionId,
    required int sessionId,
    required int questionId,
    required MultipartFile audioFile,
  }) async {
    throw StateError('Goal survey must not submit pronunciation');
  }
}

PlacementQuestionResponseDto _questionDto() {
  return const PlacementQuestionResponseDto(
    sessionId: 91,
    questionId: 11,
    questionIndex: 1,
    totalQuestions: 12,
    cefrLevel: 'A2',
    skill: 'GRAMMAR',
    questionType: 'MULTIPLE_CHOICE',
    timeoutSeconds: 30,
    content: <String, dynamic>{
      'question': 'Choose the correct answer.',
      'options': <String>['went', 'goed'],
    },
  );
}
