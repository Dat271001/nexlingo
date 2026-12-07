import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';

final class RoadmapProgress {
  RoadmapProgress({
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
    List<OnboardingMilestone> milestones = const [],
  }) : milestones = List.unmodifiable(milestones);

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
  final List<OnboardingMilestone> milestones;
}
