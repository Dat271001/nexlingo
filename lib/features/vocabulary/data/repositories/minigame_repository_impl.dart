import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';

import '../../domain/entities/vocabulary_models.dart';
import '../../domain/entities/word_assignment.dart';
import '../../domain/entities/word_round.dart';
import '../../domain/repositories/minigame_repository.dart';
import '../api/minigame_api.dart';
import '../word_assignment_mapper.dart';
import '../word_round_mapper.dart';

final class MinigameRepositoryImpl implements MinigameRepository {
  const MinigameRepositoryImpl(
    this._api,
    this._tokens,
    this._refresh, {
    SwrCache? cache,
  }) : _cache = cache;
  final MinigameApi _api;
  final TokenManager _tokens;
  final TokenRefreshCoordinator _refresh;
  final SwrCache? _cache;

  Future<Result<T>> _call<T>(
    Future<MinigamePayload> Function() action,
    T Function(Object?) map, {
    bool write = false,
    bool learningMutation = false,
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
        throw const FormatException('Missing response data');
      }
      final value = map(j['data']);
      if (learningMutation) {
        await _cache?.invalidateWhere(
          (resource, _) => resource != CacheResource.profile,
        );
      }
      return Result.success(value);
    } on DioException catch (error) {
      if (write &&
          error.response?.statusCode == 401 &&
          revision == _tokens.sessionRevision &&
          access == _tokens.accessToken) {
        try {
          await _refresh.refreshOnce();
        } catch (_) {
          /* Coordinator owns expiration. */
        }
      }
      final failure = ExceptionMapper.toFailure(error);
      final body = error.response?.data;
      if (body is Map && body['code'] is int) {
        final data = body['data'];
        final missing = data is Map ? data['missingVocabularyIds'] : null;
        return Result.failure(
          AppFailure(
            code: failure.code,
            message: failure.message,
            cause: RoundFailureDetails(
              body['code'] as int,
              missingVocabularyIds: missing is List
                  ? List.unmodifiable(
                      missing.whereType<int>().where((id) => id > 0),
                    )
                  : const [],
            ),
          ),
        );
      }
      return Result.failure(failure);
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  static void _id(int id) {
    if (id <= 0) throw ArgumentError.value(id);
  }

  @override
  Future<Result<RoundWordList>> words(int topicId) => _call(() {
    _id(topicId);
    return _api.words(topicId);
  }, WordRoundMapper.words);
  @override
  Future<Result<WordRound>> start(int vocabularyId) => _call(
    () {
      _id(vocabularyId);
      return _api.start({'vocabularyId': vocabularyId});
    },
    (j) {
      final r = WordRoundMapper.round(j);
      if (r.vocabularyId != vocabularyId) {
        throw const FormatException('Word mismatch');
      }
      return r;
    },
    write: true,
  );
  @override
  Future<Result<WordRound>> round(int roundId) => _call(() {
    _id(roundId);
    return _api.round(roundId);
  }, (j) => _round(j, roundId));
  @override
  Future<Result<WordRound>> complete(int roundId) => _call(
    () {
      _id(roundId);
      return _api.complete(roundId);
    },
    (j) {
      final r = _round(j, roundId);
      if (!r.completed || r.score == null) {
        throw const FormatException('Incomplete result');
      }
      return r;
    },
    write: true,
    learningMutation: true,
  );
  static WordRound _round(Object? j, int id) {
    final r = WordRoundMapper.round(j);
    if (r.id != id) throw const FormatException('Round mismatch');
    return r;
  }

  @override
  Future<Result<RoundAnswer>> answer(FrozenRoundAnswer answer) => _call(
    () {
      _id(answer.roundId);
      _id(answer.questionId);
      if (answer.answer.trim().isEmpty ||
          answer.answer.length > 255 ||
          answer.attemptId.isEmpty ||
          answer.attemptId.length > 64) {
        throw ArgumentError('Invalid answer');
      }
      return _api.answer(answer.roundId, answer.questionId, {
        'answer': answer.answer,
        'attemptId': answer.attemptId,
      });
    },
    (j) {
      final a = WordRoundMapper.answer(j);
      if (a.answered.id != answer.questionId) {
        throw const FormatException('Question mismatch');
      }
      return a;
    },
    write: true,
    learningMutation: true,
  );
  @override
  Future<Result<VocabPage<WordRound>>> history({
    int? topicId,
    int? vocabularyId,
    int page = 0,
    int size = 20,
  }) => _call(() {
    if (topicId != null) _id(topicId);
    if (vocabularyId != null) _id(vocabularyId);
    _page(page, size);
    return _api.history(
      topicId: topicId,
      vocabularyId: vocabularyId,
      page: page,
      size: size,
    );
  }, WordRoundMapper.history);
  static void _page(int page, int size) {
    if (page < 0 || size < 1 || size > 100) throw ArgumentError('Invalid page');
  }

  @override
  Future<Result<RoundTopicHistory>> topicHistory(int topicId) => _call(() {
    _id(topicId);
    return _api.topicHistory(topicId);
  }, WordRoundMapper.topicHistory);
  @override
  Future<Result<VocabPage<WordAssignment>>> assignments({
    String status = 'ALL',
    int page = 0,
    int size = 20,
  }) => _call(() {
    _page(page, size);
    if (!{'ALL', 'TODO', 'SUBMITTED', 'GRADED'}.contains(status)) {
      throw ArgumentError('Invalid filter');
    }
    return _api.assignments(status: status, page: page, size: size);
  }, WordAssignmentMapper.assignments);
  @override
  Future<Result<VocabPage<WordAssignment>>> courseAssignments(
    int courseId, {
    int page = 0,
  }) => _call(() {
    _id(courseId);
    _page(page, 20);
    return _api.courseAssignments(courseId, page, 20);
  }, WordAssignmentMapper.assignments);

  @override
  Future<Result<RoundWordList>> assignmentWords(
    int courseId,
    int assignmentId,
  ) => _call(
    () {
      _id(courseId);
      _id(assignmentId);
      return _api.assignmentWords(courseId, assignmentId);
    },
    (j) {
      final w = WordRoundMapper.words(j);
      if (w.assignment?.id != assignmentId) {
        throw const FormatException('Assignment mismatch');
      }
      return w;
    },
  );
  @override
  Future<Result<WordSubmission>> submitAssignment(
    int courseId,
    int assignmentId, [
    int? resultRefId,
  ]) => _call(
    () {
      _id(courseId);
      _id(assignmentId);
      if (resultRefId != null) _id(resultRefId);
      return _api.submitAssignment(courseId, assignmentId, {
        'resultRefId': ?resultRefId,
      });
    },
    (j) => _submission(j, assignmentId, false),
    write: true,
  );
  @override
  Future<Result<WordSubmission>> submission(int courseId, int assignmentId) =>
      _call(() {
        _id(courseId);
        _id(assignmentId);
        return _api.submission(courseId, assignmentId);
      }, (j) => _submission(j, assignmentId, true));
  static WordSubmission _submission(Object? j, int id, bool detail) {
    final s = WordAssignmentMapper.submission(j, detail: detail);
    if (s.assignmentId != id) {
      throw const FormatException('Submission mismatch');
    }
    return s;
  }
}
