import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_failure_details.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_detail_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_detail_state.dart';

@injectable
final class PronunciationDetailBloc
    extends Bloc<PronunciationDetailEvent, PronunciationDetailState> {
  PronunciationDetailBloc({required PronunciationAttemptRepository repository})
      : _repository = repository,
        super(const PronunciationDetailInitial()) {
    on<PronunciationDetailRequested>(_onRequested);
  }

  final PronunciationAttemptRepository _repository;

  Future<void> _onRequested(
    PronunciationDetailRequested event,
    Emitter<PronunciationDetailState> emit,
  ) async {
    emit(const PronunciationDetailLoading());
    final result = await _repository.getAttempt(event.attemptId);
    result.fold(
      onSuccess: (detail) => emit(PronunciationDetailLoaded(detail)),
      onFailure: (failure) => _emitFailure(failure, emit),
    );
  }

  void _emitFailure(
    AppFailure failure,
    Emitter<PronunciationDetailState> emit,
  ) {
    if (failure.cause
        case PronunciationFailureDetails(
          code: 'ATTEMPT_NOT_FOUND',
        )) {
      emit(const PronunciationDetailNotFound());
      return;
    }

    emit(PronunciationDetailFailure(failure));
  }
}
