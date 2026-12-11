import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';

/// Finite reads may emit a usable snapshot followed by a backend result.
abstract interface class VocabularyReadRepository
    implements VocabularyRepository {
  Stream<Result<VocabularyStats>> watchStats({bool force = false});
  Stream<Result<VocabularySummary>> watchSummary({bool force = false});
  Stream<Result<VocabPage<VocabularyTopic>>> watchTopics({
    int page = 0,
    int size = 20,
    String? nameSearch,
    bool force = false,
  });
  Stream<Result<VocabularyTopic>> watchTopic(int id, {bool force = false});
  Stream<Result<VocabPage<VocabularyWord>>> watchWords({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
    String? wordSearch,
    String? partOfSpeech,
    bool force = false,
  });
  Stream<Result<VocabularyWord>> watchWord(int id, {bool force = false});
  Stream<Result<VocabPage<VocabularyProgress>>> watchProgress({
    int page = 0,
    int size = 20,
    VocabularyStatus? status,
    bool dueOnly = false,
    bool force = false,
  });
  Stream<Result<VocabPage<MiniGameHistoryItem>>> watchGameHistory({
    int page = 0,
    int size = 20,
    bool force = false,
  });
}

extension VocabularyReads on VocabularyRepository {
  Stream<Result<VocabularyStats>> watchStats({bool force = false}) =>
      this is VocabularyReadRepository
      ? (this as VocabularyReadRepository).watchStats(force: force)
      : Stream.fromFuture(getStats());
  Stream<Result<VocabularySummary>> watchSummary({bool force = false}) =>
      this is VocabularyReadRepository
      ? (this as VocabularyReadRepository).watchSummary(force: force)
      : Stream.fromFuture(getSummary());
  Stream<Result<VocabPage<VocabularyTopic>>> watchTopics({
    int page = 0,
    int size = 20,
    String? nameSearch,
    bool force = false,
  }) => this is VocabularyReadRepository
      ? (this as VocabularyReadRepository).watchTopics(
          page: page,
          size: size,
          nameSearch: nameSearch,
          force: force,
        )
      : Stream.fromFuture(
          getTopics(page: page, size: size, nameSearch: nameSearch),
        );
  Stream<Result<VocabularyTopic>> watchTopic(int id, {bool force = false}) =>
      this is VocabularyReadRepository
      ? (this as VocabularyReadRepository).watchTopic(id, force: force)
      : Stream.fromFuture(getTopic(id));
  Stream<Result<VocabPage<VocabularyWord>>> watchWords({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
    String? wordSearch,
    String? partOfSpeech,
    bool force = false,
  }) => this is VocabularyReadRepository
      ? (this as VocabularyReadRepository).watchWords(
          page: page,
          size: size,
          topicId: topicId,
          cefrLevel: cefrLevel,
          wordSearch: wordSearch,
          partOfSpeech: partOfSpeech,
          force: force,
        )
      : Stream.fromFuture(
          getWords(
            page: page,
            size: size,
            topicId: topicId,
            cefrLevel: cefrLevel,
            wordSearch: wordSearch,
            partOfSpeech: partOfSpeech,
          ),
        );
  Stream<Result<VocabularyWord>> watchWord(int id, {bool force = false}) =>
      this is VocabularyReadRepository
      ? (this as VocabularyReadRepository).watchWord(id, force: force)
      : Stream.fromFuture(getWord(id));
  Stream<Result<VocabPage<VocabularyProgress>>> watchProgress({
    int page = 0,
    int size = 20,
    VocabularyStatus? status,
    bool dueOnly = false,
    bool force = false,
  }) => this is VocabularyReadRepository
      ? (this as VocabularyReadRepository).watchProgress(
          page: page,
          size: size,
          status: status,
          dueOnly: dueOnly,
          force: force,
        )
      : Stream.fromFuture(
          getProgress(page: page, size: size, status: status, dueOnly: dueOnly),
        );
  Stream<Result<VocabPage<MiniGameHistoryItem>>> watchGameHistory({
    int page = 0,
    int size = 20,
    bool force = false,
  }) => this is VocabularyReadRepository
      ? (this as VocabularyReadRepository).watchGameHistory(
          page: page,
          size: size,
          force: force,
        )
      : Stream.fromFuture(getGameHistory(page: page, size: size));
}
