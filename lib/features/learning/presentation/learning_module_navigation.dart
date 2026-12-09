import 'package:nexlingo/features/learning/domain/learning_module_type.dart';
import 'package:nexlingo/features/skill_practice/domain/skill_exercise.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_presentation.dart';

String? learningModuleLocation(
  LearningModuleType type, {
  int? topicId,
  bool allowVocabularyCatalog = true,
}) {
  if (type == LearningModuleType.vocabulary) {
    if (topicId != null && topicId > 0) {
      return '/learning/vocabulary/topics/$topicId';
    }
    return allowVocabularyCatalog ? '/learning/vocabulary/topics' : null;
  }
  final skill = exerciseSkillFor(type);
  if (skill != null) return ExerciseLocations.catalog(skill);
  return const {
    'PRONUNCIATION': '/practice/pronunciation',
    'SPEAKING': '/practice/speaking',
  }[type.code];
}
