enum PlanActivityType {
  vocabularyReview,
  roadmapModule,
  pronunciation,
  speaking,
  assignment,
  vocabularyTopic,
  skillExercise,
  unknown,
}

enum PlanActivityStatus { todo, inProgress, completed, removed, unknown }

enum LearnerSkillType {
  vocabulary,
  speaking,
  pronunciation,
  reading,
  listening,
  grammar,
  writing,
  unknown,
}

enum PlanReason {
  srsDue,
  roadmapNext,
  weakPhoneme,
  weakSkill,
  goalFocus,
  assignmentOverdue,
  assignmentDue,
  courseSyllabus,
  keepStreak,
  skillRefresh,
  unknown,
}

enum PlanPriority { p0, p1, unknown }

sealed class TodayPlanDestination {
  const TodayPlanDestination();
}

final class VocabularyReviewDestination extends TodayPlanDestination {
  const VocabularyReviewDestination(this.mode);
  final String mode;
}

final class RoadmapModuleDestination extends TodayPlanDestination {
  const RoadmapModuleDestination({
    required this.moduleKey,
    this.roadmapVersion,
    this.week,
    this.day,
    this.topicId,
    this.moduleType,
    this.contentItemIds = const [],
    this.remainingContentItemIds,
  });
  final int? roadmapVersion, week, day, topicId;
  final String moduleKey;
  final String? moduleType;
  final List<int> contentItemIds;
  final List<int>? remainingContentItemIds;
}

final class IpaPhonemeDestination extends TodayPlanDestination {
  const IpaPhonemeDestination(this.phonemeId, {this.phonemeIds = const []});
  final int phonemeId;
  final List<int> phonemeIds;
}

final class SpeakingSessionDestination extends TodayPlanDestination {
  const SpeakingSessionDestination(this.scenarioId);
  final int scenarioId;
}

final class AssignmentDestination extends TodayPlanDestination {
  const AssignmentDestination(this.courseId, this.assignmentId);
  final int courseId, assignmentId;
}

final class VocabularyTopicDestination extends TodayPlanDestination {
  const VocabularyTopicDestination(
    this.topicId, {
    this.vocabularyIds = const [],
  });
  final int? topicId;
  final List<int> vocabularyIds;
}

final class UnsupportedDestination extends TodayPlanDestination {
  const UnsupportedDestination();
}

final class SkillExerciseDestination extends TodayPlanDestination {
  const SkillExerciseDestination(this.exerciseId);
  final int exerciseId;
}

final class TodayPlanTarget {
  const TodayPlanTarget({
    this.mode,
    this.roadmapVersion,
    this.moduleKey,
    this.week,
    this.day,
    this.phonemeId,
    this.scenarioId,
    this.courseId,
    this.assignmentId,
    this.topicId,
  });
  final String? mode, moduleKey;
  final int? roadmapVersion,
      week,
      day,
      phonemeId,
      scenarioId,
      courseId,
      assignmentId,
      topicId;
}

final class PlanReasonParams {
  const PlanReasonParams({
    this.courseId,
    this.phonemeId,
    this.avgScore,
    this.recallPct,
    this.need,
    this.masteryPct,
    this.predictedCorrectPct,
    this.grammarCode,
    this.week,
    this.day,
    this.stalledDay,
  });
  final int? courseId, phonemeId, week, day, stalledDay;
  final double? avgScore;
  final double? recallPct, need, masteryPct, predictedCorrectPct;
  final String? grammarCode;
}

final class TodayPlanActivity {
  const TodayPlanActivity({
    required this.recommendationId,
    required this.type,
    required this.status,
    required this.skill,
    required this.reasonCode,
    required this.navigation,
    required this.target,
    required this.isCompleted,
    this.rawType,
    this.title,
    this.description,
    this.estimatedMinutes,
    this.reasonParams = const PlanReasonParams(),
    this.priority,
    this.completedUnits,
    this.totalUnits,
    this.progressPercent,
    this.completedAt,
  });
  final String recommendationId;
  final String? rawType;
  final String? title;
  final String? description;
  final PlanActivityType type;
  final PlanActivityStatus status;
  final LearnerSkillType skill;
  final PlanReason reasonCode;
  final TodayPlanDestination navigation;
  final TodayPlanTarget target;
  final PlanReasonParams reasonParams;
  final PlanPriority? priority;
  final int? estimatedMinutes, completedUnits, totalUnits;
  final double? progressPercent;
  final bool isCompleted;
  final DateTime? completedAt;
}

final class TodayPlan {
  TodayPlan({
    required this.date,
    required this.timezone,
    required this.isCompleted,
    required List<TodayPlanActivity> activities,
    this.revision,
    this.generatedAt,
    this.expiresAt,
    this.profileVersion,
    this.rulesVersion,
    this.budgetMinutes,
    this.estimatedMinutes,
    this.completedMinutes,
    this.progressPercent,
    this.nextRecommendationId,
    this.emptyReason,
  }) : activities = List.unmodifiable(activities);
  // Date-only business value: never converted using the device timezone.
  final DateTime date;
  final String timezone;
  final int? revision,
      profileVersion,
      budgetMinutes,
      estimatedMinutes,
      completedMinutes;
  final String? rulesVersion, nextRecommendationId, emptyReason;
  final DateTime? generatedAt, expiresAt;
  final double? progressPercent;
  final bool isCompleted;
  final List<TodayPlanActivity> activities;
}
