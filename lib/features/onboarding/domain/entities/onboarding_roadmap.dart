import 'package:nexlingo/features/learning/domain/learning_module_type.dart';

final class OnboardingRoadmap {
  const OnboardingRoadmap({
    this.cefrLevel,
    this.totalWeeks,
    this.milestones = const [],
  });

  final String? cefrLevel;
  final int? totalWeeks;
  final List<OnboardingMilestone> milestones;

  bool get hasSummary =>
      (cefrLevel?.trim().isNotEmpty ?? false) ||
      (totalWeeks ?? 0) > 0 ||
      milestones.isNotEmpty;
}

final class RoadmapUnlockCondition {
  const RoadmapUnlockCondition({this.reasonCode, this.prerequisiteWeek});
  final String? reasonCode;
  final int? prerequisiteWeek;
}

final class OnboardingMilestone {
  const OnboardingMilestone({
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
  final RoadmapUnlockCondition? unlockCondition;
  final double? progressPercent;
  final bool? isAccessible, isCompleted;
  final int? currentDay;
  final List<RoadmapLearningDay> days;
  final List<OnboardingRoadmapModule> modules;
}

/// A server-owned learning day inside a roadmap stage or module.
///
/// `remainingContentItemIds == null` means the backend did not send the
/// field. An explicitly empty list means the backend sent that day as fully
/// consumed; the distinction is useful when resuming a recommendation.
final class RoadmapLearningDay {
  const RoadmapLearningDay({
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

  bool get hasContent =>
      contentItemIds.isNotEmpty ||
      (remainingContentItemIds?.isNotEmpty ?? false) ||
      (totalCount ?? 0) > 0;
}

typedef RoadmapModuleKind = LearningModuleType;

enum RoadmapModuleStatus { completed, inProgress, available, locked, unknown }

final class OnboardingRoadmapModule {
  const OnboardingRoadmapModule({
    this.type,
    this.title,
    this.topicId,
    this.itemCount,
    this.cefrLevel,
    this.moduleKey,
    this.contentItemIds = const [],
    this.contentVersion,
    this.kind = RoadmapModuleKind.unknown,
    this.status = RoadmapModuleStatus.unknown,
    this.doneCount,
    this.totalCount,
    this.progressPercent,
    this.isAccessible,
    this.isCompleted,
    this.unlockCondition,
    this.days = const [],
  });
  final String? type, title, cefrLevel, moduleKey, contentVersion;
  final int? topicId, itemCount, doneCount, totalCount;
  final List<int> contentItemIds;
  final RoadmapModuleKind kind;
  final RoadmapModuleStatus status;
  final double? progressPercent;
  final bool? isAccessible, isCompleted;
  final RoadmapUnlockCondition? unlockCondition;
  final List<RoadmapLearningDay> days;

  LearningModuleType get learningType =>
      type?.trim().isNotEmpty == true ? LearningModuleType.fromApi(type) : kind;

  bool get canAccess =>
      isAccessible != false &&
      status != RoadmapModuleStatus.locked &&
      (isAccessible == true || status != RoadmapModuleStatus.unknown);
}
