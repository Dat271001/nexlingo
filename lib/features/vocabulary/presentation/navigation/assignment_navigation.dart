import 'package:nexlingo/features/skill_practice/domain/skill_exercise.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_presentation.dart';

import '../../domain/entities/word_assignment.dart';

String? assignmentPracticeLocation(WordAssignment assignment) {
  final refId = assignment.refId;
  if (refId == null || refId <= 0) return null;
  return switch (assignment.moduleType) {
    'READING' || 'LISTENING' || 'GRAMMAR' => ExerciseLocations.attempt(
      refId,
      skill: ExerciseSkill.values
          .where((skill) => skill.apiValue == assignment.moduleType)
          .firstOrNull,
      assignment: ExerciseAssignment(
        assignment.courseId,
        assignment.id,
        createdAt: assignment.createdAt,
      ),
    ),
    'SPEAKING' => Uri(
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
    'PRONUNCIATION' => Uri(
      path: '/practice/pronunciation/ipa/$refId',
      queryParameters: {
        'courseId': '${assignment.courseId}',
        'assignmentId': '${assignment.id}',
        'assignmentStatus': assignment.submissionStatus ?? '',
      },
    ).toString(),
    _ => null,
  };
}
