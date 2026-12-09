import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import '../../domain/entities/review_session.dart';
import '../../domain/repositories/review_repository.dart';
import 'vocabulary_revision.dart';

enum ReviewPhase {
  initial,
  loading,
  exercise,
  feedback,
  completing,
  summary,
  empty,
  unavailable,
}

final class ReviewState {
  const ReviewState({
    this.phase = ReviewPhase.initial,
    this.session,
    this.exercise,
    this.answer = '',
    this.pairs = const [],
    this.tiles = const [],
    this.hint,
    this.result,
    this.summary,
    this.busy = false,
    this.frozen = false,
    this.failure,
  });
  final ReviewPhase phase;
  final ReviewSession? session;
  final ReviewExercise? exercise;
  final String answer;
  final List<ReviewPair> pairs;
  final List<int> tiles;
  final ReviewHint? hint;
  final ReviewAnswerResult? result;
  final ReviewSummary? summary;
  final bool busy, frozen;
  final AppFailure? failure;
  bool get editable =>
      phase == ReviewPhase.exercise &&
      !busy &&
      !frozen &&
      exercise?.supported == true;
  bool get canSubmit {
    if (!editable) return false;
    if (exercise!.type == ReviewExerciseType.matchPairs) {
      return pairs.length == exercise!.question.words.length;
    }
    return answer.trim().isNotEmpty && answer.length <= 500;
  }
}

final class ReviewSessionCubit extends Cubit<ReviewState> {
  ReviewSessionCubit(
    this._repository, {
    this.store,
    this.topicId,
    this.knownWordId,
    VocabularyRevision? revision,
    Stopwatch? clock,
  }) : _revision = revision ?? VocabularyRevision.shared,
       _account = (revision ?? VocabularyRevision.shared).generation,
       _clock = clock ?? Stopwatch(),
       super(const ReviewState());
  final ReviewRepository _repository;
  final ReviewRecoveryStore? store;
  final int? topicId, knownWordId;
  final VocabularyRevision _revision;
  final int _account;
  final Stopwatch _clock;
  int? _firstInputMs;
  (int, int, ReviewSubmission)? _pending;
  int? _resumeNext;
  bool _hasResumeNext = false;
  bool get hasNext =>
      (_hasResumeNext ? _resumeNext : state.result?.nextPosition) != null;
  final _confirmed = <(int, int)>{};
  bool get _alive => !isClosed && _account == _revision.generation;

  void _set({
    ReviewPhase? phase,
    ReviewSession? session,
    ReviewExercise? exercise,
    String? answer,
    List<ReviewPair>? pairs,
    List<int>? tiles,
    ReviewHint? hint,
    ReviewAnswerResult? result,
    ReviewSummary? summary,
    bool busy = false,
    AppFailure? failure,
  }) {
    if (!_alive) return;
    emit(
      ReviewState(
        phase: phase ?? state.phase,
        session: session ?? state.session,
        exercise: exercise ?? state.exercise,
        answer: answer ?? state.answer,
        pairs: pairs ?? state.pairs,
        tiles: tiles ?? state.tiles,
        hint: hint ?? state.hint,
        result: result ?? state.result,
        summary: summary ?? state.summary,
        busy: busy,
        frozen: _pending != null,
        failure: failure,
      ),
    );
  }

  Future<void> start({bool fresh = false}) async {
    if (!_alive || state.busy) return;
    _pending = null;
    _hasResumeNext = false;
    emit(const ReviewState(phase: ReviewPhase.loading, busy: true));
    int? saved;
    // Persistence is a recovery optimization, never a prerequisite for studying.
    try {
      saved = fresh ? null : await store?.read();
    } catch (_) {
      saved = null;
    }
    if (!_alive) return;
    final result = saved != null
        ? await _repository.session(saved)
        : knownWordId != null
        ? await _repository.known(knownWordId!)
        : await _repository.start(topicId: topicId);
    if (!_alive) return;
    if (result.isFailure) {
      await _failure(result.failureOrNull!, initial: true);
      return;
    }
    final session = result.dataOrNull!;
    if (knownWordId != null &&
        (session.mode != ReviewMode.knownCheck ||
            !session.exercises.any(
              (e) => e.vocabularyIds.contains(knownWordId),
            ))) {
      _set(phase: ReviewPhase.unavailable, failure: _invalid);
      return;
    }
    await _remember(session.id);
    if (!_alive) return;
    await _acceptSession(session);
  }

  Future<void> _remember(int? id) async {
    if (!_alive) return;
    try {
      await store?.write(id);
    } catch (_) {
      /* Server start still resumes unfinished reviews. */
    }
  }

