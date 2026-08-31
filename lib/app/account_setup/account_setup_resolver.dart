import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_destination.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';

final class AccountSetupResolver {
  const AccountSetupResolver({
    required OnboardingRepository repository,
    required AccountSetupCache cache,
  }) : _repository = repository,
       _cache = cache;

  final OnboardingRepository _repository;
  final AccountSetupCache _cache;

  Future<Result<AccountSetupDestination>> resolve(
    AuthenticatedUser user,
  ) async {
    final accountKey = AccountSetupCache.accountKeyFor(user);
    final cached = accountKey == null ? null : await _cache.read(accountKey);
    if (cached != null && cached.isHomeFastPathEligible) {
      return const Result<AccountSetupDestination>.success(
        AccountSetupDestination(
          kind: AccountSetupDestinationKind.mainApp,
          fromCompleteCache: true,
        ),
      );
    }
    return revalidate(user);
  }

  Future<Result<AccountSetupDestination>> revalidate(
    AuthenticatedUser user,
  ) async {
    final result = await _repository.getStatus();
    switch (result) {
      case Success<OnboardingStatus>(:final data):
        final status = data;
        await _writeStatusEvidence(user, status);
        return Result<AccountSetupDestination>.success(_destinationFor(status));
      case Failure<OnboardingStatus>(:final failure):
        return Result<AccountSetupDestination>.failure(failure);
    }
  }

  Future<void> _writeStatusEvidence(
    AuthenticatedUser user,
    OnboardingStatus status,
  ) async {
    final accountKey = AccountSetupCache.accountKeyFor(user);
    if (accountKey == null) return;
    final existing = await _cache.read(accountKey);
    await _cache.write(
      accountKey,
      AccountSetupSnapshot(
        backendOnboardingCompleted: status.onboardingCompleted,
        placementCompleted: status.placementTestCompleted,
        goalCompleted: status.goalSurveyCompleted,
        settingsCompleted: status.settingsCompleted,
        completionAcknowledged:
            existing?.completionAcknowledged == true &&
            status.onboardingCompleted,
        cachedAt: DateTime.now().toUtc(),
      ),
    );
  }

  AccountSetupDestination _destinationFor(OnboardingStatus status) {
    if (_isInternallyInconsistent(status)) {
      return _unsupported(status, 'Inconsistent onboarding status.');
    }
    final rawNextStep = status.nextStep.rawValue;
    if (status.onboardingCompleted &&
        status.placementTestCompleted &&
        status.goalSurveyCompleted &&
        status.settingsCompleted &&
        status.nextStep.kind == OnboardingStepKind.complete) {
      return AccountSetupDestination(
        kind: AccountSetupDestinationKind.completionPending,
        status: status,
      );
    }
    if (!status.placementTestCompleted && rawNextStep == 'PLACEMENT_TEST') {
      return _unsupported(
        status,
        'Ambiguous placement state: backend did not identify not-started or in-progress placement.',
      );
    }
    if (!status.placementTestCompleted &&
        !status.goalSurveyCompleted &&
        rawNextStep == 'GOAL_SURVEY') {
      return AccountSetupDestination(
        kind: AccountSetupDestinationKind.placementIntro,
        status: status,
      );
    }
    if (status.placementTestCompleted &&
        !status.goalSurveyCompleted &&
        rawNextStep == 'GOAL_SURVEY') {
      return AccountSetupDestination(
        kind: AccountSetupDestinationKind.goalSurvey,
        status: status,
      );
    }
    if (status.placementTestCompleted &&
        status.goalSurveyCompleted &&
        !status.settingsCompleted &&
        rawNextStep == 'SETTINGS') {
      return AccountSetupDestination(
        kind: AccountSetupDestinationKind.settings,
        status: status,
      );
    }
    if (status.placementTestCompleted &&
        status.goalSurveyCompleted &&
        status.settingsCompleted &&
        status.nextStep.kind == OnboardingStepKind.complete) {
      return AccountSetupDestination(
        kind: AccountSetupDestinationKind.completionPending,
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

  AccountSetupDestination _unsupported(
    OnboardingStatus status,
    String message,
  ) {
    return AccountSetupDestination(
      kind: AccountSetupDestinationKind.unsupported,
      status: status,
      failure: AppFailure(
        code: AppErrorCode.parsing,
        message: message,
        cause: status,
      ),
    );
  }
}
