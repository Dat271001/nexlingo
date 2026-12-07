import 'package:json_annotation/json_annotation.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';
import 'package:nexlingo/features/onboarding/data/dto/assessment_skill_result_dto.dart';

part 'onboarding_dtos.g.dart';

@JsonSerializable(explicitToJson: true)
final class RoadmapProgressDto {
  const RoadmapProgressDto({
    this.roadmapVersion,
    this.cefrLevel,
    this.currentCefrLevel,
    this.targetCefrLevel,
    this.totalWeeks,
    this.completedWeeks,
    this.currentWeek,
    this.currentDay,
    this.totalModules,
    this.completedModules,
    this.percentCompleted,
    this.nextSuggestedModule,
    this.milestones = const [],
  });
  final int? roadmapVersion,
      totalWeeks,
      completedWeeks,
      currentWeek,
      currentDay;
  final int? totalModules, completedModules;
  final String? cefrLevel,
      currentCefrLevel,
      targetCefrLevel,
      nextSuggestedModule;
  final double? percentCompleted;
  final List<OnboardingMilestoneDto> milestones;
  factory RoadmapProgressDto.fromJson(Map<String, dynamic> json) =>
      _$RoadmapProgressDtoFromJson(json);
  Map<String, dynamic> toJson() => _$RoadmapProgressDtoToJson(this);
}

@JsonSerializable()
final class RoadmapGenerationStatusDto {
  const RoadmapGenerationStatusDto({required this.status, this.retryAfterMs});
  final String? status;
  final int? retryAfterMs;
  factory RoadmapGenerationStatusDto.fromJson(Map<String, dynamic> json) =>
      _$RoadmapGenerationStatusDtoFromJson(json);
  Map<String, dynamic> toJson() => _$RoadmapGenerationStatusDtoToJson(this);
}

@JsonSerializable(explicitToJson: true)
final class OnboardingRoadmapDto {
  const OnboardingRoadmapDto({
    this.cefrLevel,
    this.totalWeeks,
    this.milestones = const [],
  });
  final String? cefrLevel;
  final int? totalWeeks;
  final List<OnboardingMilestoneDto> milestones;

  factory OnboardingRoadmapDto.fromJson(Map<String, dynamic> json) =>
      _$OnboardingRoadmapDtoFromJson(json);
  Map<String, dynamic> toJson() => _$OnboardingRoadmapDtoToJson(this);
}

@JsonSerializable(explicitToJson: true)
final class OnboardingMilestoneDto {
  const OnboardingMilestoneDto({
    this.weekNumber,
    this.title,
    this.description,
    this.status,
    this.progressPercent,
    this.isAccessible,
    this.isCompleted,
    this.unlockCondition,
    this.currentDay,
    this.days = const [],
    this.modules = const [],
  });
  final int? weekNumber;
  final String? title, description, status;
  final RoadmapUnlockConditionDto? unlockCondition;
  final double? progressPercent;
  final bool? isAccessible, isCompleted;
  final int? currentDay;
  final List<RoadmapLearningDayDto> days;
  final List<OnboardingRoadmapModuleDto> modules;
  factory OnboardingMilestoneDto.fromJson(Map<String, dynamic> json) =>
      _$OnboardingMilestoneDtoFromJson(json);
  Map<String, dynamic> toJson() => _$OnboardingMilestoneDtoToJson(this);
}

@JsonSerializable()
final class RoadmapUnlockConditionDto {
  const RoadmapUnlockConditionDto({this.reasonCode, this.prerequisiteWeek});
  final String? reasonCode;
  final int? prerequisiteWeek;
  factory RoadmapUnlockConditionDto.fromJson(Map<String, dynamic> json) =>
      _$RoadmapUnlockConditionDtoFromJson(json);
  Map<String, dynamic> toJson() => _$RoadmapUnlockConditionDtoToJson(this);
}

@JsonSerializable()
final class RoadmapLearningDayDto {
  const RoadmapLearningDayDto({
    this.dayNumber,
    this.totalCount,
    this.doneCount,
    this.isCompleted,
    this.contentItemIds = const [],
    this.remainingContentItemIds,
  });

  final int? dayNumber;
  final int? totalCount, doneCount;
  final bool? isCompleted;
  final List<int> contentItemIds;
  final List<int>? remainingContentItemIds;

  factory RoadmapLearningDayDto.fromJson(Map<String, dynamic> json) =>
      _$RoadmapLearningDayDtoFromJson(json);
  Map<String, dynamic> toJson() => _$RoadmapLearningDayDtoToJson(this);
}

