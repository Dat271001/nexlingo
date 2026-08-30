import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';

enum AccountSetupDestinationKind {
  placementIntro,
  placementResume,
  goalSurvey,
  settings,
  completionPending,
  mainApp,
  unsupported,
}

final class AccountSetupDestination {
  const AccountSetupDestination({
    required this.kind,
    this.status,
    this.failure,
    this.fromCompleteCache = false,
  });

  final AccountSetupDestinationKind kind;
  final OnboardingStatus? status;
  final AppFailure? failure;
  final bool fromCompleteCache;
}
