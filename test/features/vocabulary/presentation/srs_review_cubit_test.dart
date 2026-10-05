import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_review_failure.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/srs_review_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/word_session_state.dart';

import '../helpers/vocabulary_fakes.dart';

void main() {
  for (final mode in VocabularyFlashcardMode.values) {
    testWidgets('$mode reveals without mutation; all cards require assessment', (
      tester,
    ) async {
      final repo = _Repository()..words = vocabularyTestWords.take(2).toList();
      final clock = _Clock();
      final cubit = SrsReviewCubit(repository: repo, mode: mode, clock: clock);
      await cubit.load();
      expect(repo.dueReads, mode == VocabularyFlashcardMode.review ? 1 : 0);
      expect(
        repo.searches.length,
        mode == VocabularyFlashcardMode.learning ? 1 : 0,
      );
      expect(
        cubit.state.dueCount,
        mode == VocabularyFlashcardMode.review ? 2 : null,
      );
      cubit.reveal();
      cubit.next();
      expect(repo.reviews, isEmpty);
      expect(cubit.state.index, 0);
      clock.advance(4);
      await cubit.rate(ReviewRating.good);
      expect(cubit.state.status, WordSessionStatus.submitted);
      expect(cubit.state.receipt!.newStatus, VocabularyStatus.learning);
      expect(cubit.state.reviewed, 1);
      await tester.pump(SrsReviewCubit.feedbackDuration);
      expect(cubit.state.index, 1);
      expect(cubit.state.revealed, false);
      expect(cubit.state.status, WordSessionStatus.ready);
      clock.advance(2);
      cubit.pause();
      clock.advance(100);
      cubit.resume();
      clock.advance(1);
      await cubit.rate(ReviewRating.again);
      expect(repo.reviews.map((r) => r.$4), [4, 3]);
      expect(repo.reviews[0].$3, isNot(repo.reviews[1].$3));
      expect(
        repo.reviews[0].$3,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
      await tester.pump(SrsReviewCubit.feedbackDuration);
      expect(cubit.state.status, WordSessionStatus.complete);
      expect(cubit.state.reviewed, 2);
      expect(cubit.state.earnedXp, 10);
      expect(clock.isRunning, false);
      expect(repo.dueReads, mode == VocabularyFlashcardMode.review ? 1 : 0);
      await cubit.close();
    });
  }

  for (final rating in ReviewRating.values) {
    testWidgets('$rating double submit/retry keeps the entire frozen payload', (
      tester,
    ) async {
      final repo = _Repository()..reviewPending = Completer();
      final clock = _Clock();
      final cubit = SrsReviewCubit(repository: repo, clock: clock);
      await cubit.load();
      cubit.reveal();
      clock.advance(6);
      final submit = cubit.rate(rating);
      await cubit.rate(ReviewRating.easy);
      await cubit.retry();
      await cubit.load();
      expect(repo.reviews, hasLength(1));
      repo.reviewPending!.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.timeout, message: 'timeout'),
        ),
      );
      await submit;
      expect(cubit.state.current!.id, 1);
      expect(cubit.state.revealed, true);
      expect(cubit.state.selectedRating, rating);
      expect(cubit.state.reviewed, 0);
      clock.advance(20);
      await cubit.rate(
        rating == ReviewRating.again ? ReviewRating.easy : ReviewRating.again,
      );
      expect(repo.reviews, hasLength(1));
      expect(
        cubit.state.failure?.cause,
        VocabularyReviewFailure.unconfirmedAttempt,
      );
      repo.reviewPending = Completer();
      final retry = cubit.rate(rating);
      await cubit.rate(rating);
      expect(repo.reviews, hasLength(2));
      expect(repo.reviews.last, repo.reviews.first);
      expect(repo.reviews.last.$2, rating);
      expect(repo.reviews.last.$4, 6);
      final receipt = ReviewReceipt(
        vocabularyId: 1,
        previousStatus: VocabularyStatus.mastered,
        newStatus: VocabularyStatus.learning,
        nextReviewAt: DateTime.utc(2030, 6, 1),
        intervalDays: 17,
        xpEarned: 0,
        totalXp: 800,
        currentStreak: 4,
      );
      repo.reviewPending!.complete(Result.success(receipt));
      await retry;
      expect(cubit.state.receipt, same(receipt));
      expect(cubit.state.hasXp, true);
      expect(cubit.state.earnedXp, 0);
      await tester.pump(SrsReviewCubit.feedbackDuration);
      expect(cubit.state.index, 1);
      await cubit.close();
    });
  }

  testWidgets(
    'accepted feedback pauses in background then advances only once',
    (tester) async {
      final repo = _Repository()..reviewPending = Completer();
      final cubit = SrsReviewCubit(repository: repo);
      await cubit.load();
      cubit.reveal();
      final submit = cubit.rate(ReviewRating.good);
      cubit.pause();
      repo.reviewPending!.complete(
        const Result.success(ReviewReceipt(vocabularyId: 1)),
      );
      await submit;
      await tester.pump(const Duration(minutes: 1));
      expect(cubit.state.index, 0);
      cubit.resume();
      await tester.pump(SrsReviewCubit.feedbackDuration);
      expect(cubit.state.index, 1);
      await tester.pump(const Duration(seconds: 2));
      expect(cubit.state.index, 1);
      await cubit.close();
    },
  );

  testWidgets('8005 keeps the card and allows a different explicit rating', (
    tester,
  ) async {
    final repo = _Repository()..reviewPending = Completer();
    final cubit = SrsReviewCubit(repository: repo);
    await cubit.load();
    final submit = cubit.rate(ReviewRating.good);
    expect(cubit.state.revealed, false);
    repo.reviewPending!.complete(
      const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'missing progress',
          cause: VocabularyReviewFailure.progressMissing,
        ),
      ),
    );
    await submit;
    expect(cubit.state.index, 0);
    expect(cubit.state.reviewed, 0);
    expect(cubit.state.earnedXp, 0);
    repo.reviewPending = null;
    await cubit.rate(ReviewRating.again);
    expect(repo.reviews, hasLength(2));
    expect(repo.reviews.last.$2, ReviewRating.again);
    expect(repo.reviews.last.$3, isNot(repo.reviews.first.$3));
    await cubit.close();
  });

  testWidgets('disposal/account change cancels accepted auto-advance', (
    tester,
  ) async {
    final revision = VocabularyRevision();
    final cubit = SrsReviewCubit(repository: _Repository(), revision: revision);
    await cubit.load();
    cubit.reveal();
    await cubit.rate(ReviewRating.good);
    revision.reset();
    await tester.pump(SrsReviewCubit.feedbackDuration);
    expect(cubit.state.index, 0);
    await cubit.load();
    expect(cubit.state.status, WordSessionStatus.submitted);
    await cubit.close();
    await revision.close();
  });

  test(
    'zero due is ready empty, not a fabricated completed assessment',
    () async {
      final repo = _Repository()..emptyDue = true;
      final cubit = SrsReviewCubit(repository: repo);
      await cubit.load();
      expect(cubit.state.dueCount, 0);
      expect(cubit.state.current, isNull);
      expect(cubit.state.reviewed, 0);
      expect(repo.reviews, isEmpty);
      await cubit.close();
    },
  );
}

class _Repository extends VocabularyFakeRepository {
  int dueReads = 0;
  @override
  Future<Result<VocabularyDuePage>> getDueReviews({
    int page = 0,
    int size = 20,
    int? topicId,
    CefrLevel? cefrLevel,
  }) {
    dueReads++;
    return super.getDueReviews(
      page: page,
      size: size,
      topicId: topicId,
      cefrLevel: cefrLevel,
    );
  }
}

class _Clock extends Fake implements Stopwatch {
  int _seconds = 0;
  bool _running = false;
  @override
  bool get isRunning => _running;
  @override
  Duration get elapsed => Duration(seconds: _seconds);
  @override
  void start() => _running = true;
  @override
  void stop() => _running = false;
  @override
  void reset() => _seconds = 0;
  void advance(int seconds) {
    if (_running) _seconds += seconds;
  }
}
