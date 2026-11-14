enum OnboardingStepKind {
  placementTest,
  goalSurvey,
  settings,
  roadmapGenerating,
  roadmapFailed,
  complete,
  completed,
  unknown,
}

final class OnboardingStep {
  const OnboardingStep({required this.rawValue, required this.kind});

  factory OnboardingStep.fromRaw(String? rawValue) {
    return OnboardingStep(rawValue: rawValue, kind: _kindFromRaw(rawValue));
  }

  final String? rawValue;
  final OnboardingStepKind kind;
}

final class OnboardingStatus {
  const OnboardingStatus({
    required this.goalSurveyCompleted,
    required this.placementTestCompleted,
    required this.settingsCompleted,
    required this.onboardingCompleted,
    required this.nextStep,
    required this.stepNumber,
    required this.totalSteps,
    required this.userName,
    required this.placementCefrLevel,
    required this.dailyGoalXp,
    required this.roadmapGenerated,
    this.roadmapStatus,
    this.roadmapRetryAfterMs,
    this.activePlacementSessionId,
    this.dailyGoalOptions = const [],
  });

  final bool goalSurveyCompleted;
  final bool placementTestCompleted;
  final bool settingsCompleted;
  final bool onboardingCompleted;
  final OnboardingStep nextStep;
  final int? stepNumber;
  final int? totalSteps;
  final String? userName;
  final String? placementCefrLevel;
  final int? dailyGoalXp;
  final List<int> dailyGoalOptions;
  final bool roadmapGenerated;
  final String? roadmapStatus;
  final int? roadmapRetryAfterMs;
  final int? activePlacementSessionId;
}

OnboardingStepKind _kindFromRaw(String? rawValue) {
  return switch (rawValue?.trim().toUpperCase()) {
    'GOAL_SURVEY' => OnboardingStepKind.goalSurvey,
    'PLACEMENT_TEST' => OnboardingStepKind.placementTest,
    'ROADMAP_GENERATING' => OnboardingStepKind.roadmapGenerating,
    'ROADMAP_FAILED' => OnboardingStepKind.roadmapFailed,
    'SETTINGS' => OnboardingStepKind.settings,
    'COMPLETE' => OnboardingStepKind.complete,
    'COMPLETED' => OnboardingStepKind.completed,
    _ => OnboardingStepKind.unknown,
  };
}