  Future<void> _acceptSession(ReviewSession session) async {
    if (!_alive) return;
    if (session.status == ReviewSessionStatus.completed ||
        session.status == ReviewSessionStatus.expired) {
      _set(session: session);
      await complete();
      return;
    }
    if (session.mode == ReviewMode.unknown ||
        session.status != ReviewSessionStatus.inProgress) {
      _set(session: session, phase: ReviewPhase.unavailable, failure: _invalid);
      return;
    }
    final exercise = session.at(session.currentPosition);
    if (exercise == null) {
      if (session.currentPosition == null &&
          session.exercises.isNotEmpty &&
          session.exercises.length == session.exerciseCount &&
          session.exercises.every((e) => e.result != null)) {
        _set(session: session);
        await complete();
        return;
      }
      _set(session: session, phase: ReviewPhase.unavailable, failure: _invalid);
      return;
    }
    _open(session, exercise);
  }

  void _open(ReviewSession session, ReviewExercise exercise) {
    if (!_alive) return;
    _clock
      ..reset()
      ..start();
    _firstInputMs = null;
    _pending = null;
    _hasResumeNext = exercise.result != null;
    _resumeNext = session.currentPosition;
    emit(
      ReviewState(
        session: session,
        exercise: exercise,
        phase: exercise.result != null
            ? ReviewPhase.feedback
            : ReviewPhase.exercise,
        result: exercise.result,
        hint: exercise.question.hint,
        answer: exercise.result?.answer ?? '',
      ),
    );
  }

  void edit(String value) {
    if (!state.editable) return;
    if (state.exercise!.type.typing && value.trim().isNotEmpty) {
      _firstInputMs ??= _clock.elapsedMilliseconds;
    }
    _set(answer: value);
  }

  void choose(String key) {
    if (!state.editable ||
        !state.exercise!.type.choice ||
        state.hint?.removedKeys.contains(key) == true) {
      return;
    }
    if (!state.exercise!.question.options.any((o) => o.key == key)) return;
    _set(answer: state.answer == key ? '' : key);
  }

  void tile(int index) {
    if (!state.editable ||
        state.exercise!.type != ReviewExerciseType.scramble) {
      return;
    }
    final letters = state.exercise!.question.letters;
    if (index < 0 || index >= letters.length) return;
    final tiles = [...state.tiles];
    if (tiles.contains(index)) {
      tiles.remove(index);
    } else {
      tiles.add(index);
    }
    _set(
      tiles: List.unmodifiable(tiles),
      answer: tiles.map((i) => letters[i]).join(),
    );
  }

  void pair(int wordId, String key) {
    if (!state.editable ||
        state.exercise!.type != ReviewExerciseType.matchPairs) {
      return;
    }
    final q = state.exercise!.question;
    if (!q.words.any((w) => w.id == wordId) ||
        !q.options.any((o) => o.key == key)) {
      return;
    }
    final same = state.pairs.any(
      (p) => p.vocabularyId == wordId && p.key == key,
    );
    _set(
      pairs: List.unmodifiable([
        ...state.pairs.where(
          (p) => p.vocabularyId != wordId && (same || p.key != key),
        ),
        if (!same) ReviewPair(wordId, key),
      ]),
    );
  }

  Future<void> hint() async {
    final e = state.exercise, s = state.session;
    if (!_alive ||
        !state.editable ||
        e == null ||
        s == null ||
        !e.hintAvailable ||
        e.hintProvided ||
        state.hint != null ||
        s.mode == ReviewMode.knownCheck) {
      return;
    }
    _set(busy: true);
    final result = await _repository.hint(s.id, e.position);
    if (!_alive) return;
    if (result.isFailure) {
      await _failure(result.failureOrNull!);
      return;
    }
    final hint = result.dataOrNull!;
    _set(
      hint: hint,
      answer: hint.removedKeys.contains(state.answer) ? '' : state.answer,
    );
  }

  Future<void> submit() async {
    if (!_alive || !state.canSubmit) return;
    final s = state.session!, e = state.exercise!;
    final submission = ReviewSubmission(
      answer: e.type == ReviewExerciseType.matchPairs ? null : state.answer,
      pairs: e.type == ReviewExerciseType.matchPairs
          ? List.unmodifiable(state.pairs)
          : const [],
      responseMs: e.type.typing
          ? (_firstInputMs ?? _clock.elapsedMilliseconds)
          : _clock.elapsedMilliseconds,
    );
    _pending = (s.id, e.position, submission);
    await _send();
  }

