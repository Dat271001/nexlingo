import 'dart:convert';

import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/skill_exercise_repository.dart';
import 'skill_exercise_mapper.dart';

final class PreferencesExerciseDraftStore implements ExerciseDraftStore {
  PreferencesExerciseDraftStore(this.accountId, {required this.isCurrent});
  final String accountId;
  final bool Function() isCurrent;
  static const _prefix = 'skill.exercise.v1.';
  static Future<void> _tail = Future.value();
  String _key(int exerciseId) =>
      '$_prefix${Uri.encodeComponent(accountId)}.$exerciseId';

  static Future<T> _serial<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  Future<Result<T>> _run<T>(Future<T> Function(SharedPreferences) action) =>
      _serial(() async {
        try {
          if (accountId.isEmpty || !isCurrent()) {
            throw const FormatException('Session changed');
          }
          final prefs = await SharedPreferences.getInstance();
          if (!isCurrent()) throw const FormatException('Session changed');
          return Result.success(await action(prefs));
        } on Object {
          return const Result.failure(
            AppFailure(
              code: AppErrorCode.unknown,
              message: 'Draft storage unavailable',
            ),
          );
        }
      });
  @override
  Future<Result<ExerciseDraft?>> read(int exerciseId) => _run((prefs) async {
    final raw = prefs.getString(_key(exerciseId));
    if (raw == null) return null;
    // Corrupt records are not silently discarded: they may hold an unknown submit.
    final draft = SkillExerciseMapper.draft(jsonDecode(raw));
    if (draft.attempt.exerciseId != exerciseId) {
      throw const FormatException('Draft identity mismatch');
    }
    if (draft.frozen == null &&
        !draft.submitted &&
        DateTime.now().difference(draft.attempt.startedAt) >
            const Duration(hours: 24)) {
      await prefs.remove(_key(exerciseId));
      return null;
    }
    return draft;
  });
  @override
  Future<Result<void>> write(ExerciseDraft draft) => _run((prefs) async {
    if (!await prefs.setString(
      _key(draft.attempt.exerciseId),
      jsonEncode(SkillExerciseMapper.draftJson(draft)),
    )) {
      throw const FormatException('Draft not saved');
    }
  });
  @override
  Future<Result<void>> remove(int exerciseId) => _run((prefs) async {
    if (!await prefs.remove(_key(exerciseId))) {
      throw const FormatException('Draft not removed');
    }
  });
  static Future<void> clearAll() => _serial(() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key
        in prefs.getKeys().where((k) => k.startsWith(_prefix)).toList()) {
      await prefs.remove(key);
    }
  });
}
