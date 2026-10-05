import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/goal_survey/data/goal_survey_repository_impl.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';
import 'package:nexlingo/features/onboarding/data/data_sources/onboarding_remote_data_source.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';

void main() {
  test('serializes every supported goal and skill to backend codes', () {
    for (final goal in LearningGoal.values) {
      for (final skill in FocusSkill.values) {
        final json = GoalSurveyRequestDto.fromDomain(
          GoalSurveySubmission(
            learningGoal: goal,
            focusSkills: [skill],
            preferredEnvironment: 'guided',
            previousExperience: 'basic',
            otherGoalText: 'An optional personal goal',
          ),
        ).toJson();
        expect(json['learningGoal'], goal.name.toUpperCase());
        expect(json['focusSkills'], [skill.name.toUpperCase()]);
        expect(json['otherGoalText'], 'An optional personal goal');
        expect(json.containsKey('learningPurpose'), false);
        expect(json.containsKey('dailyStudyMinutes'), false);
      }
    }
  });
  test('repository sends typed payload once without a status read', () async {
    final remote = _FakeGoalSurveyRemoteDataSource();
    final repository = GoalSurveyRepositoryImpl(remoteDataSource: remote);
    final result = await repository.submitGoalSurvey(
      const GoalSurveySubmission(
        learningGoal: LearningGoal.work,
        focusSkills: [FocusSkill.speaking, FocusSkill.listening],
        dailyStudyMinutes: 20,
        preferredEnvironment: 'mobile',
        previousExperience: 'beginner',
      ),
    );
    expect(result, isA<Success<void>>());
    expect(remote.submitGoalSurveyCalls, 1);
    expect(remote.statusCalls, 0);
    expect(remote.lastGoalSurveyRequest?.toJson(), {
      'learningGoal': 'WORK',
      'focusSkills': ['SPEAKING', 'LISTENING'],
      'dailyStudyMinutes': 20,
      'preferredEnvironment': 'mobile',
      'previousExperience': 'beginner',
    });
  });
  test('invalid skills, minutes and custom text never reach HTTP', () async {
    for (final skills in <List<FocusSkill>>[
      [],
      [FocusSkill.reading, FocusSkill.reading],
      FocusSkill.values,
    ]) {
      final remote = _FakeGoalSurveyRemoteDataSource();
      final result = await GoalSurveyRepositoryImpl(remoteDataSource: remote)
          .submitGoalSurvey(
            GoalSurveySubmission(
              learningGoal: LearningGoal.general,
              focusSkills: skills,
              preferredEnvironment: 'guided',
              previousExperience: 'basic',
            ),
          );
      expect(result.failureOrNull?.code, AppErrorCode.validation);
      expect(remote.submitGoalSurveyCalls, 0);
    }
    for (final minutes in [4, 121]) {
      expect(
        GoalSurveySubmission(
          learningGoal: LearningGoal.general,
          focusSkills: const [FocusSkill.reading],
          dailyStudyMinutes: minutes,
          preferredEnvironment: 'guided',
          previousExperience: 'basic',
        ).isValid,
        false,
      );
    }
    expect(
      GoalSurveySubmission(
        learningGoal: LearningGoal.general,
        focusSkills: const [FocusSkill.reading],
        otherGoalText: 'a' * 201,
        preferredEnvironment: 'guided',
        previousExperience: 'basic',
      ).isValid,
      false,
    );
  });
}

final class _FakeGoalSurveyRemoteDataSource
    implements OnboardingRemoteDataSource {
  @override
  Future<RoadmapGenerationStatusDto> getRoadmapStatus() async =>
      const RoadmapGenerationStatusDto(status: 'PROCESSING');
  @override
  Future<RoadmapProgressDto> getRoadmapProgress() async =>
      const RoadmapProgressDto();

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
