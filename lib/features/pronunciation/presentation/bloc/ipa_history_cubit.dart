import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';

enum IpaHistoryStatus { initial, loading, ready, failure, invalidRoute }

final class IpaHistoryState {
  const IpaHistoryState({
    required this.status,
    required this.phonemeId,
    this.items = const <IpaPracticeHistoryItem>[],
    this.failure,
  });

  const IpaHistoryState.initial()
    : status = IpaHistoryStatus.initial,
      phonemeId = null,
      items = const <IpaPracticeHistoryItem>[],
      failure = null;

  final IpaHistoryStatus status;
  final int? phonemeId;
  final List<IpaPracticeHistoryItem> items;
  final AppFailure? failure;
}

final class IpaHistoryCubit extends Cubit<IpaHistoryState> {
  IpaHistoryCubit({required PronunciationLearningRepository repository})
    : _repository = repository,
      super(const IpaHistoryState.initial());

  final PronunciationLearningRepository _repository;
  int _loadGeneration = 0;
  int? _lastValidPhonemeId;

  Future<void> load(int phonemeId) async {
    if (phonemeId <= 0) {
      _lastValidPhonemeId = null;
      _loadGeneration += 1;
      emit(
        const IpaHistoryState(
          status: IpaHistoryStatus.invalidRoute,
          phonemeId: null,
        ),
      );
      return;
    }

    _lastValidPhonemeId = phonemeId;
    final generation = ++_loadGeneration;
    emit(
      IpaHistoryState(status: IpaHistoryStatus.loading, phonemeId: phonemeId),
    );

    final result = await _repository.getPhonemeHistory(phonemeId);
    if (isClosed || generation != _loadGeneration) {
      return;
    }

    final items = result.dataOrNull;
    if (items == null) {
      emit(
        IpaHistoryState(
          status: IpaHistoryStatus.failure,
          phonemeId: phonemeId,
          failure: result.failureOrNull,
        ),
      );
      return;
    }

    emit(
      IpaHistoryState(
        status: IpaHistoryStatus.ready,
        phonemeId: phonemeId,
        items: items,
      ),
    );
  }

  Future<void> retry() async {
    final phonemeId = _lastValidPhonemeId ?? state.phonemeId;
    if (phonemeId == null || phonemeId <= 0) {
      return;
    }
    await load(phonemeId);
  }
}
