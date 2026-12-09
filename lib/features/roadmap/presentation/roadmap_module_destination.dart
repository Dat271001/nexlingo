import 'package:nexlingo/features/learning/presentation/learning_module_navigation.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';

String? roadmapModuleDestination(OnboardingRoadmapModule module) {
  if (!module.canAccess) return null;
  return learningModuleLocation(module.learningType, topicId: module.topicId);
}
