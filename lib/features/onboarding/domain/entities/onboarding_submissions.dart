export 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';

final class OnboardingSettingsSubmission {
  const OnboardingSettingsSubmission({
    required this.dailyGoalXp,
    this.reminderTime,
  });

  final int dailyGoalXp;
  final String? reminderTime;
}
