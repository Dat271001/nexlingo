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

final class OnboardingRoadmapModule {
  const OnboardingRoadmapModule({
    this.type,
    this.title,
    this.topicId,
    this.itemCount,
    this.cefrLevel,
  });
  final String? type, title, cefrLevel;
  final int? topicId, itemCount;
}
