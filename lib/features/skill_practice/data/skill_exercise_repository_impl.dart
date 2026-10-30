import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_round.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/minigame_repository.dart';

import '../domain/skill_exercise.dart';
import '../domain/skill_exercise_repository.dart';
import 'skill_exercise_api.dart';
import 'skill_exercise_mapper.dart';

final class SkillExerciseRepositoryImpl implements SkillExerciseRepository {
  const SkillExerciseRepositoryImpl(
    this.api,
    this.tokens,
    this.assignments,
    this.refresh, {
    this.cache,
  });
  final SkillExerciseApi api;
  final TokenManager tokens;
  final MinigameRepository assignments;
  final TokenRefreshCoordinator refresh;
  final SwrCache? cache;

  Future<Result<T>> _call<T>(
    Future<SkillPayload> Function() request,
    T Function(Object?) map,
  ) async {
    final revision = tokens.sessionRevision, access = tokens.accessToken;
    try {
      final j = (await request()).json;
      if (revision != tokens.sessionRevision) {
        throw const AppFailure(
          code: AppErrorCode.unauthorized,
          message: 'Session changed',
        );
      }
      if (j['success'] != true || j['data'] == null) {
        throw _failure(j);
      }
      return Result.success(map(j['data']));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 &&
          revision == tokens.sessionRevision &&
          access == tokens.accessToken) {
        try {
          await refresh.refreshOnce();
        } on Object {
          /* Session coordinator owns expiration. */
        }
      }
      final body = e.response?.data;
      return Result.failure(
        body is Map<String, dynamic> && body['code'] != null
            ? _failure(body)
            : ExceptionMapper.toFailure(e),
      );
    } on Object catch (e) {
      return Result.failure(e is AppFailure ? e : ExceptionMapper.toFailure(e));
    }
  }

  AppFailure _failure(Map<String, dynamic> j) => AppFailure(
    code: AppErrorCode.server,
    message: (j['message'] as String?) ?? 'Exercise request failed',
    cause: ExerciseFailure(int.tryParse('${j['code']}') ?? 0),
  );
  @override
  Future<Result<ExercisePage>> catalog(
    ExerciseSkill skill, {
    String? cefr,
    int? topicId,
    int? grammarPointId,
    int page = 0,
  }) => _call(
    () => api.catalog(skill.apiValue, cefr, topicId, grammarPointId, page, 20),
    SkillExerciseMapper.page,
  );
  @override
  Future<Result<List<GrammarPoint>>> grammarPoints({String? cefr}) => _call(
    () => api.grammarPoints(cefr),
    (v) => SkillExerciseMapper.list(v).map((v) {
      final j = SkillExerciseMapper.object(v);
      return GrammarPoint(
        SkillExerciseMapper.integer(j['id'], min: 1),
        SkillExerciseMapper.text(j['nameVi']),
        SkillExerciseMapper.text(j['nameEn']),
      );
    }).toList(),
  );
  @override
  Future<Result<ExerciseAttempt>> start(int exerciseId) =>
      _call(() => api.start(exerciseId), SkillExerciseMapper.attempt);
  @override
  Future<Result<int>> currentExerciseId(int exerciseId) => _call(
    () => api.current(exerciseId),
    (v) => SkillExerciseMapper.integer(
      SkillExerciseMapper.object(v)['currentExerciseId'],
      min: 1,
    ),
  );
  @override
  Future<Result<ExerciseResult>> submit(ExerciseSubmission submission) async {
    final result = await _call(
      () => api.submit(
        submission.attemptId,
        SkillExerciseMapper.submission(submission),
      ),
      (v) => _result(v, submission.attemptId),
    );
    if (result.isSuccess) {
      // Cache failures cannot turn a confirmed submission into a failed one.
      try {
        await cache?.invalidateWhere((r, _) => r != CacheResource.profile);
      } on Object {
        /* Revalidated on next read. */
      }
    }
    return result;
  }

  ExerciseResult _result(Object? v, int id) {
    final result = SkillExerciseMapper.result(v);
    if (result.attemptId != id) throw const FormatException('Attempt mismatch');
    return result;
  }

  @override
  Future<Result<ExerciseResult>> result(int attemptId) =>
      _call(() => api.result(attemptId), (v) => _result(v, attemptId));
  @override
  Future<Result<ExercisePage>> history(ExerciseSkill skill, {int page = 0}) =>
      _call(
        () => api.history(skill.apiValue, page, 20),
        (v) => SkillExerciseMapper.page(v, history: true),
      );
  @override
  Future<Result<bool>> assignmentSubmitted(
    ExerciseAssignment assignment,
  ) async => (await _assignment(assignment)).fold(
    onSuccess: (a) => Result.success(a.submissionStatus != null),
    onFailure: Result.failure,
  );

  Future<Result<WordAssignment>> _assignment(
    ExerciseAssignment assignment,
  ) async {
    var page = 0;
    while (true) {
      final response = await assignments.assignments(page: page);
      if (response.failureOrNull case final f?) return Result.failure(f);
      final data = response.dataOrNull!;
      final a = data.items
          .where(
            (a) =>
                a.id == assignment.assignmentId &&
                a.courseId == assignment.courseId,
          )
          .firstOrNull;
      if (a != null) return Result.success(a);
      if (!data.hasMore || data.page != page) break;
      page++;
    }
    return const Result.failure(
      AppFailure(code: AppErrorCode.server, message: 'Assignment unavailable'),
    );
  }

  @override
  Future<Result<ExerciseResult?>> firstAssignmentResult(
    ExerciseAssignment assignment,
    int exerciseId,
  ) async {
    final read = await _assignment(assignment);
    if (read.failureOrNull case final f?) return Result.failure(f);
    final a = read.dataOrNull!;
    if (a.refId != exerciseId) {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Assignment content changed. Reopen the assignment.',
          cause: ExerciseFailure(9208),
        ),
      );
    }
    final skill = ExerciseSkill.values
        .where((s) => s.apiValue == a.moduleType)
        .firstOrNull;
    if (skill == null || a.createdAt == null) return const Result.success(null);
    ExerciseSummary? first;
    var page = 0;
    while (true) {
      final read = await history(skill, page: page);
      if (read.failureOrNull case final f?) return Result.failure(f);
      final data = read.dataOrNull!;
      if (data.page != page) {
        return const Result.failure(
          AppFailure(
            code: AppErrorCode.parsing,
            message: 'History page mismatch',
          ),
        );
      }
      for (final item in data.items) {
        final date = item.lastSubmittedAt;
        if (item.id != exerciseId ||
            item.attemptId == null ||
            date == null ||
            date.isBefore(a.createdAt!)) {
          continue;
        }
        if (first == null ||
            date.isBefore(first.lastSubmittedAt!) ||
            (date == first.lastSubmittedAt &&
                item.attemptId! < first.attemptId!)) {
          first = item;
        }
      }
      if (!data.hasMore) break;
      page++;
    }
    if (first == null) return const Result.success(null);
    // This is a candidate, not local eligibility: submit remains authoritative
    // for content changes, previously used results and concurrent submissions.
    return (await result(
      first.attemptId!,
    )).fold(onSuccess: Result.success, onFailure: Result.failure);
  }

  @override
  Future<Result<void>> linkAssignment(
    ExerciseAssignment assignment,
    int attemptId,
  ) async {
    final result = await assignments.submitAssignment(
      assignment.courseId,
      assignment.assignmentId,
      attemptId,
    );
    return result.fold(
      onSuccess: (_) => const Result.success(null),
      onFailure: (f) => Result.failure(
        f.cause is RoundFailureDetails
            ? AppFailure(
                code: f.code,
                message: f.message,
                cause: ExerciseFailure((f.cause! as RoundFailureDetails).code),
              )
            : f,
      ),
    );
  }
}
