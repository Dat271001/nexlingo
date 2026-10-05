import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';

String? roadmapModuleDestination(OnboardingRoadmapModule module) {
  if (module.status == RoadmapModuleStatus.locked ||
      module.status == RoadmapModuleStatus.unknown) {
    return null;
  }
  return switch (module.kind) {
    RoadmapModuleKind.vocabulary => switch (module.topicId) {
      final id? when id > 0 => AppRoutes.vocabularyTopic(id),
      _ => AppRoutes.vocabularyTopics,
    },
    RoadmapModuleKind.pronunciation => AppRoutes.pronunciationList,
    RoadmapModuleKind.speaking => AppRoutes.speaking,
    RoadmapModuleKind.unknown => null,
  };
}
