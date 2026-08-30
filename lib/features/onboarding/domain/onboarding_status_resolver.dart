import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_destination.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';

final class OnboardingStatusResolver {
  const OnboardingStatusResolver(this._repository);

  final OnboardingRepository _repository;

  Future<Result<OnboardingDestination>> resolve() async {
    final result = await _repository.getStatus();
    return result.fold(
      onSuccess: (status) =>
          Result<OnboardingDestination>.success(_destinationFor(status)),
      onFailure: Result<OnboardingDestination>.failure,
    );
  }

  OnboardingDestination _destinationFor(OnboardingStatus status) {
    if (_isInternallyInconsistent(status)) {
      return _unsupported(status, 'Inconsistent onboarding status.');
    }
    final nextStepKind = status.nextStep.kind;
    final rawNextStep = status.nextStep.rawValue;
    if (status.onboardingCompleted &&
        nextStepKind == OnboardingStepKind.complete) {
      return OnboardingDestination(
        kind: OnboardingDestinationKind.mainApp,
        status: status,
      );
    }
    if (!status.placementTestCompleted && rawNextStep == 'PLACEMENT_TEST') {
      return OnboardingDestination(
        kind: OnboardingDestinationKind.placementIntro,
        status: status,
      );
    }
    if (status.placementTestCompleted &&
        !status.goalSurveyCompleted &&
        rawNextStep == 'GOAL_SURVEY') {
      return OnboardingDestination(
        kind: OnboardingDestinationKind.goalSurvey,
        status: status,
      );
    }
    if (status.placementTestCompleted &&
        status.goalSurveyCompleted &&
        !status.settingsCompleted &&
        rawNextStep == 'SETTINGS') {
      return OnboardingDestination(
        kind: OnboardingDestinationKind.settings,
        status: status,
      );
    }
    if (status.placementTestCompleted &&
        status.goalSurveyCompleted &&
        status.settingsCompleted &&
        nextStepKind == OnboardingStepKind.complete) {
      return OnboardingDestination(
        kind: OnboardingDestinationKind.completionPending,
        status: status,
      );
    }
    return _unsupported(status, 'Unsupported onboarding next step.');
  }

  bool _isInternallyInconsistent(OnboardingStatus status) {
    if (status.goalSurveyCompleted && !status.placementTestCompleted) {
      return true;
    }
    if (status.settingsCompleted &&
        (!status.placementTestCompleted || !status.goalSurveyCompleted)) {
      return true;
    }
    if (status.onboardingCompleted) {
      return !status.placementTestCompleted ||
          !status.goalSurveyCompleted ||
          !status.settingsCompleted;
    }
    return false;
  }

  OnboardingDestination _unsupported(OnboardingStatus status, String message) {
    return OnboardingDestination(
      kind: OnboardingDestinationKind.unsupported,
      status: status,
      failure: AppFailure(
        code: AppErrorCode.parsing,
        message: message,
        cause: status,
      ),
    );
  }
}
