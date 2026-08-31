final class GoalSurveyOption {
  const GoalSurveyOption({required this.code, required this.labelKey});

  final String code;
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
  focusSkillWriting,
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
  static const int maxFocusSkills = 5;

  static const List<GoalSurveyOption> learningPurposes = <GoalSurveyOption>[
    GoalSurveyOption(
      code: 'daily_communication',
      labelKey: GoalSurveyOptionLabelKey.learningPurposeDailyCommunication,
    ),
    GoalSurveyOption(
      code: 'career',
      labelKey: GoalSurveyOptionLabelKey.learningPurposeCareer,
    ),
    GoalSurveyOption(
      code: 'travel',
      labelKey: GoalSurveyOptionLabelKey.learningPurposeTravel,
    ),
    GoalSurveyOption(
      code: 'study_exam',
      labelKey: GoalSurveyOptionLabelKey.learningPurposeStudyExam,
    ),
    GoalSurveyOption(
      code: 'self_improvement',
      labelKey: GoalSurveyOptionLabelKey.learningPurposeSelfImprovement,
    ),
  ];

  static const List<GoalSurveyOption> focusSkills = <GoalSurveyOption>[
    GoalSurveyOption(
      code: 'speaking',
      labelKey: GoalSurveyOptionLabelKey.focusSkillSpeaking,
    ),
    GoalSurveyOption(
      code: 'listening',
      labelKey: GoalSurveyOptionLabelKey.focusSkillListening,
    ),
    GoalSurveyOption(
      code: 'pronunciation',
      labelKey: GoalSurveyOptionLabelKey.focusSkillPronunciation,
    ),
    GoalSurveyOption(
      code: 'vocabulary',
      labelKey: GoalSurveyOptionLabelKey.focusSkillVocabulary,
    ),
    GoalSurveyOption(
      code: 'grammar',
      labelKey: GoalSurveyOptionLabelKey.focusSkillGrammar,
    ),
    GoalSurveyOption(
      code: 'reading',
      labelKey: GoalSurveyOptionLabelKey.focusSkillReading,
    ),
    GoalSurveyOption(
      code: 'writing',
      labelKey: GoalSurveyOptionLabelKey.focusSkillWriting,
    ),
  ];

  static const List<GoalSurveyOption> preferredEnvironments =
      <GoalSurveyOption>[
        GoalSurveyOption(
          code: 'mobile',
          labelKey: GoalSurveyOptionLabelKey.preferredEnvironmentMobile,
        ),
        GoalSurveyOption(
          code: 'guided',
          labelKey: GoalSurveyOptionLabelKey.preferredEnvironmentGuided,
        ),
        GoalSurveyOption(
          code: 'practice_first',
          labelKey: GoalSurveyOptionLabelKey.preferredEnvironmentPracticeFirst,
        ),
        GoalSurveyOption(
          code: 'balanced',
          labelKey: GoalSurveyOptionLabelKey.preferredEnvironmentBalanced,
        ),
      ];

  static const List<GoalSurveyOption> previousExperiences = <GoalSurveyOption>[
    GoalSurveyOption(
      code: 'beginner',
      labelKey: GoalSurveyOptionLabelKey.previousExperienceBeginner,
    ),
    GoalSurveyOption(
      code: 'basic',
      labelKey: GoalSurveyOptionLabelKey.previousExperienceBasic,
    ),
    GoalSurveyOption(
      code: 'intermediate',
      labelKey: GoalSurveyOptionLabelKey.previousExperienceIntermediate,
    ),
    GoalSurveyOption(
      code: 'returning',
      labelKey: GoalSurveyOptionLabelKey.previousExperienceReturning,
    ),
  ];

  static const List<int> dailyStudyMinutes = <int>[10, 20, 30, 45, 60];
}
