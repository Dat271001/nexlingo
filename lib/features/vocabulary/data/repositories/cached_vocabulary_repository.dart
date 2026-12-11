import 'package:nexlingo/core/cache/cache_key.dart';
import 'package:nexlingo/core/cache/cache_policy.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/vocabulary_cache_codecs.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_reads.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';

final class CachedVocabularyRepository implements VocabularyReadRepository {
  CachedVocabularyRepository(this._remote, this._cache);
  final VocabularyRepository _remote;
  final SwrCache _cache;

  @override
  Stream<Result<VocabularyStats>> watchStats({bool force = false}) =>
      _cache.read(
        CacheKeys.stats,
        CachePolicies.metrics,
        _remote.getStats,
        force: force,
        codec: VocabularyCacheCodecs.stats,
      );
  @override
  Stream<Result<VocabularySummary>> watchSummary({bool force = false}) =>
      _cache.read(
        CacheKeys.summary,
        CachePolicies.metrics,
        _remote.getSummary,
        force: force,
        codec: VocabularyCacheCodecs.summary,
      );
  @override
  Stream<Result<VocabPage<VocabularyTopic>>> watchTopics({
    int page = 0,
    int size = 20,
    String? nameSearch,
    bool force = false,
  }) => _cache.read(
    CacheKeys.topics(page, size, nameSearch),
    CachePolicies.vocabulary,
    () => _remote.getTopics(page: page, size: size, nameSearch: nameSearch),
    force: force,
    codec: VocabularyCacheCodecs.topics,
  );
  @override
  Stream<Result<VocabularyTopic>> watchTopic(int id, {bool force = false}) =>
      _cache.read(
        CacheKeys.topic(id),
        CachePolicies.vocabulary,
        () => _remote.getTopic(id),
        force: force,
        codec: VocabularyCacheCodecs.topic,
      );
  @override
  Stream<Result<VocabPage<VocabularyWord>>> watchWords({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
    String? wordSearch,
    String? partOfSpeech,
    bool force = false,
  }) => _cache.read(
    CacheKeys.words(
      page,
      size,
      topicId,
      cefrLevel?.name,
      wordSearch,
      partOfSpeech: partOfSpeech,
    ),
    CachePolicies.vocabulary,
    () => _remote.getWords(
      page: page,
      size: size,
      topicId: topicId,
      cefrLevel: cefrLevel,
      wordSearch: wordSearch,
      partOfSpeech: partOfSpeech,
    ),
    force: force,
  );
  @override
  Stream<Result<VocabularyWord>> watchWord(int id, {bool force = false}) =>
      _cache.read(
        CacheKeys.word(id),
        CachePolicies.vocabulary,
        () => _remote.getWord(id),
        force: force,
      );
  @override
  Stream<Result<VocabPage<VocabularyProgress>>> watchProgress({
    int page = 0,
    int size = 20,
    VocabularyStatus? status,
    bool dueOnly = false,
    bool force = false,
  }) => _cache.read(
    CacheKeys.progress(page, size, status?.name, dueOnly),
    CachePolicies.metrics,
    () => _remote.getProgress(
      page: page,
      size: size,
      status: status,
      dueOnly: dueOnly,
    ),
    force: force,
  );
  @override
  Stream<Result<VocabPage<MiniGameHistoryItem>>> watchGameHistory({
    int page = 0,
    int size = 20,
    bool force = false,
  }) => _cache.read(
    CacheKeys.gameHistory(page, size),
    CachePolicies.metrics,
    () => _remote.getGameHistory(page: page, size: size),
    force: force,
  );

  @override
  Future<Result<VocabularyStats>> getStats() => watchStats().first;
  @override
  Future<Result<VocabularySummary>> getSummary() => watchSummary().first;
  @override
  Future<Result<VocabPage<VocabularyTopic>>> getTopics({
    int page = 0,
    int size = 20,
    String? nameSearch,
  }) => watchTopics(page: page, size: size, nameSearch: nameSearch).first;
  @override
  Future<Result<VocabularyTopic>> getTopic(int id) => watchTopic(id).first;
  @override
  Future<Result<VocabPage<VocabularyWord>>> getWords({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
    String? wordSearch,
    String? partOfSpeech,
  }) => watchWords(
    page: page,
    size: size,
    topicId: topicId,
    cefrLevel: cefrLevel,
    wordSearch: wordSearch,
    partOfSpeech: partOfSpeech,
  ).first;
  @override
  Future<Result<VocabularyWord>> getWord(int id) => watchWord(id).first;
  @override
  Future<Result<VocabPage<VocabularyProgress>>> getProgress({
    int page = 0,
    int size = 20,
    VocabularyStatus? status,
    bool dueOnly = false,
  }) => watchProgress(
    page: page,
    size: size,
    status: status,
    dueOnly: dueOnly,
  ).first;
  @override
  Future<Result<VocabPage<MiniGameHistoryItem>>> getGameHistory({
    int page = 0,
    int size = 20,
  }) => watchGameHistory(page: page, size: size).first;

  // Due queues and receipts are never stale snapshots.
  @override
  Future<Result<VocabularyDuePage>> getDueReviews({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
  }) => _remote.getDueReviews(
    page: page,
    size: size,
    topicId: topicId,
    cefrLevel: cefrLevel,
  );
  @override
  Future<Result<ReviewReceipt>> submitReview({
    required int vocabularyId,
    required ReviewRating rating,
    required String attemptId,
    required int durationSeconds,
  }) async {
    final generation = _cache.generation;
    final result = await _remote.submitReview(
      vocabularyId: vocabularyId,
      rating: rating,
      attemptId: attemptId,
      durationSeconds: durationSeconds,
    );
    if (result.isSuccess && generation == _cache.generation) {
      await _invalidate(vocabularyId, game: false);
    }
    return result;
  }

  @override
  Future<Result<MiniGameReceipt>> submitGame({
    required int vocabularyId,
    required MiniGameType gameType,
    required bool isCorrect,
    required String attemptId,
    required int durationSeconds,
  }) async {
    final generation = _cache.generation;
    final result = await _remote.submitGame(
      vocabularyId: vocabularyId,
      gameType: gameType,
      isCorrect: isCorrect,
      attemptId: attemptId,
      durationSeconds: durationSeconds,
    );
    if (result.isSuccess && generation == _cache.generation) {
      await _invalidate(vocabularyId, game: true);
    }
    return result;
  }

  Future<void> _invalidate(int word, {required bool game}) =>
      _cache.invalidateWhere(
        (resource, args) => switch (resource) {
          CacheResource.stats ||
          CacheResource.summary ||
          CacheResource.progress ||
          CacheResource.topics ||
          CacheResource.topic ||
          CacheResource.words => true,
          CacheResource.word => args.first == word,
          CacheResource.gameHistory => game,
          _ => false,
        },
      );
}