@JsonSerializable(explicitToJson: true)
final class OnboardingRoadmapModuleDto {
  const OnboardingRoadmapModuleDto({
    this.type,
    this.title,
    this.topicId,
    this.itemCount,
    this.cefrLevel,
    this.moduleKey,
    this.contentItemIds = const [],
    this.contentVersion,
    this.status,
    this.doneCount,
    this.totalCount,
    this.progressPercent,
    this.isAccessible,
    this.isCompleted,
    this.unlockCondition,
    this.days = const [],
  });
  final String? type, title, cefrLevel, moduleKey, contentVersion, status;
  final int? topicId, itemCount, doneCount, totalCount;
  final List<int> contentItemIds;
  final double? progressPercent;
  final bool? isAccessible, isCompleted;
  final RoadmapUnlockConditionDto? unlockCondition;
  final List<RoadmapLearningDayDto> days;
  factory OnboardingRoadmapModuleDto.fromJson(Map<String, dynamic> json) =>
      _$OnboardingRoadmapModuleDtoFromJson(json);
  Map<String, dynamic> toJson() => _$OnboardingRoadmapModuleDtoToJson(this);
}

@JsonSerializable()
final class OnboardingStatusResponseDto {
  const OnboardingStatusResponseDto({
    required this.goalSurveyCompleted,
    required this.placementTestCompleted,
    required this.settingsCompleted,
    required this.onboardingCompleted,
    required this.nextStep,
    required this.stepNumber,
    required this.totalSteps,
    this.userName,
    this.placementCefrLevel,
    this.dailyGoalXp,
    this.roadmapGenerated,
    this.roadmapStatus,
    this.roadmapRetryAfterMs,
    this.activePlacementSessionId,
    this.dailyGoalOptions = const [],
  });

  final bool goalSurveyCompleted;
  final bool placementTestCompleted;
  final bool settingsCompleted;
  final bool onboardingCompleted;
  final String? nextStep;
  final int? stepNumber;
  final int? totalSteps;
  final String? userName;
  final String? placementCefrLevel;
  final int? dailyGoalXp;
  final bool? roadmapGenerated;
  final String? roadmapStatus;
  final int? roadmapRetryAfterMs;
  final int? activePlacementSessionId;
  final List<int> dailyGoalOptions;

  factory OnboardingStatusResponseDto.fromJson(Map<String, dynamic> json) =>
      _$OnboardingStatusResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$OnboardingStatusResponseDtoToJson(this);
}

@JsonSerializable(explicitToJson: true)
final class PlacementQuestionResponseDto {
  const PlacementQuestionResponseDto({
    required this.sessionId,
    this.submittedQuestionId,
    this.sessionStatus,
    this.questionId,
    this.questionIndex,
    this.totalQuestions,
    required this.cefrLevel,
    required this.skill,
    this.questionType,
    required this.timeoutSeconds,
    this.content,
    this.placementResult,
    this.nextQuestion,
    this.previousAnswerCorrect,
    this.previousExplanation,
    this.testCompleted,
    this.isTestCompleted,
    this.pronunciationResult,
  });

  final int? sessionId;
  final int? submittedQuestionId;
  final String? sessionStatus;
  final int? questionId;
  final int? questionIndex;
  final int? totalQuestions;
  final String? cefrLevel;
  final String? skill;
  final String? questionType;
  final int? timeoutSeconds;
  final Map<String, dynamic>? content;
  final PlacementResultResponseDto? placementResult;
  final PlacementQuestionResponseDto? nextQuestion;
  final bool? previousAnswerCorrect;
  final String? previousExplanation;
  final bool? testCompleted;
  final bool? isTestCompleted;
  final PronunciationScoreResultDto? pronunciationResult;

  factory PlacementQuestionResponseDto.fromJson(Map<String, dynamic> json) =>
      _$PlacementQuestionResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PlacementQuestionResponseDtoToJson(this);
}

@JsonSerializable(includeIfNull: false)
final class PlacementAnswerRequestDto {
  const PlacementAnswerRequestDto({
    required this.submissionId,
    required this.sessionId,
    required this.questionId,
    required this.answerGiven,
    this.timeSpentMs,
  });

  final int sessionId;
  final int questionId;
  final String submissionId;
  final String answerGiven;
  final int? timeSpentMs;

  factory PlacementAnswerRequestDto.fromJson(Map<String, dynamic> json) =>
      _$PlacementAnswerRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PlacementAnswerRequestDtoToJson(this);
}

@JsonSerializable()
final class PlacementResultResponseDto {
  const PlacementResultResponseDto({
    this.assessmentModel,
    this.assessmentType,
    this.assessmentDisclaimer,
    this.skills = const {},
    this.cefrLevel,
    this.totalQuestions,
    this.correctAnswers,
    this.vocabScore,
    this.grammarScore,
    this.readingScore,
    this.listeningScore,
    this.pronunciationScore,
    this.radarChartData,
    this.message,
    this.cefrDescription,
    this.strengths,
    this.weaknesses,
    this.roadmapGenerated,
    this.suggestedModules,
    this.diagnosticTips,
  });

