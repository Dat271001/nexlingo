import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';

enum AccountSetupDestinationKind {
  placementIntro,
  placementResume,
  goalSurvey,
  settings,
  completionPending,
  roadmapWaiting,
  roadmapFailed,
  mainApp,
  unsupported,
}

final class AccountSetupDestination {
  const AccountSetupDestination({
    required this.kind,
    this.status,
    this.failure,
    this.isRefreshing = false,
    this.isMutating = false,
    this.needsStatusRefresh = false,
    this.roadmap,
    this.roadmapRetryAfterMs,
  });

  final AccountSetupDestinationKind kind;
  final OnboardingStatus? status;
  final AppFailure? failure;
  final bool isRefreshing;
  final bool isMutating;
  final bool needsStatusRefresh;
  final OnboardingRoadmap? roadmap;
  final int? roadmapRetryAfterMs;

  bool get isBusy => isRefreshing || isMutating;

  AccountSetupDestination withActivity({
    bool refreshing = false,
    bool mutating = false,
    bool? needsStatusRefresh,
    AppFailure? failure,
  }) => AccountSetupDestination(
    kind: kind,
    status: status,
    isRefreshing: refreshing,
    isMutating: mutating,
    needsStatusRefresh: needsStatusRefresh ?? this.needsStatusRefresh,
    roadmap: roadmap,
    roadmapRetryAfterMs: roadmapRetryAfterMs,
    failure: failure,
  );
}
