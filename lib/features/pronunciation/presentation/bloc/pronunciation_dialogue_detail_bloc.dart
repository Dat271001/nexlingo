import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_dialogue_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_detail_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_detail_state.dart';

@injectable
final class PronunciationDialogueDetailBloc
    extends
        Bloc<
          PronunciationDialogueDetailEvent,
          PronunciationDialogueDetailState
        > {
  PronunciationDialogueDetailBloc({
    required PronunciationDialogueRepository repository,
  }) : _repository = repository,
       super(const PronunciationDialogueDetailState.initial()) {
    on<PronunciationDialogueDetailStarted>(_onStarted);
    on<PronunciationDialogueDetailRefreshed>(_onRefreshed);
    on<PronunciationDialogueTurnSelected>(_onTurnSelected);
  }

  final PronunciationDialogueRepository _repository;
  String? _dialogueId;

  Future<void> _onStarted(
    PronunciationDialogueDetailStarted event,
    Emitter<PronunciationDialogueDetailState> emit,
  ) {
    _dialogueId = event.dialogueId;
    return _load(event.dialogueId, emit);
  }

  Future<void> _onRefreshed(
    PronunciationDialogueDetailRefreshed event,
    Emitter<PronunciationDialogueDetailState> emit,
  ) async {
    final dialogueId = _dialogueId;
    if (dialogueId == null) {
      return;
    }
    await _load(dialogueId, emit);
  }

  void _onTurnSelected(
    PronunciationDialogueTurnSelected event,
    Emitter<PronunciationDialogueDetailState> emit,
  ) {
    final current = state;
    if (current is PronunciationDialogueDetailData) {
      emit(current.copyWith(selectedTurnId: event.turnId));
    }
  }

  Future<void> _load(
    String dialogueId,
    Emitter<PronunciationDialogueDetailState> emit,
  ) async {
    emit(const PronunciationDialogueDetailState.loading());
    final result = await _repository.getDialogueDetail(dialogueId);
    result.fold(
      onSuccess: (detail) => emit(
        PronunciationDialogueDetailState.data(
          detail: detail,
          selectedTurnId: null,
        ),
      ),
      onFailure: (failure) =>
          emit(PronunciationDialogueDetailState.failure(failure)),
    );
  }
}
