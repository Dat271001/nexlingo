import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';

class VocabularySessionLoader {
  VocabularySessionLoader({
    required VocabularyRepository repository,
    this.maxPoolSize = 80,
    this.pageSize = 20,
  }) : _repository = repository;

  final VocabularyRepository _repository;
  final int maxPoolSize;
  final int pageSize;

  Future<Result<List<VocabularyWord>>> flashcards({
    int? topicId,
    CefrLevel? cefrLevel,
    int? wordId,
    int limit = 20,
  }) async {
    if (wordId != null) {
      final result = await _repository.getWord(wordId);
      return result.fold(
        onSuccess: (word) => Result.success([word]),
        onFailure: Result.failure,
      );
    }
    return _pool(
      topicId: topicId,
      cefrLevel: cefrLevel,
      limit: limit.clamp(1, maxPoolSize),
    );
  }

  Future<Result<List<VocabularyWord>>> gamePool({
    int? topicId,
    CefrLevel? cefrLevel,
  }) async {
    final scoped = await _pool(
      topicId: topicId,
      cefrLevel: cefrLevel,
      limit: maxPoolSize,
    );
    if (scoped.isFailure ||
        (topicId == null && cefrLevel == null) ||
        scoped.dataOrNull!.length >= maxPoolSize) {
      return scoped;
    }
    final broader = await _pool(limit: maxPoolSize - scoped.dataOrNull!.length);
    if (broader.isFailure) return scoped.dataOrNull!.isEmpty ? broader : scoped;
    final records = <int, VocabularyWord>{
      for (final word in [...scoped.dataOrNull!, ...broader.dataOrNull!])
        word.id: word,
    };
    return Result.success(List.unmodifiable(records.values.take(maxPoolSize)));
  }

  Future<Result<List<VocabularyWord>>> _pool({
    int? topicId,
    CefrLevel? cefrLevel,
    required int limit,
  }) async {
    final words = <int, VocabularyWord>{};
    final maxPages = (limit / pageSize).ceil();
    for (var page = 0; page < maxPages; page++) {
      final result = await _repository.getWords(
        page: page,
        size: pageSize,
        topicId: topicId,
        cefrLevel: cefrLevel,
      );
      if (result.isFailure) {
        return words.isEmpty
            ? Result.failure(result.failureOrNull!)
            : Result.success(List.unmodifiable(words.values));
      }
      final data = result.dataOrNull!;
      final before = words.length;
      for (final word in data.items) {
        if (words.length < limit) words.putIfAbsent(word.id, () => word);
      }
      if (!data.hasMore || words.length >= limit || words.length == before) {
        break;
      }
    }
    return Result.success(List.unmodifiable(words.values));
  }

  Future<Result<VocabularyDuePage>> dueBatch({
    int? topicId,
    CefrLevel? cefrLevel,
    int limit = 20,
  }) => _repository.getDueReviews(
    page: 0,
    size: limit.clamp(1, maxPoolSize),
    topicId: topicId,
    cefrLevel: cefrLevel,
  );
}
