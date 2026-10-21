import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/cache_policy.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/learner_profile.dart';
import 'package:nexlingo/features/adaptive_learning/domain/repositories/adaptive_learning_repository.dart';
import '../domain/learning_progress.dart';
import 'learning_progress_api.dart';
import 'learning_progress_mapper.dart';

final class LearningProgressRepositoryImpl
    implements LearningProgressRepository, ProgressSnapshotRepository {
  const LearningProgressRepositoryImpl(
    this._api,
    this._adaptive,
    this._tokens, {
    SwrCache? cache,
  }) : _cache = cache;
  final SwrCache? _cache;
  final LearningProgressApi _api;
  final AdaptiveLearningRepository _adaptive;
  final TokenManager _tokens;

  CacheKey _key(String section) =>
      CacheKey(CacheResource.learningProgress, [section]);

  @override
  T? cached<T extends Object>(String section) =>
      _cache?.get<T>(_key(section), CachePolicies.metrics)?.data;

  Future<Result<T>> _revalidate<T extends Object>(
    String section,
    Future<T> Function() action,
  ) {
    final cache = _cache;
    if (cache == null || cache.accountId == null) return _read(action);
    return cache
        .read<T>(
          _key(section),
          CachePolicies.metrics,
          () => _read(action),
          force: true,
        )
        .last;
  }

  Future<Result<T>> _read<T>(Future<T> Function() action) async {
    final revision = _tokens.sessionRevision;
    try {
      final value = await action();
      if (revision != _tokens.sessionRevision) {
        return const Result.failure(
          AppFailure(
            code: AppErrorCode.unauthorized,
            message: 'Session changed',
          ),
        );
      }
      return Result.success(value);
    } catch (error) {
      final failure = error is AppFailure
          ? error
          : ExceptionMapper.toFailure(error);
      final cause = failure.cause;
      final body = cause is DioException ? cause.response?.data : null;
      return Result.failure(
        body is Map && body['code'] is int
            ? AppFailure(
                code: failure.code,
                message: failure.message,
                cause: ProgressFailureDetails(body['code'] as int),
              )
            : failure,
      );
    }
  }

  Object _data(ProgressPayload payload) {
    final j = payload.json;
    if (j['success'] != true || j['data'] == null) {
      throw const FormatException('Missing progress data');
    }
    return j['data'] as Object;
  }

  @override
  Future<Result<LearnerProfile>> profile() => _revalidate('profile', () async {
    final result = await _adaptive.getLearnerProfile();
    return switch (result) {
      Success(:final data) => data,
      Failure(:final failure) => throw failure,
    };
  });
  @override
  Future<Result<LearningProgressSummary>> summary() => _revalidate(
    'summary',
    () async => LearningProgressMapper.summary(_data(await _api.summary())),
  );
  @override
  Future<Result<LearningProgressHistory>> history(ProgressRange range) =>
      _revalidate(
        'history-${range.apiValue}',
        () async => LearningProgressMapper.history(
          _data(await _api.history(range.apiValue)),
          range,
        ),
      );
  @override
  Future<Result<LearningMilestones>> milestones() => _revalidate(
    'milestones',
    () async =>
        LearningProgressMapper.milestones(_data(await _api.milestones())),
  );
}
