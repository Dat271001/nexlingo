// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OnboardingStatusResponseDto _$OnboardingStatusResponseDtoFromJson(
  Map<String, dynamic> json,
) => OnboardingStatusResponseDto(
  goalSurveyCompleted: json['goalSurveyCompleted'] as bool,
  placementTestCompleted: json['placementTestCompleted'] as bool,
  settingsCompleted: json['settingsCompleted'] as bool,
  onboardingCompleted: json['onboardingCompleted'] as bool,
  nextStep: json['nextStep'] as String?,
  stepNumber: (json['stepNumber'] as num?)?.toInt(),
  totalSteps: (json['totalSteps'] as num?)?.toInt(),
  userName: json['userName'] as String?,
  placementCefrLevel: json['placementCefrLevel'] as String?,
  dailyGoalXp: (json['dailyGoalXp'] as num?)?.toInt(),
  roadmapGenerated: json['roadmapGenerated'] as bool?,
);

Map<String, dynamic> _$OnboardingStatusResponseDtoToJson(
  OnboardingStatusResponseDto instance,
) => <String, dynamic>{
  'goalSurveyCompleted': instance.goalSurveyCompleted,
  'placementTestCompleted': instance.placementTestCompleted,
  'settingsCompleted': instance.settingsCompleted,
  'onboardingCompleted': instance.onboardingCompleted,
  'nextStep': instance.nextStep,
  'stepNumber': instance.stepNumber,
  'totalSteps': instance.totalSteps,
  'userName': instance.userName,
  'placementCefrLevel': instance.placementCefrLevel,
  'dailyGoalXp': instance.dailyGoalXp,
  'roadmapGenerated': instance.roadmapGenerated,
};

PlacementQuestionResponseDto _$PlacementQuestionResponseDtoFromJson(
  Map<String, dynamic> json,
) => PlacementQuestionResponseDto(
  sessionId: (json['sessionId'] as num?)?.toInt(),
  submittedQuestionId: (json['submittedQuestionId'] as num?)?.toInt(),
  sessionStatus: json['sessionStatus'] as String?,
  questionId: (json['questionId'] as num?)?.toInt(),
  questionIndex: (json['questionIndex'] as num?)?.toInt(),
  totalQuestions: (json['totalQuestions'] as num?)?.toInt(),
  cefrLevel: json['cefrLevel'] as String?,
  skill: json['skill'] as String?,
  questionType: json['questionType'] as String?,
  timeoutSeconds: (json['timeoutSeconds'] as num?)?.toInt(),
  content: json['content'] as Map<String, dynamic>?,
  placementResult: json['placementResult'] == null
      ? null
      : PlacementResultResponseDto.fromJson(
          json['placementResult'] as Map<String, dynamic>,
        ),
  previousAnswerCorrect: json['previousAnswerCorrect'] as bool?,
  previousCorrectAnswer: json['previousCorrectAnswer'] as String?,
  previousExplanation: json['previousExplanation'] as String?,
  testCompleted: json['testCompleted'] as bool?,
);

Map<String, dynamic> _$PlacementQuestionResponseDtoToJson(
  PlacementQuestionResponseDto instance,
) => <String, dynamic>{
  'sessionId': instance.sessionId,
  'submittedQuestionId': instance.submittedQuestionId,
  'sessionStatus': instance.sessionStatus,
  'questionId': instance.questionId,
  'questionIndex': instance.questionIndex,
  'totalQuestions': instance.totalQuestions,
  'cefrLevel': instance.cefrLevel,
  'skill': instance.skill,
  'questionType': instance.questionType,
  'timeoutSeconds': instance.timeoutSeconds,
  'content': instance.content,
  'placementResult': instance.placementResult,
  'previousAnswerCorrect': instance.previousAnswerCorrect,
  'previousCorrectAnswer': instance.previousCorrectAnswer,
  'previousExplanation': instance.previousExplanation,
  'testCompleted': instance.testCompleted,
};

PlacementAnswerRequestDto _$PlacementAnswerRequestDtoFromJson(
  Map<String, dynamic> json,
) => PlacementAnswerRequestDto(
  sessionId: (json['sessionId'] as num).toInt(),
  questionId: (json['questionId'] as num).toInt(),
  answerGiven: json['answerGiven'] as String?,
  timeSpentMs: (json['timeSpentMs'] as num?)?.toInt(),
);

Map<String, dynamic> _$PlacementAnswerRequestDtoToJson(
  PlacementAnswerRequestDto instance,
) => <String, dynamic>{
  'sessionId': instance.sessionId,
  'questionId': instance.questionId,
  'answerGiven': ?instance.answerGiven,
  'timeSpentMs': ?instance.timeSpentMs,
};

