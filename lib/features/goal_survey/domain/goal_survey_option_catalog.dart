import 'entities/goal_survey_submission.dart';

final class GoalSurveyOption<T> {
  const GoalSurveyOption({required this.value, required this.labelKey});

  final T value;
  String get code => value is Enum ? (value as Enum).name : value.toString();
  final GoalSurveyOptionLabelKey labelKey;
}

enum GoalSurveyOptionLabelKey {
  learningPurposeDailyCommunication,
  learningPurposeCareer,
  learningPurposeTravel,
  learningPurposeStudyExam,
  learningPurposeSelfImprovement,
  focusSkillSpeaking,
  focusSkillListening,
  focusSkillPronunciation,
  focusSkillVocabulary,
  focusSkillGrammar,
  focusSkillReading,
  preferredEnvironmentMobile,
  preferredEnvironmentGuided,
  preferredEnvironmentPracticeFirst,
  preferredEnvironmentBalanced,
  previousExperienceBeginner,
  previousExperienceBasic,
  previousExperienceIntermediate,
  previousExperienceReturning,
}

abstract final class GoalSurveyOptionCatalog {
  static const int maxFocusSkills = 3;

  static const List<GoalSurveyOption<LearningGoal>> learningPurposes = [
    GoalSurveyOption(
      value: LearningGoal.communication,
      labelKey: GoalSurveyOptionLabelKey.learningPurposeDailyCommunication,
    ),
    GoalSurveyOption(
      value: LearningGoal.work,
      labelKey: GoalSurveyOptionLabelKey.learningPurposeCareer,
    ),
    GoalSurveyOption(
      value: LearningGoal.travel,
      labelKey: GoalSurveyOptionLabelKey.learningPurposeTravel,
    ),
    GoalSurveyOption(
      value: LearningGoal.exam,
      labelKey: GoalSurveyOptionLabelKey.learningPurposeStudyExam,
    ),
    GoalSurveyOption(
      value: LearningGoal.general,
      labelKey: GoalSurveyOptionLabelKey.learningPurposeSelfImprovement,
    ),
  ];

  static const List<GoalSurveyOption<FocusSkill>> focusSkills = [
    GoalSurveyOption(
      value: FocusSkill.speaking,
      labelKey: GoalSurveyOptionLabelKey.focusSkillSpeaking,
    ),
    GoalSurveyOption(
      value: FocusSkill.listening,
      labelKey: GoalSurveyOptionLabelKey.focusSkillListening,
    ),
    GoalSurveyOption(
      value: FocusSkill.pronunciation,
      labelKey: GoalSurveyOptionLabelKey.focusSkillPronunciation,
    ),
    GoalSurveyOption(
      value: FocusSkill.vocabulary,
      labelKey: GoalSurveyOptionLabelKey.focusSkillVocabulary,
    ),
    GoalSurveyOption(
      value: FocusSkill.grammar,
      labelKey: GoalSurveyOptionLabelKey.focusSkillGrammar,
    ),
    GoalSurveyOption(
      value: FocusSkill.reading,
      labelKey: GoalSurveyOptionLabelKey.focusSkillReading,
    ),
  ];

  static const List<GoalSurveyOption<String>> preferredEnvironments = [
    GoalSurveyOption(
      value: 'mobile',
      labelKey: GoalSurveyOptionLabelKey.preferredEnvironmentMobile,
    ),
    GoalSurveyOption(
      value: 'guided',
      labelKey: GoalSurveyOptionLabelKey.preferredEnvironmentGuided,
    ),
    GoalSurveyOption(
      value: 'practice_first',
      labelKey: GoalSurveyOptionLabelKey.preferredEnvironmentPracticeFirst,
    ),
    GoalSurveyOption(
      value: 'balanced',
      labelKey: GoalSurveyOptionLabelKey.preferredEnvironmentBalanced,
    ),
  ];

  static const List<GoalSurveyOption<String>> previousExperiences = [
    GoalSurveyOption(
      value: 'beginner',
      labelKey: GoalSurveyOptionLabelKey.previousExperienceBeginner,
    ),
    GoalSurveyOption(
      value: 'basic',
      labelKey: GoalSurveyOptionLabelKey.previousExperienceBasic,
    ),
    GoalSurveyOption(
      value: 'intermediate',
      labelKey: GoalSurveyOptionLabelKey.previousExperienceIntermediate,
    ),
    GoalSurveyOption(
      value: 'returning',
      labelKey: GoalSurveyOptionLabelKey.previousExperienceReturning,
    ),
  ];

  static const List<int> dailyStudyMinutes = <int>[10, 20, 30, 45, 60];
}
