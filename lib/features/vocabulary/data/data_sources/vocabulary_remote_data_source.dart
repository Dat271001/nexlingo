import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/features/vocabulary/data/api/vocabulary_api.dart';
import 'package:nexlingo/features/vocabulary/data/dto/vocabulary_dtos.dart';

abstract interface class VocabularyRemoteDataSource {
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyTopicDto>>>
  getTopics({int page = 0, int size = 20, String? nameSearch});
  Future<VocabularyEnvelopeDto<VocabularyTopicDto>> getTopic(int id);
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyWordDto>>> getWords({
    int page = 0,
    int size = 20,
    int? topicId,
    String? cefrLevel,
    String? wordSearch,
    String? partOfSpeech,
  });
  Future<VocabularyEnvelopeDto<VocabularyWordDto>> getWord(int id);
  Future<VocabularyEnvelopeDto<VocabularySummaryDto>> getSummary();
  Future<VocabularyEnvelopeDto<VocabularyStatsDto>> getStats();
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyProgressDto>>>
  getProgress({
    int page = 0,
    int size = 20,
    String? status,
    bool dueOnly = false,
  });
  Future<VocabularyEnvelopeDto<VocabularyDuePageDto>> getDueReviews({
    int page = 0,
    int size = 20,
    int? topicId,
    String? cefrLevel,
  });
  Future<VocabularyEnvelopeDto<VocabularyReviewReceiptDto>> submitReview(
    VocabularyReviewRequestDto request,
  );
  Future<VocabularyEnvelopeDto<VocabularyMiniGameReceiptDto>> submitGame(
    VocabularyMiniGameRequestDto request,
  );
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyMiniGameHistoryDto>>>
  getGameHistory({int page = 0, int size = 20});
}

final class ApiVocabularyRemoteDataSource
    implements VocabularyRemoteDataSource {
  const ApiVocabularyRemoteDataSource(
    this._api, {
    required TokenManager tokenManager,
    required TokenRefreshCoordinator refreshCoordinator,
  }) : _tokenManager = tokenManager,
       _refreshCoordinator = refreshCoordinator;
  final VocabularyApi _api;
  final TokenManager _tokenManager;
  final TokenRefreshCoordinator _refreshCoordinator;

  Future<T> _submit<T>(Future<T> Function() operation) async {
    final revision = _tokenManager.sessionRevision;
    final accessToken = _tokenManager.accessToken;
    try {
      return await operation();
    } on DioException catch (error) {
      if (error.response?.statusCode == 401 &&
          revision == _tokenManager.sessionRevision &&
          accessToken == _tokenManager.accessToken) {
        // Recover credentials only. The learner explicitly retries the frozen
        // attempt; a POST must never be replayed by this data source.
        try {
          await _refreshCoordinator.refreshOnce();
        } catch (_) {
          // The existing coordinator owns session expiration. Preserve the
          // original request failure for the repository's error mapping.
        }
      }
      rethrow;
    }
  }

  @override
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyTopicDto>>>
  getTopics({int page = 0, int size = 20, String? nameSearch}) =>
      _api.getTopics(page: page, size: size, nameSearch: nameSearch);
  @override
  Future<VocabularyEnvelopeDto<VocabularyTopicDto>> getTopic(int id) =>
      _api.getTopic(id);
  @override
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyWordDto>>> getWords({
    int page = 0,
    int size = 20,
    int? topicId,
    String? cefrLevel,
    String? wordSearch,
    String? partOfSpeech,
  }) => _api.getWords(
    page: page,
    size: size,
    topicId: topicId,
    cefrLevel: cefrLevel,
    wordSearch: wordSearch,
    partOfSpeech: partOfSpeech,
  );
  @override
  Future<VocabularyEnvelopeDto<VocabularyWordDto>> getWord(int id) =>
      _api.getWord(id);
  @override
  Future<VocabularyEnvelopeDto<VocabularySummaryDto>> getSummary() =>
      _api.getSummary();
  @override
  Future<VocabularyEnvelopeDto<VocabularyStatsDto>> getStats() =>
      _api.getStats();
  @override
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyProgressDto>>>
  getProgress({
    int page = 0,
    int size = 20,
    String? status,
    bool dueOnly = false,
  }) => _api.getProgress(
    page: page,
    size: size,
    status: status,
    dueOnly: dueOnly,
  );
  @override
  Future<VocabularyEnvelopeDto<VocabularyDuePageDto>> getDueReviews({
    int page = 0,
    int size = 20,
    int? topicId,
    String? cefrLevel,
  }) => _api.getDueReviews(
    page: page,
    size: size,
    topicId: topicId,
    cefrLevel: cefrLevel,
  );
  @override
  Future<VocabularyEnvelopeDto<VocabularyReviewReceiptDto>> submitReview(
    VocabularyReviewRequestDto request,
  ) => _submit(() => _api.submitReview(request));
  @override
  Future<VocabularyEnvelopeDto<VocabularyMiniGameReceiptDto>> submitGame(
    VocabularyMiniGameRequestDto request,
  ) => _submit(() => _api.submitGame(request));
  @override
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyMiniGameHistoryDto>>>
  getGameHistory({int page = 0, int size = 20}) =>
      _api.getGameHistory(page: page, size: size);
}
