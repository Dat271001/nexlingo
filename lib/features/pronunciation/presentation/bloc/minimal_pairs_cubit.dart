import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_minimal_pair.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';

enum MinimalPairsStatus { initial, loading, ready, failure }

final class MinimalPairsState {
  const MinimalPairsState({
    required this.status,
    required this.pairs,
    this.failure,
  });

  const MinimalPairsState.initial()
    : status = MinimalPairsStatus.initial,
      pairs = const <IpaMinimalPair>[],
      failure = null;

  final MinimalPairsStatus status;
  final List<IpaMinimalPair> pairs;
  final AppFailure? failure;
}

final class MinimalPairsCubit extends Cubit<MinimalPairsState> {
  MinimalPairsCubit({required PronunciationLearningRepository repository})
    : _repository = repository,
      super(const MinimalPairsState.initial());

  final PronunciationLearningRepository _repository;
  int _requestGeneration = 0;

  Future<void> load() async {
    final requestGeneration = ++_requestGeneration;
    emit(
      MinimalPairsState(status: MinimalPairsStatus.loading, pairs: state.pairs),
    );
    final result = await _repository.getMinimalPairs();
    if (isClosed || requestGeneration != _requestGeneration) {
      return;
    }
    emit(
      result.fold(
        onSuccess: (pairs) =>
            MinimalPairsState(status: MinimalPairsStatus.ready, pairs: pairs),
        onFailure: (failure) => MinimalPairsState(
          status: MinimalPairsStatus.failure,
          pairs: state.pairs,
          failure: failure,
        ),
      ),
    );
  }

  Future<void> retry() => load();
}
