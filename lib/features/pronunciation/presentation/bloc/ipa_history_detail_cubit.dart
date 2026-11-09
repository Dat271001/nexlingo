import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_assessment_presentation.dart';

enum IpaHistoryDetailStatus {
  initial,
  loading,
  ready,
  failure,
  notFound,
  invalidRoute,
}

final class IpaHistoryDetailState {
  const IpaHistoryDetailState({
    required this.status,
    required this.practiceId,
    this.detail,
    this.failure,
  });

  const IpaHistoryDetailState.initial()
    : status = IpaHistoryDetailStatus.initial,
      practiceId = null,
      detail = null,
      failure = null;

  final IpaHistoryDetailStatus status;
  final int? practiceId;
  final IpaPracticeHistoryDetail? detail;
  final AppFailure? failure;
}

final class IpaHistoryDetailCubit extends Cubit<IpaHistoryDetailState> {
  IpaHistoryDetailCubit({required PronunciationLearningRepository repository})
    : _repository = repository,
      super(const IpaHistoryDetailState.initial());

  final PronunciationLearningRepository _repository;
  int _loadGeneration = 0;
  int? _lastValidPracticeId;

  Future<void> load(int practiceId) async {
    if (practiceId <= 0) {
      _lastValidPracticeId = null;
      _loadGeneration += 1;
      emit(
        const IpaHistoryDetailState(
          status: IpaHistoryDetailStatus.invalidRoute,
          practiceId: null,
        ),
      );
      return;
    }

    _lastValidPracticeId = practiceId;
    final generation = ++_loadGeneration;
    emit(
      IpaHistoryDetailState(
        status: IpaHistoryDetailStatus.loading,
        practiceId: practiceId,
      ),
    );

    final result = await _repository.getPracticeHistoryDetail(practiceId);
    if (isClosed || generation != _loadGeneration) {
      return;
    }

    final detail = result.dataOrNull;
    if (detail == null) {
      final failure = result.failureOrNull;
      emit(
        IpaHistoryDetailState(
          status: isIpaPracticeLogNotFound(failure)
              ? IpaHistoryDetailStatus.notFound
              : IpaHistoryDetailStatus.failure,
          practiceId: practiceId,
          failure: failure,
        ),
      );
      return;
    }

    emit(
      IpaHistoryDetailState(
        status: IpaHistoryDetailStatus.ready,
        practiceId: practiceId,
        detail: detail,
      ),
    );
  }

  Future<void> retry() async {
    final practiceId = _lastValidPracticeId ?? state.practiceId;
    if (practiceId == null || practiceId <= 0) {
      return;
    }
    await load(practiceId);
  }
}
