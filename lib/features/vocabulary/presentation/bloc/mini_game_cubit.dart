import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/mini_game_question.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/use_cases/attempt_id_generator.dart';
import 'package:nexlingo/features/vocabulary/domain/use_cases/mini_game_generator.dart';
import 'package:nexlingo/features/vocabulary/domain/use_cases/vocabulary_session_loader.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';

enum MiniGameStatus {
  initial,
  loading,
  ready,
  submitting,
  submitted,
  failure,
  complete,
}

final class MiniGameState {
  const MiniGameState({
    this.status = MiniGameStatus.initial,
    this.questions = const [],
    this.index = 0,
    this.selectedOptionId,
    this.tileIndices = const [],
    this.selectedWordId,
    this.selectedMeaningId,
    this.matched = const {},
    this.isCorrect,
    this.receipt,
    this.failure,
    this.correctCount = 0,
    this.answerCount = 0,
    this.earnedXp = 0,
    this.hasXp = false,
  });
  final MiniGameStatus status;
  final List<MiniGameQuestion> questions;
  final int index;
  final int? selectedOptionId, selectedWordId, selectedMeaningId;
  final List<int> tileIndices;
  final Set<int> matched;
  final bool? isCorrect;
  final MiniGameReceipt? receipt;
  final AppFailure? failure;
  final int correctCount, answerCount, earnedXp;
  final bool hasXp;
  MiniGameQuestion? get current =>
      index < questions.length ? questions[index] : null;
  bool get canAnswer => status == MiniGameStatus.ready && current != null;
}

final class MiniGameCubit extends Cubit<MiniGameState> {
  MiniGameCubit({
    required VocabularyRepository repository,
    required this.gameType,
    this.topicId,
    this.wordId,
    VocabularyRevision? revision,
    MiniGameGenerator? generator,
  }) : _repository = repository,
       _revision = revision ?? VocabularyRevision.shared,
       _generator = generator ?? MiniGameGenerator(),
       super(const MiniGameState());
  final VocabularyRepository _repository;
  final VocabularyRevision _revision;
  final MiniGameGenerator _generator;
  final MiniGameType gameType;
  final int? topicId, wordId;
  final _ids = AttemptIdGenerator();
  final _clock = Stopwatch();
  bool _paused = false;
  int _generation = 0;
  String? _attemptId;
  (int, bool, String, int)? _payload;

  Future<void> load() async {
    if (isClosed ||
        state.status == MiniGameStatus.loading ||
        state.status == MiniGameStatus.submitting) {
      return;
    }
    final generation = ++_generation;
    emit(const MiniGameState(status: MiniGameStatus.loading));
    final result = await VocabularySessionLoader(
      repository: _repository,
    ).gamePool(topicId: topicId);
    if (isClosed || generation != _generation) return;
    if (result.isFailure) {
      emit(
        MiniGameState(
          status: MiniGameStatus.failure,
          failure: result.failureOrNull,
        ),
      );
      return;
    }
    var pool = result.dataOrNull!;
    if (wordId != null) {
      final target = await _repository.getWord(wordId!);
      if (isClosed || generation != _generation) return;
      if (target.isFailure) {
        emit(
          MiniGameState(
            status: MiniGameStatus.failure,
            failure: target.failureOrNull,
          ),
        );
        return;
      }
      pool = [target.dataOrNull!, ...pool.where((word) => word.id != wordId)];
    }
    var questions = _generator.generate(
      type: gameType,
      pool: pool,
      count: wordId == null ? 5 : pool.length,
    );
    if (wordId != null) {
      questions = questions
          .where((q) => q.target.id == wordId)
          .take(1)
          .toList();
    }
    emit(
      MiniGameState(
        status: MiniGameStatus.ready,
        questions: List.unmodifiable(questions),
      ),
    );
    _newAttempt();
  }

  Future<void> choose(int wordId) async {
    if (isClosed || !state.canAnswer) return;
    final q = state.current;
    final options = switch (q) {
      ListenChooseQuestion(:final options) => options,
      FillContextQuestion(:final options) => options,
      _ => <VocabularyWord>[],
    };
    if (!options.any((word) => word.id == wordId)) return;
    _update(selectedOptionId: wordId);
    await _answer(q!.target.id, q.target.id == wordId);
  }

  void selectTile(int index) {
    if (isClosed ||
        !state.canAnswer ||
        state.current is! WordScrambleQuestion) {
      return;
    }
    final question = state.current! as WordScrambleQuestion;
    if (index < 0 ||
        index >= question.tiles.length ||
        state.tileIndices.contains(index)) {
      return;
    }
    _update(tiles: [...state.tileIndices, index]);
  }

  void removeTile(int position) {
    if (isClosed ||
        !state.canAnswer ||
        position < 0 ||
        position >= state.tileIndices.length) {
      return;
    }
    _update(tiles: [...state.tileIndices]..removeAt(position));
  }

  void resetTiles() {
    if (!isClosed && state.canAnswer) _update(tiles: []);
  }

