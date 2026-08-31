import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';
import 'package:nexlingo/features/goal_survey/domain/goal_survey_option_catalog.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/onboarding/data/data_sources/onboarding_remote_data_source.dart';
import 'package:nexlingo/features/onboarding/data/dto/onboarding_dtos.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_api_envelopes.dart';

final class GoalSurveyRepositoryImpl implements GoalSurveyRepository {
  const GoalSurveyRepositoryImpl({
    required OnboardingRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final OnboardingRemoteDataSource _remoteDataSource;

  @override
  Future<Result<void>> submitGoalSurvey(GoalSurveySubmission submission) {
    if (submission.focusSkills.length >
        GoalSurveyOptionCatalog.maxFocusSkills) {
      return Future<Result<void>>.value(
        const Result<void>.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Choose up to 5 focus skills.',
          ),
        ),
      );
    }
    return _mapGoalSurveyCall(
      () => _remoteDataSource.submitGoalSurvey(
        GoalSurveyRequestDto(
          learningPurpose: submission.learningPurpose,
          focusSkills: submission.focusSkills,
          dailyStudyMinutes: submission.dailyStudyMinutes,
          preferredEnvironment: submission.preferredEnvironment,
          previousExperience: submission.previousExperience,
        ),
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
    return Result<T>.failure(ExceptionMapper.toFailure(error));
  }
}
