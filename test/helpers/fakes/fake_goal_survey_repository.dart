import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_submissions.dart';

final class FakeGoalSurveyRepository implements GoalSurveyRepository {
  FakeGoalSurveyRepository({Result<void>? submitResult})
    : _submitResult = submitResult;

  final Result<void>? _submitResult;

  int submitCallCount = 0;
  GoalSurveySubmission? lastSubmission;

  @override
  Future<Result<void>> submitGoalSurvey(GoalSurveySubmission submission) async {
    submitCallCount += 1;
    lastSubmission = submission;
    return _submitResult ?? const Result<void>.success(null);
  }
}
