enum LearningGoal { communication, work, travel, exam, general }

enum FocusSkill {
  vocabulary,
  speaking,
  pronunciation,
  reading,
  listening,
  grammar,
}

final class GoalSurveySubmission {
  const GoalSurveySubmission({
    required this.learningGoal,
    required this.focusSkills,
    this.dailyStudyMinutes,
    required this.preferredEnvironment,
    required this.previousExperience,
    this.otherGoalText,
  });

  final LearningGoal learningGoal;
  final List<FocusSkill> focusSkills;
  final String? otherGoalText;
  final int? dailyStudyMinutes;
  final String preferredEnvironment;
  final String previousExperience;

  bool get isValid =>
      focusSkills.isNotEmpty &&
      focusSkills.length <= 3 &&
      focusSkills.toSet().length == focusSkills.length &&
      (dailyStudyMinutes == null ||
          (dailyStudyMinutes! >= 5 && dailyStudyMinutes! <= 120)) &&
      (otherGoalText?.length ?? 0) <= 200 &&
      preferredEnvironment.trim().isNotEmpty &&
      previousExperience.trim().isNotEmpty;
}
