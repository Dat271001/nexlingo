import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';

abstract interface class GoalSurveyRepository {
  Future<Result<void>> submitGoalSurvey(GoalSurveySubmission submission);
}
