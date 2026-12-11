import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';

const vocabularyTestWords = [
  VocabularyWord(
    id: 1,
    word: 'cat',
    definitionVi: 'A small pet',
    ipaTranscription: '/kaet/',
    cefrLevel: 'A1',
    audioUsUrl: 'https://example.test/cat.mp3',
    exampleSentences: [VocabularyExample(sentence: 'The cat is sleeping.')],
  ),
  VocabularyWord(
    id: 2,
    word: 'sun',
    definitionVi: 'A bright star',
    audioUsUrl: 'https://example.test/sun.mp3',
    exampleSentences: [VocabularyExample(sentence: 'The sun is shining.')],
  ),
  VocabularyWord(
    id: 3,
    word: 'tea',
    definitionVi: 'A warm drink',
    audioUkUrl: 'https://example.test/tea.mp3',
    exampleSentences: [VocabularyExample(sentence: 'I drink tea.')],
  ),
  VocabularyWord(
    id: 4,
    word: 'dog',
    definitionVi: 'A friendly pet',
    audioUsUrl: 'https://example.test/dog.mp3',
    exampleSentences: [VocabularyExample(sentence: 'The dog is running.')],
  ),
];
const vocabularyTestTopic = VocabularyTopic(
  id: 1,
  nameEn: 'Everyday',
  nameVi: 'Hang ngay',
  vocabularyCount: 4,
  masteredCount: 0,
);

class VocabularyFakeRepository extends Fake implements VocabularyRepository {
  List<VocabularyWord> words = vocabularyTestWords;
  final searches = <(int, String?, CefrLevel?, int?)>[];
  final reviews = <(int, ReviewRating, String, int)>[];
  final games = <(int, MiniGameType, bool, String, int)>[];
  Completer<Result<ReviewReceipt>>? reviewPending;
  Completer<Result<MiniGameReceipt>>? gamePending;
  bool failWrites = false, emptyDue = false;
  int summaries = 0;
  @override
  Future<Result<VocabularySummary>> getSummary() async {
    summaries++;
    return const Result.success(
      VocabularySummary(
        total: 4,
        newCount: 2,
        learningCount: 1,
        reviewingCount: 1,
        masteredCount: 0,
        dueTodayCount: 2,
      ),
    );
  }

  @override
  Future<Result<VocabularyStats>> getStats() async =>
      const Result.success(VocabularyStats(totalXp: 10, currentStreak: 1));
  @override
  Future<Result<VocabPage<VocabularyTopic>>> getTopics({
    int page = 0,
    int size = 20,
    String? nameSearch,
  }) async => const Result.success(
    VocabPage(
      items: [vocabularyTestTopic],
      page: 0,
      totalPages: 1,
      totalElements: 1,
    ),
  );
  @override
  Future<Result<VocabularyTopic>> getTopic(int id) async =>
      const Result.success(vocabularyTestTopic);
  @override
  Future<Result<VocabPage<VocabularyWord>>> getWords({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
    String? wordSearch,
    String? partOfSpeech,
  }) async {
    searches.add((page, wordSearch, cefrLevel, topicId));
    final items = words
        .where((w) => wordSearch == null || w.word.contains(wordSearch))
        .where(
          (w) => partOfSpeech == null || w.partsOfSpeech.contains(partOfSpeech),
        )
        .toList();
    return Result.success(
      VocabPage(
        items: items,
        page: page,
        totalPages: 1,
        totalElements: items.length,
      ),
    );
  }

  @override
  Future<Result<VocabularyWord>> getWord(int id) async =>
      Result.success(words.firstWhere((w) => w.id == id));
  @override
  Future<Result<VocabPage<VocabularyProgress>>> getProgress({
    int page = 0,
    int size = 20,
    VocabularyStatus? status,
    bool dueOnly = false,
  }) async => const Result.success(
    VocabPage(
      items: [
        VocabularyProgress(
          id: 1,
          vocabularyId: 1,
          word: 'cat',
          status: VocabularyStatus.learning,
        ),
      ],
      page: 0,
      totalPages: 1,
      totalElements: 1,
    ),
  );
  @override
  Future<Result<VocabPage<MiniGameHistoryItem>>> getGameHistory({
    int page = 0,
    int size = 20,
  }) async => const Result.success(
    VocabPage(items: [], page: 0, totalPages: 0, totalElements: 0),
  );
  @override
  Future<Result<VocabularyDuePage>> getDueReviews({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
  }) async => Result.success(
    VocabularyDuePage(
      items: emptyDue ? [] : words,
      dueCount: emptyDue ? 0 : words.length,
      page: 0,
      totalPages: emptyDue ? 0 : 1,
      totalElements: emptyDue ? 0 : words.length,
    ),
  );
  @override
  Future<Result<ReviewReceipt>> submitReview({
    required int vocabularyId,
    required ReviewRating rating,
    required String attemptId,
    required int durationSeconds,
  }) async {
    reviews.add((vocabularyId, rating, attemptId, durationSeconds));
    return reviewPending?.future ??
        (failWrites
            ? const Result.failure(
                AppFailure(
                  code: AppErrorCode.networkUnavailable,
                  message: 'offline',
                ),
              )
            : Result.success(
                ReviewReceipt(
                  vocabularyId: vocabularyId,
                  xpEarned: 5,
                  newStatus: VocabularyStatus.learning,
                ),
              ));
  }

  @override
  Future<Result<MiniGameReceipt>> submitGame({
    required int vocabularyId,
    required MiniGameType gameType,
    required bool isCorrect,
    required String attemptId,
    required int durationSeconds,
  }) async {
    games.add((vocabularyId, gameType, isCorrect, attemptId, durationSeconds));
    return gamePending?.future ??
        (failWrites
            ? const Result.failure(
                AppFailure(
                  code: AppErrorCode.networkUnavailable,
                  message: 'offline',
                ),
              )
            : const Result.success(MiniGameReceipt(xpEarned: 5)));
  }
}

class VocabularyFakeAudio extends Fake implements AudioPlaybackRepository {
  final states = StreamController<PlaybackState>.broadcast(sync: true);
  final played = <String>[];
  int stops = 0;
  Completer<Result<void>>? pending;
  @override
  Stream<PlaybackState> get playbackState => states.stream;
  @override
  Stream<Duration> get position => const Stream.empty();
  @override
  Future<Result<void>> playFromUrl(String url) async {
    played.add(url);
    if (pending != null) return pending!.future;
    states.add(PlaybackState.playing);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> stop() async {
    stops++;
    states.add(PlaybackState.idle);
    return const Result.success(null);
  }
}
