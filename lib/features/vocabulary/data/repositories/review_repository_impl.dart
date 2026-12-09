import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import '../../domain/entities/review_session.dart';
import '../../domain/repositories/review_repository.dart';
import '../api/review_api.dart';
import '../dto/review_mapper.dart';

final class ReviewRepositoryImpl implements ReviewRepository {
  const ReviewRepositoryImpl(
    this._api,
    this._tokens,
    this._refresh, {
    SwrCache? cache,
  }) : _cache = cache;
  final ReviewApi _api;
  final TokenManager _tokens;
  final TokenRefreshCoordinator _refresh;
  final SwrCache? _cache;
  Future<Result<T>> _call<T>(
    Future<ReviewPayload> Function() action,
    T Function(Object?) map, {
    bool write = false,
    bool mutation = false,
  }) async {
    final revision = _tokens.sessionRevision, access = _tokens.accessToken;
    try {
      final j = (await action()).json;
      if (revision != _tokens.sessionRevision) {
        return const Result.failure(
          AppFailure(
            code: AppErrorCode.unauthorized,
            message: 'Session changed',
          ),
        );
      }
      if (j['success'] != true || j['data'] == null) {
        throw const FormatException('Invalid review envelope');
      }
      final value = map(j['data']);
      final recovered =
          value is ReviewSession &&
          value.exercises.any((e) => e.result != null);
      if (mutation || recovered) {
        final wordsChanged =
            value is! ReviewAnswerResult || value.wordResults.isNotEmpty;
        final wordIds = value is ReviewAnswerResult
            ? value.wordResults.map((w) => w.vocabularyId).toSet()
            : null;
        await _cache?.invalidateWhere(
          (r, args) => switch (r) {
            CacheResource.stats || CacheResource.learningProgress => true,
            CacheResource.word =>
              wordsChanged &&
                  (wordIds == null || wordIds.contains(args.firstOrNull)),
            CacheResource.summary ||
            CacheResource.progress ||
            CacheResource.topics ||
            CacheResource.topic ||
            CacheResource.words => wordsChanged,
            _ => false,
          },
        );
      }
      return Result.success(value);
    } on DioException catch (e) {
      if (write &&
          e.response?.statusCode == 401 &&
          revision == _tokens.sessionRevision &&
          access == _tokens.accessToken) {
        try {
          await _refresh.refreshOnce();
        } catch (_) {
          /* Coordinator owns expiration. */
        }
      }
      final f = ExceptionMapper.toFailure(e), body = e.response?.data;
      final code = body is Map ? body['code'] : null;
      final problem = switch (code) {
        9600 => ReviewProblem.noDue,
        9601 => ReviewProblem.missing,
        9602 => ReviewProblem.ended,
        9603 => ReviewProblem.position,
        9604 => ReviewProblem.hint,
        9605 => ReviewProblem.answer,
        9606 => ReviewProblem.alreadyKnown,
        _ => null,
      };
      return Result.failure(
        problem == null
            ? f
            : AppFailure(
                code: f.code,
                message: 'Review operation unavailable',
                cause: problem,
              ),
      );
    } catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  static void _id(int id) {
    if (id <= 0) throw const FormatException('Invalid review identity');
  }

  @override
  Future<Result<ReviewSession>> start({int? words, int? topicId}) => _call(
    () {
      if (words != null && (words < 1 || words > 20)) {
        throw const FormatException('Invalid word count');
      }
      if (topicId != null) _id(topicId);
      return _api.start({'words': ?words, 'topicId': ?topicId});
    },
    ReviewMapper.session,
    write: true,
  );
  @override
  Future<Result<ReviewSession>> session(int id) => _call(
    () {
      _id(id);
      return _api.session(id);
    },
    (v) {
      final s = ReviewMapper.session(v);
      if (s.id != id) throw const FormatException('Session mismatch');
      return s;
    },
  );
  @override
  Future<Result<ReviewHint>> hint(int id, int position) => _call(
    () {
      _id(id);
      _id(position);
      return _api.hint(id, position);
    },
    (v) {
      final j = ReviewMapper.object(v);
      if (j['position'] != position) {
        throw const FormatException('Position mismatch');
      }
      return ReviewMapper.hint(j['hint']);
    },
    write: true,
  );
  @override
  Future<Result<ReviewAnswerResult>> answer(
    int id,
    int position,
    ReviewSubmission submission,
  ) => _call(
    () {
      _id(id);
      _id(position);
      final answer = submission.answer, pairs = submission.pairs;
      if (submission.responseMs < 0 ||
          (answer == null) == pairs.isEmpty ||
          (answer != null && (answer.trim().isEmpty || answer.length > 500)) ||
          pairs.length > 6 ||
          pairs.any(
            (p) => p.vocabularyId <= 0 || p.key.isEmpty || p.key.length > 2,
          ) ||
          pairs.map((p) => p.vocabularyId).toSet().length != pairs.length) {
        throw const FormatException('Invalid review submission');
      }
      return _api.answer(id, position, {
        'answer': ?answer,
        if (pairs.isNotEmpty)
          'pairs': pairs
              .map((p) => {'vocabularyId': p.vocabularyId, 'key': p.key})
              .toList(),
        'responseMs': submission.responseMs,
      });
    },
    (v) {
      final a = ReviewMapper.answer(v);
      if (a.position != position) {
        throw const FormatException('Position mismatch');
      }
      return a;
    },
    write: true,
    mutation: true,
  );
  @override
  Future<Result<ReviewSummary>> complete(int id) => _call(
    () {
      _id(id);
      return _api.complete(id);
    },
    (v) {
      final s = ReviewMapper.summary(v);
      if (s.sessionId != id) throw const FormatException('Session mismatch');
      return s;
    },
    write: true,
    mutation: true,
  );
  @override
  Future<Result<ReviewSession>> known(int vocabularyId) => _call(
    () {
      _id(vocabularyId);
      return _api.known(vocabularyId);
    },
    ReviewMapper.session,
    write: true,
  );
  @override
  Future<Result<ReviewWordHistory>> history(int vocabularyId) => _call(
    () {
      _id(vocabularyId);
      return _api.history(vocabularyId);
    },
    (v) {
      final h = ReviewMapper.history(v);
      if (h.vocabularyId != vocabularyId) {
        throw const FormatException('Word mismatch');
      }
      return h;
    },
  );
}
