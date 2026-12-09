import 'package:nexlingo/features/learning/domain/learning_module_type.dart';
import 'package:nexlingo/features/skill_practice/domain/skill_exercise.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_presentation.dart';

import '../../domain/entities/word_assignment.dart';

String? assignmentPracticeLocation(WordAssignment assignment) {
  final refId = assignment.refId;
  if (refId == null || refId <= 0) return null;
  final type = assignment.learningType;
  return switch (type.engine) {
    LearningEngine.exercise => ExerciseLocations.attempt(
      refId,
      skill: exerciseSkillFor(type),
      assignment: ExerciseAssignment(
        assignment.courseId,
        assignment.id,
        createdAt: assignment.createdAt,
      ),
    ),
    LearningEngine.speaking => Uri(
      path: '/practice/speaking',
      queryParameters: {
        'scenarioId': '$refId',
        if (assignment.createdAt != null)
          'createdAt': assignment.createdAt!.toIso8601String(),
        'courseId': '${assignment.courseId}',
        'assignmentId': '${assignment.id}',
        'assignmentStatus': assignment.submissionStatus ?? '',
      },
    ).toString(),
    LearningEngine.pronunciation => Uri(
      path: '/practice/pronunciation/assignment/$refId',
      queryParameters: {
        'courseId': '${assignment.courseId}',
        'assignmentId': '${assignment.id}',
        'assignmentStatus': assignment.submissionStatus ?? '',
      },
    ).toString(),
    _ => null,
  };
}
