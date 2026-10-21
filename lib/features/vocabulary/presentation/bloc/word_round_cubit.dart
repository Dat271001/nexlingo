import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import '../../domain/entities/word_round.dart';
import '../../domain/repositories/minigame_repository.dart';
import '../../domain/use_cases/attempt_id_generator.dart';
import 'vocabulary_revision.dart';

enum WordRoundPhase {
  initial,
  loading,
  ready,
  sending,
  feedback,
  completing,
  recovering,
  completed,
  failure,
  invalid,
}

final class WordRoundState {
  const WordRoundState({
    this.phase = WordRoundPhase.initial,
    this.round,
    this.question,
    this.feedback,
    this.pending,
    this.failure,
    this.totalXp,
    this.streak,
    this.correctStreak = 0,
    this.wrongStreak = 0,
  });
  final WordRoundPhase phase;
  final WordRound? round;
  final RoundQuestion? question;
  final RoundAnswer? feedback;
  final FrozenRoundAnswer? pending;
  final AppFailure? failure;
  final int? totalXp, streak;
  final int correctStreak, wrongStreak;
  bool get busy => {
    WordRoundPhase.loading,
    WordRoundPhase.sending,
    WordRoundPhase.completing,
    WordRoundPhase.recovering,
  }.contains(phase);
  bool get canEdit => phase == WordRoundPhase.ready && pending == null;
  WordRoundState copy({
    WordRoundPhase? phase,
    WordRound? round,
    Object? question = _keep,
    Object? feedback = _keep,
    Object? pending = _keep,
    AppFailure? failure,
    int? totalXp,
    int? streak,
    int? correctStreak,
    int? wrongStreak,
  }) => WordRoundState(
    phase: phase ?? this.phase,
    round: round ?? this.round,
    question: identical(question, _keep)
        ? this.question
        : question as RoundQuestion?,
    feedback: identical(feedback, _keep)
        ? this.feedback
        : feedback as RoundAnswer?,
    pending: identical(pending, _keep)
        ? this.pending
        : pending as FrozenRoundAnswer?,
    failure: failure,
    totalXp: totalXp ?? this.totalXp,
    streak: streak ?? this.streak,
    correctStreak: correctStreak ?? this.correctStreak,
    wrongStreak: wrongStreak ?? this.wrongStreak,
  );
}

const _keep = Object();

final class WordRoundCubit extends Cubit<WordRoundState> {
  WordRoundCubit({
    required MinigameRepository repository,
    this.vocabularyId,
    this.roundId,
    AttemptIdGenerator? ids,
    VocabularyRevision? revision,
  }) : _repository = repository,
       _ids = ids ?? AttemptIdGenerator(),
       _revision = revision ?? VocabularyRevision.shared,
       _account = (revision ?? VocabularyRevision.shared).generation,
       super(const WordRoundState());
  final MinigameRepository _repository;
  final int? vocabularyId, roundId;
  final AttemptIdGenerator _ids;
  final VocabularyRevision _revision;
  final int _account;
  int _epoch = 0;
  bool _paused = false;
  bool _needsRecovery = false;
  bool _active(int epoch) =>
      !isClosed && epoch == _epoch && _account == _revision.generation;
  void pause() => _paused = true;
  void resume() => _paused = false;

  Future<void> replay() async {
    if (isClosed || _paused || state.phase != WordRoundPhase.completed) return;
    final wordId = state.round!.vocabularyId;
    final epoch = ++_epoch;
    emit(state.copy(phase: WordRoundPhase.loading));
    final result = await _repository.start(wordId);
    if (!_active(epoch)) return;
    if (result.isFailure) {
      _fail(result.failureOrNull!, WordRoundPhase.completed);
      return;
    }
    emit(const WordRoundState(phase: WordRoundPhase.loading));
    await _acceptRound(result, epoch);
  }

  Future<void> load() async {
    if (isClosed || state.busy) return;
    final epoch = ++_epoch;
    emit(const WordRoundState(phase: WordRoundPhase.loading));
    final result = roundId != null
        ? await _repository.round(roundId!)
        : vocabularyId != null
        ? await _repository.start(vocabularyId!)
        : const Result<WordRound>.failure(
            AppFailure(
              code: AppErrorCode.validation,
              message: 'Missing round target',
            ),
          );
    if (!_active(epoch)) return;
    await _acceptRound(result, epoch);
  }

