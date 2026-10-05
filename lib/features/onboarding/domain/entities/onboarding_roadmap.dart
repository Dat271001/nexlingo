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

final class OnboardingMilestone {
  const OnboardingMilestone({
    this.weekNumber,
    this.title,
    this.description,
    this.modules = const [],
  });
  final int? weekNumber;
  final String? title, description;
  final List<OnboardingRoadmapModule> modules;
}

enum RoadmapModuleKind { vocabulary, pronunciation, speaking, unknown }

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
  });
  final String? type, title, cefrLevel, moduleKey, contentVersion;
  final int? topicId, itemCount, doneCount, totalCount;
  final List<int> contentItemIds;
  final RoadmapModuleKind kind;
  final RoadmapModuleStatus status;
  final double? progressPercent;
}
