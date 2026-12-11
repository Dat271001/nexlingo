import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/mini_game_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/srs_review_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/word_session_state.dart';

const words = <VocabularyWord>[
  VocabularyWord(
    id: 1,
    word: 'cat',
    audioUsUrl: 'https://example.test/cat.mp3',
  ),
  VocabularyWord(
    id: 2,
    word: 'sun',
    audioUsUrl: 'https://example.test/sun.mp3',
  ),
  VocabularyWord(
    id: 3,
    word: 'tea',
    audioUsUrl: 'https://example.test/tea.mp3',
  ),
  VocabularyWord(
    id: 4,
    word: 'dog',
    audioUsUrl: 'https://example.test/dog.mp3',
  ),
];

class FakeRepository extends Fake implements VocabularyRepository {
  final reviews = <(int, ReviewRating, String, int)>[];
  final games = <(int, MiniGameType, bool, String, int)>[];
  Completer<Result<ReviewReceipt>>? pendingReview;
  bool failGame = false;
  @override
  Future<Result<VocabularyDuePage>> getDueReviews({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
  }) async => const Result.success(
    VocabularyDuePage(
      items: words,
      dueCount: 4,
      page: 0,
      totalPages: 1,
      totalElements: 4,
    ),
  );
  @override
  Future<Result<VocabPage<VocabularyWord>>> getWords({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
    String? wordSearch,
    String? partOfSpeech,
  }) async => const Result.success(
    VocabPage(items: words, page: 0, totalPages: 1, totalElements: 4),
  );
  @override
  Future<Result<ReviewReceipt>> submitReview({
    required int vocabularyId,
    required ReviewRating rating,
    required String attemptId,
    required int durationSeconds,
  }) async {
    reviews.add((vocabularyId, rating, attemptId, durationSeconds));
    return pendingReview?.future ??
        Result.success(ReviewReceipt(vocabularyId: vocabularyId));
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
    return failGame
        ? const Result.failure(
            AppFailure(code: AppErrorCode.server, message: 'failed'),
          )
        : const Result.success(MiniGameReceipt(xpEarned: 5));
  }
}

void main() {
  test(
    'rating before reveal locks duplicate submission while pending',
    () async {
      final repo = FakeRepository()..pendingReview = Completer();
      final cubit = SrsReviewCubit(repository: repo);
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.revealed, false);
      final submit = cubit.rate(ReviewRating.good);
      expect(cubit.state.status, WordSessionStatus.submitting);
      for (final rating in ReviewRating.values) {
        unawaited(cubit.rate(rating));
      }
      expect(repo.reviews, hasLength(1));
      expect(repo.reviews.single.$1, 1);
      expect(repo.reviews.single.$2, ReviewRating.good);
      expect(repo.reviews.single.$3, isNotEmpty);
      repo.pendingReview!.complete(
        const Result.success(ReviewReceipt(vocabularyId: 1)),
      );
      await submit;
      expect(cubit.state.status, WordSessionStatus.submitted);
      expect(cubit.state.reviewed, 1);
      expect(cubit.state.selectedRating, ReviewRating.good);
      expect(repo.reviews, hasLength(1));
    },
  );
  testWidgets(
    'game retry preserves identity answer and duration after failure',
    (tester) async {
      final repo = FakeRepository()..failGame = true;
      final cubit = MiniGameCubit(
        repository: repo,
        gameType: MiniGameType.listenChoose,
      );
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.choose(1);
      await cubit.choose(2);
      expect(repo.games, hasLength(1));
      repo.failGame = false;
      await tester.pump(const Duration(seconds: 1));
      expect(repo.games, hasLength(2));
      expect(repo.games[1], repo.games[0]);
    },
  );
}