  Future<void> _acceptRound(Result<WordRound> result, int epoch) async {
    if (result.isFailure) {
      _fail(result.failureOrNull!, WordRoundPhase.failure);
      return;
    }
    final round = result.dataOrNull!;
    _needsRecovery = false;
    if (round.completed) {
      emit(
        state.copy(
          phase: WordRoundPhase.completed,
          round: round,
          question: null,
          feedback: null,
          pending: null,
        ),
      );
    } else if (round.currentQuestion != null) {
      emit(
        state.copy(
          phase: WordRoundPhase.ready,
          round: round,
          question: round.currentQuestion,
          feedback: null,
          pending: null,
        ),
      );
    } else if (round.answered.length == 4) {
      emit(
        state.copy(
          phase: WordRoundPhase.feedback,
          round: round,
          question: null,
          pending: null,
        ),
      );
      await _complete(epoch);
    } else {
      _fail(
        const AppFailure(
          code: AppErrorCode.parsing,
          message: 'Missing current question',
        ),
        WordRoundPhase.failure,
      );
    }
  }

  Future<void> submit(String answer) async {
    if (isClosed ||
        _paused ||
        state.phase != WordRoundPhase.ready ||
        state.round == null ||
        state.question == null) {
      return;
    }
    if (state.pending == null &&
        (answer.trim().isEmpty || answer.length > 255)) {
      return;
    }
    final q = state.question!;
    if (state.pending == null &&
        q.options.isNotEmpty &&
        !q.options.any((o) => o.key == answer)) {
      return;
    }
    final pending =
        state.pending ??
        FrozenRoundAnswer(
          roundId: state.round!.id,
          questionId: q.id,
          answer: answer,
          attemptId: _ids.next(),
        );
    final epoch = ++_epoch;
    emit(state.copy(phase: WordRoundPhase.sending, pending: pending));
    final result = await _repository.answer(pending);
    if (!_active(epoch)) return;
    if (result.isFailure) {
      final failure = result.failureOrNull!;
      if ({8015, 8011}.contains(_code(failure))) {
        await _recover(epoch);
        return;
      }
      _fail(failure, WordRoundPhase.ready);
      return;
    }
    final answerResult = result.dataOrNull!;
    if (answerResult.answered.id != pending.questionId ||
        (answerResult.nextQuestion != null &&
            answerResult.nextQuestion!.position != q.position + 1) ||
        (answerResult.nextQuestion == null && q.position != 4)) {
      await _recover(epoch);
      return;
    }
    _revision.increment();
    emit(
      state.copy(
        phase: WordRoundPhase.feedback,
        feedback: answerResult,
        question: answerResult.answered,
        pending: null,
        totalXp: answerResult.totalXp,
        streak: answerResult.currentStreak,
        correctStreak: answerResult.answered.correct == true
            ? state.correctStreak + 1
            : 0,
        wrongStreak: answerResult.answered.correct == false
            ? state.wrongStreak + 1
            : 0,
      ),
    );
  }

  Future<void> advance() async {
    if (isClosed || _paused || state.phase != WordRoundPhase.feedback) return;
    final next = state.feedback?.nextQuestion;
    if (next != null) {
      emit(
        state.copy(phase: WordRoundPhase.ready, question: next, feedback: null),
      );
    } else {
      await _complete(++_epoch);
    }
  }

  Future<void> retry() async {
    if (isClosed || state.busy || _paused) return;
    if (_needsRecovery) {
      await _recover(++_epoch);
    } else if (state.pending != null) {
      await submit(state.pending!.answer);
    } else if (state.phase == WordRoundPhase.feedback) {
      await advance();
    } else {
      await load();
    }
  }

  Future<void> _complete(int epoch) async {
    if (state.round == null) return;
    emit(state.copy(phase: WordRoundPhase.completing));
    final result = await _repository.complete(state.round!.id);
    if (!_active(epoch)) return;
    if (result.isFailure) {
      if (_code(result.failureOrNull!) == 8012) {
        await _recover(epoch);
        return;
      }
      _fail(result.failureOrNull!, WordRoundPhase.feedback);
      return;
    }
    _revision.increment();
    await _acceptRound(result, epoch);
  }

  Future<void> _recover(int epoch) async {
    _needsRecovery = true;
    emit(state.copy(phase: WordRoundPhase.recovering));
    final result = await _repository.round(state.round!.id);
    if (!_active(epoch)) return;
    await _acceptRound(result, epoch);
  }

  void _fail(AppFailure failure, WordRoundPhase phase) {
    emit(
      state.copy(
        phase: {8001, 8003, 8010, 8016}.contains(_code(failure))
            ? WordRoundPhase.invalid
            : phase,
        failure: failure,
      ),
    );
  }

  static int? _code(AppFailure failure) => failure.cause is RoundFailureDetails
      ? (failure.cause! as RoundFailureDetails).code
      : null;
}