  Future<void> check() async {
    if (isClosed ||
        !state.canAnswer ||
        state.current is! WordScrambleQuestion) {
      return;
    }
    final question = state.current! as WordScrambleQuestion;
    if (state.tileIndices.length != question.tiles.length) return;
    await _answer(
      question.target.id,
      question.compose(state.tileIndices).toLowerCase() ==
          question.target.word.toLowerCase(),
    );
  }

  void selectWord(int id) {
    if (isClosed ||
        !state.canAnswer ||
        state.current is! MatchingFlashQuestion ||
        state.matched.contains(id)) {
      return;
    }
    final q = state.current! as MatchingFlashQuestion;
    if (q.pairs.any((word) => word.id == id)) _update(selectedWordId: id);
  }

  Future<void> selectMeaning(int id) async {
    if (isClosed ||
        !state.canAnswer ||
        state.current is! MatchingFlashQuestion ||
        state.selectedWordId == null ||
        state.matched.contains(id)) {
      return;
    }
    final q = state.current! as MatchingFlashQuestion;
    if (!q.pairs.any((word) => word.id == id)) return;
    _update(selectedMeaningId: id);
    await _answer(state.selectedWordId!, state.selectedWordId == id);
  }

  Future<void> _answer(int vocabularyId, bool correct) async {
    _clock.stop();
    _payload = (vocabularyId, correct, _attemptId!, _clock.elapsed.inSeconds);
    await _submit();
  }

  Future<void> retry() async {
    if (isClosed ||
        state.status != MiniGameStatus.failure ||
        _payload == null) {
      return;
    }
    await _submit();
  }

  Future<void> _submit() async {
    final payload = _payload!;
    final account = _revision.generation;
    _update(status: MiniGameStatus.submitting, correct: payload.$2);
    final result = await _repository.submitGame(
      vocabularyId: payload.$1,
      gameType: gameType,
      isCorrect: payload.$2,
      attemptId: payload.$3,
      durationSeconds: payload.$4,
    );
    if (isClosed || account != _revision.generation) return;
    if (result.isFailure) {
      _update(status: MiniGameStatus.failure, failure: result.failureOrNull);
      return;
    }
    _revision.increment();
    final receipt = result.dataOrNull!;
    _update(
      status: MiniGameStatus.submitted,
      receipt: receipt,
      matched: gameType == MiniGameType.matchingFlash && payload.$2
          ? {...state.matched, payload.$1}
          : state.matched,
      correctCount: state.correctCount + (payload.$2 ? 1 : 0),
      answerCount: state.answerCount + 1,
      earnedXp: state.earnedXp + (receipt.xpEarned ?? 0),
      hasXp: state.hasXp || receipt.xpEarned != null,
    );
  }

  void next() {
    if (isClosed || state.status != MiniGameStatus.submitted) return;
    final q = state.current;
    final remainMatching =
        q is MatchingFlashQuestion && state.matched.length < q.pairs.length;
    final index = remainMatching ? state.index : state.index + 1;
    emit(
      MiniGameState(
        status: index >= state.questions.length
            ? MiniGameStatus.complete
            : MiniGameStatus.ready,
        questions: state.questions,
        index: index,
        matched: remainMatching ? state.matched : const {},
        correctCount: state.correctCount,
        answerCount: state.answerCount,
        earnedXp: state.earnedXp,
        hasXp: state.hasXp,
      ),
    );
    _newAttempt();
  }

  void pause() {
    _paused = true;
    _clock.stop();
  }

  void resume() {
    _paused = false;
    if (state.canAnswer) _clock.start();
  }

  void _newAttempt() {
    _payload = null;
    _attemptId = _ids.next();
    _clock.reset();
    if (!_paused) _clock.start();
  }

  void _update({
    MiniGameStatus? status,
    int? selectedOptionId,
    int? selectedWordId,
    int? selectedMeaningId,
    List<int>? tiles,
    Set<int>? matched,
    bool? correct,
    MiniGameReceipt? receipt,
    AppFailure? failure,
    int? correctCount,
    int? answerCount,
    int? earnedXp,
    bool? hasXp,
  }) => emit(
    MiniGameState(
      status: status ?? state.status,
      questions: state.questions,
      index: state.index,
      selectedOptionId: selectedOptionId ?? state.selectedOptionId,
      selectedWordId: selectedWordId ?? state.selectedWordId,
      selectedMeaningId: selectedMeaningId ?? state.selectedMeaningId,
      tileIndices: List.unmodifiable(tiles ?? state.tileIndices),
      matched: Set.unmodifiable(matched ?? state.matched),
      isCorrect: correct ?? state.isCorrect,
      receipt: receipt,
      failure: failure,
      correctCount: correctCount ?? state.correctCount,
      answerCount: answerCount ?? state.answerCount,
      earnedXp: earnedXp ?? state.earnedXp,
      hasXp: hasXp ?? state.hasXp,
    ),
  );
  @override
  Future<void> close() {
    _generation++;
    _clock.stop();
    return super.close();
  }
}
