final class GoalSurveySubmission {
  const GoalSurveySubmission({
    required this.learningPurpose,
    required this.focusSkills,
    required this.dailyStudyMinutes,
    required this.preferredEnvironment,
    required this.previousExperience,
  });

  final String learningPurpose;
  final List<String> focusSkills;
  final int? dailyStudyMinutes;
  final String preferredEnvironment;
  final String previousExperience;
}

final class OnboardingSettingsSubmission {
  const OnboardingSettingsSubmission({
    required this.dailyGoalXp,
    this.reminderTime,
  });

  final int dailyGoalXp;
  final String? reminderTime;
}