PlacementResultResponseDto _$PlacementResultResponseDtoFromJson(
  Map<String, dynamic> json,
) => PlacementResultResponseDto(
  cefrLevel: json['cefrLevel'] as String?,
  totalQuestions: (json['totalQuestions'] as num?)?.toInt(),
  correctAnswers: (json['correctAnswers'] as num?)?.toInt(),
  vocabScore: (json['vocabScore'] as num?)?.toInt(),
  grammarScore: (json['grammarScore'] as num?)?.toInt(),
  readingScore: (json['readingScore'] as num?)?.toInt(),
  listeningScore: (json['listeningScore'] as num?)?.toInt(),
  pronunciationScore: (json['pronunciationScore'] as num?)?.toInt(),
  radarChartData: (json['radarChartData'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, (e as num).toInt()),
  ),
  message: json['message'] as String?,
  cefrDescription: json['cefrDescription'] as String?,
  strengths: (json['strengths'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  weaknesses: (json['weaknesses'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  roadmapGenerated: json['roadmapGenerated'] as bool?,
  suggestedModules: (json['suggestedModules'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  diagnosticTips: (json['diagnosticTips'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$PlacementResultResponseDtoToJson(
  PlacementResultResponseDto instance,
) => <String, dynamic>{
  'cefrLevel': instance.cefrLevel,
  'totalQuestions': instance.totalQuestions,
  'correctAnswers': instance.correctAnswers,
  'vocabScore': instance.vocabScore,
  'grammarScore': instance.grammarScore,
  'readingScore': instance.readingScore,
  'listeningScore': instance.listeningScore,
  'pronunciationScore': instance.pronunciationScore,
  'radarChartData': instance.radarChartData,
  'message': instance.message,
  'cefrDescription': instance.cefrDescription,
  'strengths': instance.strengths,
  'weaknesses': instance.weaknesses,
  'roadmapGenerated': instance.roadmapGenerated,
  'suggestedModules': instance.suggestedModules,
  'diagnosticTips': instance.diagnosticTips,
};

PronunciationScoreResultDto _$PronunciationScoreResultDtoFromJson(
  Map<String, dynamic> json,
) => PronunciationScoreResultDto(
  word: json['word'] as String?,
  overallScore: (json['overallScore'] as num?)?.toInt(),
  accuracyScore: (json['accuracyScore'] as num?)?.toInt(),
  fluencyScore: (json['fluencyScore'] as num?)?.toInt(),
  completenessScore: (json['completenessScore'] as num?)?.toInt(),
  scoreColor: json['scoreColor'] as String?,
  status: json['status'] as String?,
);

Map<String, dynamic> _$PronunciationScoreResultDtoToJson(
  PronunciationScoreResultDto instance,
) => <String, dynamic>{
  'word': instance.word,
  'overallScore': instance.overallScore,
  'accuracyScore': instance.accuracyScore,
  'fluencyScore': instance.fluencyScore,
  'completenessScore': instance.completenessScore,
  'scoreColor': instance.scoreColor,
  'status': instance.status,
};

GoalSurveyRequestDto _$GoalSurveyRequestDtoFromJson(
  Map<String, dynamic> json,
) => GoalSurveyRequestDto(
  learningPurpose: json['learningPurpose'] as String,
  focusSkills: (json['focusSkills'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  dailyStudyMinutes: (json['dailyStudyMinutes'] as num?)?.toInt(),
  preferredEnvironment: json['preferredEnvironment'] as String,
  previousExperience: json['previousExperience'] as String,
);

Map<String, dynamic> _$GoalSurveyRequestDtoToJson(
  GoalSurveyRequestDto instance,
) => <String, dynamic>{
  'learningPurpose': instance.learningPurpose,
  'focusSkills': instance.focusSkills,
  'dailyStudyMinutes': ?instance.dailyStudyMinutes,
  'preferredEnvironment': instance.preferredEnvironment,
  'previousExperience': instance.previousExperience,
};

OnboardingSettingsRequestDto _$OnboardingSettingsRequestDtoFromJson(
  Map<String, dynamic> json,
) => OnboardingSettingsRequestDto(
  dailyGoalXp: (json['dailyGoalXp'] as num).toInt(),
  reminderTime: json['reminderTime'] as String?,
);

Map<String, dynamic> _$OnboardingSettingsRequestDtoToJson(
  OnboardingSettingsRequestDto instance,
) => <String, dynamic>{
  'dailyGoalXp': instance.dailyGoalXp,
  'reminderTime': ?instance.reminderTime,
};
