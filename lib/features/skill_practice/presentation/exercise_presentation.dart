import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';

import '../domain/skill_exercise.dart';

String exerciseSkillLabel(BuildContext context, ExerciseSkill skill) =>
    switch (skill) {
      ExerciseSkill.reading => context.l10n.rlgReading,
      ExerciseSkill.listening => context.l10n.rlgListening,
      ExerciseSkill.grammar => context.l10n.rlgGrammar,
    };
IconData exerciseSkillIcon(ExerciseSkill skill) => switch (skill) {
  ExerciseSkill.reading => Icons.menu_book_rounded,
  ExerciseSkill.listening => Icons.headphones_rounded,
  ExerciseSkill.grammar => Icons.spellcheck_rounded,
};
void closeExercise(BuildContext context, {ExerciseSkill? skill}) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(skill == null ? '/practice' : ExerciseLocations.catalog(skill));
  }
}

String exerciseError(BuildContext context, AppFailure? failure) =>
    switch (failure?.cause) {
      ExerciseFailure(code: 4000 || 4001 || 9016)
          when failure!.message.trim().isNotEmpty =>
        failure.message,
      ExerciseFailure(code: -1) => context.l10n.rlgDraftConflict,
      ExerciseFailure(code: 9201 || 9202) => context.l10n.rlgUnavailable,
      ExerciseFailure(code: 9208) => context.l10n.rlgChanged,
      ExerciseFailure(code: 9205) => context.l10n.rlgExpired,
      _ => context.l10n.rlgError,
    };

abstract final class ExerciseLocations {
  static const root = '/practice/exercises';
  static String catalog(ExerciseSkill skill) => '$root/${skill.name}';
  static String history(ExerciseSkill skill) => '${catalog(skill)}/history';
  static String result(int id) => '$root/results/$id';
  static String attempt(
    int id, {
    ExerciseAssignment? assignment,
    ExerciseSkill? skill,
  }) => Uri(
    path: '$root/start/$id',
    queryParameters: assignment == null && skill == null
        ? null
        : {
            if (skill != null) 'skill': skill.name,
            if (assignment != null) ...{
              'courseId': '${assignment.courseId}',
              'assignmentId': '${assignment.assignmentId}',
              if (assignment.createdAt != null)
                'createdAt': assignment.createdAt!.toIso8601String(),
            },
          },
  ).toString();
}
