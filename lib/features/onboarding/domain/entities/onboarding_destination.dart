import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';

enum OnboardingDestinationKind {
  placementIntro,
  placementResume,
  goalSurvey,
  settings,
  completionPending,
  mainApp,
  unsupported,
}

final class OnboardingDestination {
  const OnboardingDestination({
    required this.kind,
    required this.status,
    this.failure,
  });

  final OnboardingDestinationKind kind;
  final OnboardingStatus status;
  final AppFailure? failure;
}
