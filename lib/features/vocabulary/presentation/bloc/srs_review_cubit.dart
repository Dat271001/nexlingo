import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_review_failure.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/use_cases/attempt_id_generator.dart';
import 'package:nexlingo/features/vocabulary/domain/use_cases/vocabulary_session_loader.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/word_session_state.dart';

final class SrsReviewCubit extends Cubit<WordSessionState> {
  SrsReviewCubit({
    required VocabularyRepository repository,
    this.topicId,
    this.wordId,
    this.mode = VocabularyFlashcardMode.review,
    VocabularyRevision? revision,
    Stopwatch? clock,
  }) : _repository = repository,
       _revision = revision ?? VocabularyRevision.shared,
       _clock = clock ?? Stopwatch(),
       _account = (revision ?? VocabularyRevision.shared).generation,
       super(const WordSessionState());
  final VocabularyRepository _repository;
  final VocabularyRevision _revision;
  final int? topicId;
  final int? wordId;
  final VocabularyFlashcardMode mode;
  static const feedbackDuration = Duration(milliseconds: 500);
  final _ids = AttemptIdGenerator();
  final Stopwatch _clock;
  final int _account;
  Timer? _advance;
  String? _attemptId;
  (int, ReviewRating, String, int)? _attempt;
  bool _paused = false;
  int _generation = 0;
  bool get _active => !isClosed && _account == _revision.generation;

  Future<void> load() async {
    if (!_active ||
        state.status == WordSessionStatus.loading ||
        (state.current != null && state.status != WordSessionStatus.complete)) {
      return;
    }
    final generation = ++_generation;
    _advance?.cancel();
    _clock.stop();
    _attempt = null;
    emit(const WordSessionState(status: WordSessionStatus.loading));
    final loader = VocabularySessionLoader(repository: _repository);
    final Result<List<VocabularyWord>> result;
    int? dueCount;
    if (mode == VocabularyFlashcardMode.review) {
      final queue = await loader.dueBatch(topicId: topicId);
      dueCount = queue.dataOrNull?.dueCount;
      result = queue.fold(
        onSuccess: (page) => Result.success(page.items),
        onFailure: Result.failure,
      );
    } else {
      result = await loader.flashcards(topicId: topicId, wordId: wordId);
    }
    if (!_active || generation != _generation) return;
    emit(
      WordSessionState(
        status: result.isSuccess
            ? WordSessionStatus.ready
            : WordSessionStatus.failure,
        words: result.dataOrNull ?? const [],
        failure: result.failureOrNull,
        dueCount: dueCount,
      ),
    );
    _restartClock();
  }

  void reveal() {
    if (!_active ||
        (state.status != WordSessionStatus.ready &&
            state.status != WordSessionStatus.failure) ||
        state.current == null) {
      return;
    }
    _emit(state.status, revealed: true, failure: state.failure);
  }

  Future<void> rate(ReviewRating rating) async {
    if (!_active ||
        (state.status != WordSessionStatus.ready &&
            state.status != WordSessionStatus.failure) ||
        state.current == null) {
      return;
    }
    if (_attempt case final attempt?) {
      if (rating == attempt.$2) {
        await _submit();
        return;
      }
      // An unconfirmed write may already be accepted; never change its payload.
      if (state.failure?.cause != VocabularyReviewFailure.progressMissing) {
        _emit(
          WordSessionStatus.failure,
          failure: const AppFailure(
            code: AppErrorCode.validation,
            message: 'Resubmit the unconfirmed rating before changing it.',
            cause: VocabularyReviewFailure.unconfirmedAttempt,
          ),
        );
        return;
      }
      _attemptId = _ids.next();
    }
    _clock.stop();
    _attempt = (
      state.current!.id,
      rating,
      _attemptId!,
      _clock.elapsed.inSeconds,
    );
    await _submit();
  }

  Future<void> retry() async {
    if (!_active ||
        state.status != WordSessionStatus.failure ||
        _attempt == null) {
      return;
    }
    await _submit();
  }

  Future<void> _submit() async {
    final attempt = _attempt!;
    _emit(WordSessionStatus.submitting);
    final result = await _repository.submitReview(
      vocabularyId: attempt.$1,
      rating: attempt.$2,
      attemptId: attempt.$3,
      durationSeconds: attempt.$4,
    );
    if (!_active) return;
    if (result.isFailure) {
      _emit(WordSessionStatus.failure, failure: result.failureOrNull);
      return;
    }
    final receipt = result.dataOrNull!;
    _revision.increment();
    emit(
      WordSessionState(
        status: WordSessionStatus.submitted,
        words: state.words,
        index: state.index,
        revealed: true,
        receipt: receipt,
        reviewed: state.reviewed + 1,
        earnedXp: state.earnedXp + (receipt.xpEarned ?? 0),
        hasXp: state.hasXp || receipt.xpEarned != null,
        dueCount: state.dueCount,
        selectedRating: attempt.$2,
      ),
    );
    _scheduleNext();
  }

  void next() {
    if (!_active || _paused || state.status != WordSessionStatus.submitted) {
      return;
    }
    _advance?.cancel();
    _attempt = null;
    final index = state.index + 1;
    emit(
      WordSessionState(
        status: index >= state.words.length
            ? WordSessionStatus.complete
            : WordSessionStatus.ready,
        words: state.words,
        index: index,
        reviewed: state.reviewed,
        earnedXp: state.earnedXp,
        hasXp: state.hasXp,
        dueCount: state.dueCount,
      ),
    );
    _restartClock();
  }

  void pause() {
    _paused = true;
    _advance?.cancel();
    _clock.stop();
  }

  void resume() {
    if (!_active) return;
    _paused = false;
    if (state.status == WordSessionStatus.ready && state.current != null) {
      _clock.start();
    }
    _scheduleNext();
  }

  void _scheduleNext() {
    _advance?.cancel();
    if (_active && !_paused && state.status == WordSessionStatus.submitted) {
      _advance = Timer(feedbackDuration, next);
    }
  }

  void _restartClock() {
    _attemptId = _ids.next();
    _clock.stop();
    _clock.reset();
    if (!_paused &&
        state.status == WordSessionStatus.ready &&
        state.current != null) {
      _clock.start();
    }
  }

  void _emit(WordSessionStatus status, {bool? revealed, AppFailure? failure}) =>
      emit(
        WordSessionState(
          status: status,
          words: state.words,
          index: state.index,
          revealed: revealed ?? state.revealed,
          failure: failure,
          reviewed: state.reviewed,
          earnedXp: state.earnedXp,
          hasXp: state.hasXp,
          dueCount: state.dueCount,
          selectedRating: _attempt?.$2,
        ),
      );
  @override
  Future<void> close() {
    _generation++;
    _advance?.cancel();
    _clock.stop();
    return super.close();
  }
}
