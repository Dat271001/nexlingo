import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/use_cases/attempt_id_generator.dart';
import 'package:nexlingo/features/vocabulary/domain/use_cases/vocabulary_session_loader.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/flashcard_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';

final class SrsReviewCubit extends Cubit<WordSessionState> {
  SrsReviewCubit({
    required VocabularyRepository repository,
    this.topicId,
    VocabularyRevision? revision,
  }) : _repository = repository,
       _revision = revision ?? VocabularyRevision.shared,
       super(const WordSessionState());
  final VocabularyRepository _repository;
  final VocabularyRevision _revision;
  final int? topicId;
  final _ids = AttemptIdGenerator();
  final _clock = Stopwatch();
  String? _attemptId;
  (int, ReviewRating, String, int)? _attempt;
  bool _paused = false;
  int _generation = 0;

  Future<void> load() async {
    if (isClosed ||
        state.status == WordSessionStatus.loading ||
        state.status == WordSessionStatus.submitting) {
      return;
    }
    final generation = ++_generation;
    _attempt = null;
    emit(const WordSessionState(status: WordSessionStatus.loading));
    final result = await VocabularySessionLoader(
      repository: _repository,
    ).dueBatch(topicId: topicId);
    if (isClosed || generation != _generation) return;
    emit(
      WordSessionState(
        status: result.isSuccess
            ? WordSessionStatus.ready
            : WordSessionStatus.failure,
        words: result.dataOrNull?.items ?? const [],
        failure: result.failureOrNull,
      ),
    );
    _restartClock();
  }

  void reveal() {
    if (isClosed ||
        state.status != WordSessionStatus.ready ||
        state.current == null) {
      return;
    }
    _emit(WordSessionStatus.ready, revealed: true);
  }

  Future<void> rate(ReviewRating rating) async {
    if (isClosed ||
        !state.revealed ||
        state.status != WordSessionStatus.ready ||
        state.current == null) {
      return;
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
    if (isClosed ||
        state.status != WordSessionStatus.failure ||
        _attempt == null) {
      return;
    }
    await _submit();
  }

  Future<void> _submit() async {
    final attempt = _attempt!;
    final account = _revision.generation;
    _emit(WordSessionStatus.submitting);
    final result = await _repository.submitReview(
      vocabularyId: attempt.$1,
      rating: attempt.$2,
      attemptId: attempt.$3,
      durationSeconds: attempt.$4,
    );
    if (isClosed || account != _revision.generation) return;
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
      ),
    );
  }

  void next() {
    if (isClosed || state.status != WordSessionStatus.submitted) return;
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
      ),
    );
    _restartClock();
  }

  void pause() {
    _paused = true;
    _clock.stop();
  }

  void resume() {
    _paused = false;
    if (state.status == WordSessionStatus.ready) _clock.start();
  }

  void _restartClock() {
    _attemptId = _ids.next();
    _clock.reset();
    if (!_paused) _clock.start();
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
        ),
      );
  @override
  Future<void> close() {
    _generation++;
    _clock.stop();
    return super.close();
  }
}
