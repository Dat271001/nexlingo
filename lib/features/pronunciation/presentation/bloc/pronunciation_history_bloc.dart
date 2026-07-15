import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_history_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_history_state.dart';

@injectable
final class PronunciationHistoryBloc
    extends Bloc<PronunciationHistoryEvent, PronunciationHistoryState> {
  PronunciationHistoryBloc({required PronunciationAttemptRepository repository})
      : _repository = repository,
        super(const PronunciationHistoryInitial()) {
    on<PronunciationHistoryRequested>(_onRequested);
    on<PronunciationHistoryRefreshed>(_onRefreshed);
    on<PronunciationHistoryNextPageRequested>(_onNextPageRequested);
  }

  final PronunciationAttemptRepository _repository;

  Future<void> _onRequested(
    PronunciationHistoryRequested event,
    Emitter<PronunciationHistoryState> emit,
  ) =>
      _loadPage(1, emit);

  Future<void> _onRefreshed(
    PronunciationHistoryRefreshed event,
    Emitter<PronunciationHistoryState> emit,
  ) =>
      _loadPage(1, emit);

  Future<void> _onNextPageRequested(
    PronunciationHistoryNextPageRequested event,
    Emitter<PronunciationHistoryState> emit,
  ) async {
    final currentState = state;
    if (currentState is! PronunciationHistoryLoaded ||
        currentState.page.page >= currentState.page.totalPages) {
      return;
    }

    await _loadPage(currentState.page.page + 1, emit);
  }

  Future<void> _loadPage(
    int page,
    Emitter<PronunciationHistoryState> emit,
  ) async {
    emit(const PronunciationHistoryLoading());
    final result = await _repository.listAttempts(
      PronunciationAttemptQuery(page: page),
    );
    result.fold(
      onSuccess: (attemptPage) => _emitPage(attemptPage, emit),
      onFailure: (failure) => emit(PronunciationHistoryFailure(failure)),
    );
  }

  void _emitPage(
    PronunciationAttemptPage page,
    Emitter<PronunciationHistoryState> emit,
  ) {
    if (page.page == 1 && page.items.isEmpty) {
      emit(const PronunciationHistoryEmpty());
      return;
    }

    emit(PronunciationHistoryLoaded(page: page));
  }
}
