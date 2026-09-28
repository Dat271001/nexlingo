import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_submissions.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_question.dart';
import 'package:nexlingo/features/placement_test/domain/entities/placement_result.dart';

abstract interface class OnboardingRepository {
  Future<Result<OnboardingStatus>> getStatus();

  Future<Result<OnboardingRoadmap>> getRoadmap();

  Future<Result<void>> retryRoadmap();

  Future<Result<PlacementQuestion>> startPlacementTest();

  Future<Result<PlacementQuestion>> getNextQuestion(int sessionId);

  Future<Result<PlacementQuestion>> submitPlacementAnswer(
    PlacementAnswerSubmission submission,
  );

  Future<Result<PlacementQuestion>> submitPlacementPronunciationAnswer(
    PlacementPronunciationSubmission submission,
  );

  Future<Result<PlacementResult>> completePlacementTest(int sessionId);

  Future<Result<PlacementResult>> getPlacementResult();

  Future<Result<void>> submitGoalSurvey(GoalSurveySubmission submission);

  Future<Result<void>> saveSettings(OnboardingSettingsSubmission submission);

  Future<Result<void>> completeOnboarding();
}
