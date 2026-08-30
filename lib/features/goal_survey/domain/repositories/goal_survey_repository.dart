import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_submissions.dart';

abstract interface class GoalSurveyRepository {
  Future<Result<void>> submitGoalSurvey(GoalSurveySubmission submission);
}
