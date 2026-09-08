import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_mastery.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';

enum IpaMasteryStatus { initial, loading, ready, failure }

final class IpaMasteryState {
  const IpaMasteryState({required this.status, this.mastery, this.failure});

  const IpaMasteryState.initial()
    : status = IpaMasteryStatus.initial,
      mastery = null,
      failure = null;

  final IpaMasteryStatus status;
  final IpaMasterySummary? mastery;
  final AppFailure? failure;
}

final class IpaMasteryCubit extends Cubit<IpaMasteryState> {
  IpaMasteryCubit({required PronunciationLearningRepository repository})
    : _repository = repository,
      super(const IpaMasteryState.initial());

  final PronunciationLearningRepository _repository;
  int _requestGeneration = 0;

  Future<void> load() async {
    final requestGeneration = ++_requestGeneration;
    emit(
      IpaMasteryState(status: IpaMasteryStatus.loading, mastery: state.mastery),
    );

    final result = await _repository.getMastery();
    if (isClosed || requestGeneration != _requestGeneration) {
      return;
    }
    emit(
      result.fold(
        onSuccess: (mastery) =>
            IpaMasteryState(status: IpaMasteryStatus.ready, mastery: mastery),
        onFailure: (failure) => IpaMasteryState(
          status: IpaMasteryStatus.failure,
          mastery: state.mastery,
          failure: failure,
        ),
      ),
    );
  }

  Future<void> retry() => load();
}
