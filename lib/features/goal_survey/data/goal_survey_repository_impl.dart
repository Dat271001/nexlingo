import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/onboarding/data/data_sources/onboarding_remote_data_source.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_api_envelopes.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_failure_mapper.dart';

final class GoalSurveyRepositoryImpl implements GoalSurveyRepository {
  const GoalSurveyRepositoryImpl({
    required OnboardingRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final OnboardingRemoteDataSource _remoteDataSource;

  @override
  Future<Result<void>> submitGoalSurvey(GoalSurveySubmission submission) {
    if (!submission.isValid) {
      return Future<Result<void>>.value(
        const Result<void>.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Invalid goal survey payload.',
          ),
        ),
      );
    }
    return _mapGoalSurveyCall(
      () => _remoteDataSource.submitGoalSurvey(
        GoalSurveyRequestDto.fromDomain(submission),
      ),
    );
  }
}

Future<Result<T>> _mapGoalSurveyCall<T>(Future<T> Function() action) async {
  try {
    return Result<T>.success(await action());
  } on OnboardingApiResponseContractException catch (error) {
    return Result<T>.failure(
      AppFailure(
        code: AppErrorCode.parsing,
        message: 'Response data could not be parsed',
        cause: error,
      ),
    );
  } catch (error) {
    return Result<T>.failure(mapOnboardingFailure(error));
  }
}
