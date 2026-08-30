import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/goal_survey/data/goal_survey_repository_impl.dart';
import 'package:nexlingo/features/onboarding/data/data_sources/onboarding_remote_data_source.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_submissions.dart';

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
  });
}

final class _FakeGoalSurveyRemoteDataSource
    implements OnboardingRemoteDataSource {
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
  Future<PronunciationScoreResultDto> submitPronunciationAnswer({
    required int sessionId,
    required int questionId,
    required String word,
    required int wordIndex,
    required MultipartFile audioFile,
  }) async {
    return const PronunciationScoreResultDto();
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
