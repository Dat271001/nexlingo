import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_dialogue_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_list_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_list_state.dart';

@injectable
final class PronunciationDialogueListBloc
    extends
        Bloc<PronunciationDialogueListEvent, PronunciationDialogueListState> {
  PronunciationDialogueListBloc({
    required PronunciationDialogueRepository repository,
  }) : _repository = repository,
       super(const PronunciationDialogueListState.initial()) {
    on<PronunciationDialogueListStarted>(_onStarted);
    on<PronunciationDialogueListRefreshed>(_onRefreshed);
    on<PronunciationDialogueListLoadMoreRequested>(_onLoadMoreRequested);
    on<PronunciationDialogueDifficultyChanged>(_onDifficultyChanged);
  }

  final PronunciationDialogueRepository _repository;
  String? _difficulty;

  Future<void> _onStarted(
    PronunciationDialogueListStarted event,
    Emitter<PronunciationDialogueListState> emit,
  ) => _loadPage(1, emit);

  Future<void> _onRefreshed(
    PronunciationDialogueListRefreshed event,
    Emitter<PronunciationDialogueListState> emit,
  ) => _loadPage(1, emit);

  Future<void> _onDifficultyChanged(
    PronunciationDialogueDifficultyChanged event,
    Emitter<PronunciationDialogueListState> emit,
  ) {
    _difficulty = event.difficulty;
    return _loadPage(1, emit);
  }

  Future<void> _onLoadMoreRequested(
    PronunciationDialogueListLoadMoreRequested event,
    Emitter<PronunciationDialogueListState> emit,
  ) async {
    final current = state;
    if (current is! PronunciationDialogueListData) {
      return;
    }
    final currentPage = current.page;
    if (currentPage.items.length >= currentPage.total) {
      return;
    }
    final result = await _repository.getDialogues(
      DialogueQuery(
        page: currentPage.page + 1,
        pageSize: currentPage.pageSize,
        difficulty: _difficulty,
      ),
    );
    result.fold(
      onSuccess: (nextPage) {
        emit(
          PronunciationDialogueListState.data(
            page: PronunciationDialoguePage(
              items: <PronunciationDialogue>[
                ...currentPage.items,
                ...nextPage.items,
              ],
              page: nextPage.page,
              pageSize: nextPage.pageSize,
              total: nextPage.total,
            ),
            selectedDifficulty: _difficulty,
          ),
        );
      },
      onFailure: (failure) =>
          emit(PronunciationDialogueListState.failure(failure)),
    );
  }

  Future<void> _loadPage(
    int page,
    Emitter<PronunciationDialogueListState> emit,
  ) async {
    emit(const PronunciationDialogueListState.loading());
    final result = await _repository.getDialogues(
      DialogueQuery(page: page, difficulty: _difficulty),
    );
    result.fold(
      onSuccess: (dialoguePage) {
        if (dialoguePage.items.isEmpty) {
          emit(
            PronunciationDialogueListState.empty(
              selectedDifficulty: _difficulty,
            ),
          );
          return;
        }
        emit(
          PronunciationDialogueListState.data(
            page: dialoguePage,
            selectedDifficulty: _difficulty,
          ),
        );
      },
      onFailure: (failure) =>
          emit(PronunciationDialogueListState.failure(failure)),
    );
  }
}
