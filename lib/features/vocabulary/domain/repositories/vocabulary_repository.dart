import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';

abstract interface class VocabularyRepository {
  Future<Result<VocabPage<VocabularyTopic>>> getTopics({
    int page = 0,
    int size = 20,
    String? nameSearch,
  });

  Future<Result<VocabularyTopic>> getTopic(int id);

  Future<Result<VocabPage<VocabularyWord>>> getWords({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
    String? wordSearch,
    String? partOfSpeech,
  });

  Future<Result<VocabularyWord>> getWord(int id);
  Future<Result<VocabularySummary>> getSummary();
  Future<Result<VocabularyStats>> getStats();

  Future<Result<VocabPage<VocabularyProgress>>> getProgress({
    int page = 0,
    int size = 20,
    VocabularyStatus? status,
    bool dueOnly = false,
  });

  Future<Result<VocabularyDuePage>> getDueReviews({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
  });

  Future<Result<ReviewReceipt>> submitReview({
    required int vocabularyId,
    required ReviewRating rating,
    required String attemptId,
    required int durationSeconds,
  });

  Future<Result<MiniGameReceipt>> submitGame({
    required int vocabularyId,
    required MiniGameType gameType,
    required bool isCorrect,
    required String attemptId,
    required int durationSeconds,
  });

  Future<Result<VocabPage<MiniGameHistoryItem>>> getGameHistory({
    int page = 0,
    int size = 20,
  });
}