  @JsonKey(fromJson: assessmentText)
  final String? assessmentModel;
  @JsonKey(fromJson: assessmentText)
  final String? assessmentType;
  @JsonKey(fromJson: assessmentText)
  final String? assessmentDisclaimer;
  @JsonKey(fromJson: assessmentSkillsFromJson, toJson: assessmentSkillsToJson)
  final Map<String, AssessmentSkillResultDto> skills;
  final String? cefrLevel;
  final int? totalQuestions;
  final int? correctAnswers;
  final int? vocabScore;
  final int? grammarScore;
  final int? readingScore;
  final int? listeningScore;
  final int? pronunciationScore;
  final Map<String, int>? radarChartData;
  final String? message;
  final String? cefrDescription;
  final List<String>? strengths;
  final List<String>? weaknesses;
  final bool? roadmapGenerated;
  final List<String>? suggestedModules;
  final List<String>? diagnosticTips;

  factory PlacementResultResponseDto.fromJson(Map<String, dynamic> json) =>
      _$PlacementResultResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PlacementResultResponseDtoToJson(this);
}

@JsonSerializable()
final class PronunciationScoreResultDto {
  const PronunciationScoreResultDto({
    this.word,
    this.overallScore,
    this.accuracyScore,
    this.fluencyScore,
    this.completenessScore,
    this.scoreColor,
    this.status,
    this.scoreLevel,
    this.phonemes,
    this.syllables,
  });

  final String? word;
  final int? overallScore;
  final int? accuracyScore;
  final int? fluencyScore;
  final int? completenessScore;
  final String? scoreColor;
  final String? status;
  final String? scoreLevel;
  final List<PhonemeDetailResultDto>? phonemes;
  final List<SyllableDetailResultDto>? syllables;

  factory PronunciationScoreResultDto.fromJson(Map<String, dynamic> json) =>
      _$PronunciationScoreResultDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PronunciationScoreResultDtoToJson(this);
}

@JsonSerializable()
final class PhonemeDetailResultDto {
  const PhonemeDetailResultDto({
    this.phoneme,
    this.accuracyScore,
    this.errorType,
  });
  final String? phoneme, errorType;
  final int? accuracyScore;
  factory PhonemeDetailResultDto.fromJson(Map<String, dynamic> json) =>
      _$PhonemeDetailResultDtoFromJson(json);
  Map<String, dynamic> toJson() => _$PhonemeDetailResultDtoToJson(this);
}

@JsonSerializable()
final class SyllableDetailResultDto {
  const SyllableDetailResultDto({this.syllable, this.accuracyScore});
  final String? syllable;
  final int? accuracyScore;
  factory SyllableDetailResultDto.fromJson(Map<String, dynamic> json) =>
      _$SyllableDetailResultDtoFromJson(json);
  Map<String, dynamic> toJson() => _$SyllableDetailResultDtoToJson(this);
}

@JsonSerializable(includeIfNull: false)
final class GoalSurveyRequestDto {
  const GoalSurveyRequestDto({
    required this.learningGoal,
    required this.focusSkills,
    this.dailyStudyMinutes,
    required this.preferredEnvironment,
    required this.previousExperience,
    this.otherGoalText,
  });

  final String learningGoal;
  final String? otherGoalText;
  final List<String> focusSkills;
  final int? dailyStudyMinutes;
  final String preferredEnvironment;
  final String previousExperience;

  factory GoalSurveyRequestDto.fromDomain(GoalSurveySubmission value) =>
      GoalSurveyRequestDto(
        learningGoal: switch (value.learningGoal) {
          LearningGoal.communication => 'COMMUNICATION',
          LearningGoal.work => 'WORK',
          LearningGoal.travel => 'TRAVEL',
          LearningGoal.exam => 'EXAM',
          LearningGoal.general => 'GENERAL',
        },
        focusSkills: value.focusSkills
            .map(
              (skill) => switch (skill) {
                FocusSkill.vocabulary => 'VOCABULARY',
                FocusSkill.speaking => 'SPEAKING',
                FocusSkill.pronunciation => 'PRONUNCIATION',
                FocusSkill.reading => 'READING',
                FocusSkill.listening => 'LISTENING',
                FocusSkill.grammar => 'GRAMMAR',
              },
            )
            .toList(growable: false),
        dailyStudyMinutes: value.dailyStudyMinutes,
        preferredEnvironment: value.preferredEnvironment,
        previousExperience: value.previousExperience,
        otherGoalText: value.otherGoalText,
      );

  factory GoalSurveyRequestDto.fromJson(Map<String, dynamic> json) =>
      _$GoalSurveyRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$GoalSurveyRequestDtoToJson(this);
}

@JsonSerializable(includeIfNull: false)
final class OnboardingSettingsRequestDto {
  const OnboardingSettingsRequestDto({
    required this.dailyGoalXp,
    this.reminderTime,
  });

  final int dailyGoalXp;
  final String? reminderTime;

  factory OnboardingSettingsRequestDto.fromJson(Map<String, dynamic> json) =>
      _$OnboardingSettingsRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$OnboardingSettingsRequestDtoToJson(this);
}
