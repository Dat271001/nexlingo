import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/use_cases/vocabulary_session_loader.dart';

enum WordSessionStatus {
  initial,
  loading,
  ready,
  submitting,
  submitted,
  failure,
  complete,
}

final class WordSessionState {
  const WordSessionState({
    this.status = WordSessionStatus.initial,
    this.words = const [],
    this.index = 0,
    this.revealed = false,
    this.failure,
    this.receipt,
    this.earnedXp = 0,
    this.reviewed = 0,
    this.hasXp = false,
  });
  final WordSessionStatus status;
  final List<VocabularyWord> words;
  final int index;
  final bool revealed;
  final AppFailure? failure;
  final ReviewReceipt? receipt;
  final int earnedXp;
  final int reviewed;
  final bool hasXp;
  VocabularyWord? get current => index < words.length ? words[index] : null;
}

final class FlashcardCubit extends Cubit<WordSessionState> {
  FlashcardCubit({
    required VocabularyRepository repository,
    this.topicId,
    this.wordId,
  }) : _loader = VocabularySessionLoader(repository: repository),
       super(const WordSessionState());
  final VocabularySessionLoader _loader;
  final int? topicId;
  final int? wordId;
  Future<void> load() async {
    if (isClosed || state.status == WordSessionStatus.loading) return;
    emit(const WordSessionState(status: WordSessionStatus.loading));
    final result = await _loader.flashcards(topicId: topicId, wordId: wordId);
    if (isClosed) return;
    emit(
      WordSessionState(
        status: result.isSuccess
            ? WordSessionStatus.ready
            : WordSessionStatus.failure,
        words: result.dataOrNull ?? const [],
        failure: result.failureOrNull,
      ),
    );
  }

  void reveal() {
    if (isClosed ||
        state.status != WordSessionStatus.ready ||
        state.current == null) {
      return;
    }
    emit(
      WordSessionState(
        status: state.status,
        words: state.words,
        index: state.index,
        revealed: true,
      ),
    );
  }

  void next() {
    if (isClosed ||
        !state.revealed ||
        state.status != WordSessionStatus.ready) {
      return;
    }
    final index = state.index + 1;
    emit(
      WordSessionState(
        status: index >= state.words.length
            ? WordSessionStatus.complete
            : WordSessionStatus.ready,
        words: state.words,
        index: index,
        reviewed: index,
      ),
    );
  }
}
