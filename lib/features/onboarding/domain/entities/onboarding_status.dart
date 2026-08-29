enum OnboardingStepKind {
  placementTest,
  goalSurvey,
  settings,
  roadmap,
  complete,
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
  final bool roadmapGenerated;
}

OnboardingStepKind _kindFromRaw(String? rawValue) {
  final normalized = (rawValue ?? '').toLowerCase().replaceAll(
    RegExp('[^a-z0-9]'),
    '',
  );
  if (normalized.contains('placement')) {
    return OnboardingStepKind.placementTest;
  }
  if (normalized.contains('goal') || normalized.contains('survey')) {
    return OnboardingStepKind.goalSurvey;
  }
  if (normalized.contains('setting') || normalized.contains('preference')) {
    return OnboardingStepKind.settings;
  }
  if (normalized.contains('roadmap')) {
    return OnboardingStepKind.roadmap;
  }
  if (normalized.contains('complete') || normalized.contains('done')) {
    return OnboardingStepKind.complete;
  }
  return OnboardingStepKind.unknown;
}