  Future<void> _send() async {
    final pending = _pending;
    if (!_alive || pending == null) return;
    _set(busy: true);
    final result = await _repository.answer(pending.$1, pending.$2, pending.$3);
    if (!_alive) return;
    if (result.isFailure) {
      final f = result.failureOrNull!;
      if (f.cause == ReviewProblem.answer) _pending = null;
      await _failure(f);
      return;
    }
    _pending = null;
    _clock.stop();
    _changed(pending.$1, pending.$2);
    _set(phase: ReviewPhase.feedback, result: result.dataOrNull);
  }

  void _changed(int session, int position) {
    if (_confirmed.add((session, position))) _revision.increment();
  }

  Future<void> retry() async {
    if (!_alive || state.busy) return;
    if (state.phase == ReviewPhase.completing) {
      await complete();
      return;
    }
    if (state.session == null ||
        state.failure?.cause == ReviewProblem.missing) {
      await start(fresh: true);
      return;
    }
    final pending = _pending;
    _set(busy: true);
    final result = await _repository.session(state.session!.id);
    if (!_alive) return;
    if (result.isFailure) {
      await _failure(result.failureOrNull!);
      return;
    }
    final session = result.dataOrNull!;
    if (pending != null) {
      final old = session.at(pending.$2);
      if (old?.result != null) {
        _pending = null;
        _resumeNext = session.currentPosition;
        _hasResumeNext = true;
        _changed(session.id, pending.$2);
        _set(
          session: session,
          exercise: old,
          phase: ReviewPhase.feedback,
          result: old!.result,
        );
        return;
      }
      if (session.status == ReviewSessionStatus.inProgress &&
          session.currentPosition == pending.$2) {
        // The documented answer endpoint returns the original grade on replay.
        await _send();
        return;
      }
      _pending = null;
    }
    final current = session.at(state.exercise?.position);
    if (pending == null &&
        session.status == ReviewSessionStatus.inProgress &&
        session.currentPosition == state.exercise?.position &&
        current?.result == null &&
        current != null) {
      final hint = current.question.hint;
      _set(
        session: session,
        exercise: current,
        hint: hint,
        answer: hint?.removedKeys.contains(state.answer) == true
            ? ''
            : state.answer,
      );
      return;
    }
    await _acceptSession(session);
  }

  Future<void> next() async {
    if (!_alive || state.busy || state.phase != ReviewPhase.feedback) return;
    final session = state.session!;
    if (session.status != ReviewSessionStatus.inProgress) {
      await complete();
      return;
    }
    final next = _hasResumeNext ? _resumeNext : state.result!.nextPosition;
    if (next == null) {
      await complete();
      return;
    }
    final exercise = session.at(next);
    if (exercise == null || next == state.exercise?.position) {
      await retry();
      return;
    }
    _open(session, exercise);
  }

  Future<void> complete() async {
    if (!_alive || state.busy || state.session == null) return;
    _set(phase: ReviewPhase.completing, busy: true);
    final result = await _repository.complete(state.session!.id);
    if (!_alive) return;
    if (result.isFailure) {
      final failure = result.failureOrNull!;
      if (failure.cause == ReviewProblem.missing) {
        await _failure(failure);
      } else {
        // Completion retries must not recursively reload and complete again.
        _set(failure: failure);
      }
      return;
    }
    final summary = result.dataOrNull!;
    if (summary.status == ReviewSessionStatus.inProgress ||
        summary.status == ReviewSessionStatus.unknown) {
      _set(failure: _invalid);
      return;
    }
    _pending = null;
    _changed(summary.sessionId, -1);
    await _remember(null);
    _set(phase: ReviewPhase.summary, summary: summary);
  }

  Future<void> _failure(AppFailure failure, {bool initial = false}) async {
    final problem = failure.cause;
    if (problem == ReviewProblem.noDue) {
      _set(phase: ReviewPhase.empty);
      return;
    }
    if (problem == ReviewProblem.missing) {
      await _remember(null);
      _pending = null;
    }
    if (problem == ReviewProblem.alreadyKnown) _revision.increment();
    _set(
      phase: initial || problem == ReviewProblem.missing
          ? ReviewPhase.unavailable
          : null,
      failure: failure,
    );
    if (state.session != null &&
        (problem == ReviewProblem.position || problem == ReviewProblem.ended)) {
      // Reconcile once. A failed read stays retryable rather than looping.
      _set(busy: true);
      final result = await _repository.session(state.session!.id);
      if (!_alive) return;
      if (result.isSuccess) {
        _pending = null;
        await _acceptSession(result.dataOrNull!);
      } else {
        _set(failure: result.failureOrNull);
      }
    }
  }

  @override
  Future<void> close() {
    _clock.stop();
    return super.close();
  }

  static const _invalid = AppFailure(
    code: AppErrorCode.parsing,
    message: 'Review content unavailable',
  );
}
