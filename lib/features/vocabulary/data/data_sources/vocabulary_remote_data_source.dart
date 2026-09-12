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
  const ApiVocabularyRemoteDataSource(this._api);
  final VocabularyApi _api;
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
  }) => _api.getWords(
    page: page,
    size: size,
    topicId: topicId,
    cefrLevel: cefrLevel,
    wordSearch: wordSearch,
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
  ) => _api.submitReview(request);
  @override
  Future<VocabularyEnvelopeDto<VocabularyMiniGameReceiptDto>> submitGame(
    VocabularyMiniGameRequestDto request,
  ) => _api.submitGame(request);
  @override
  Future<VocabularyEnvelopeDto<VocabularyPageDto<VocabularyMiniGameHistoryDto>>>
  getGameHistory({int page = 0, int size = 20}) =>
      _api.getGameHistory(page: page, size: size);
}
