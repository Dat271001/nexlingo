import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';

abstract interface class RoadmapHistoryRepository {
  Future<Result<List<RoadmapVersion>>> versions();
  Future<Result<HistoricalRoadmap>> version(int version);
}

final class RoadmapVersion {
  const RoadmapVersion({
    required this.version,
    required this.current,
    this.cefrLevel,
    this.generatedAt,
    this.progressPercent,
    this.completedModules,
    this.totalModules,
  });
  final int version;
  final bool current;
  final String? cefrLevel;
  final DateTime? generatedAt;
  final double? progressPercent;
  final int? completedModules, totalModules;
}

final class HistoricalRoadmap {
  const HistoricalRoadmap({required this.summary, required this.roadmap});
  final RoadmapVersion summary;
  final OnboardingRoadmap roadmap;
}
