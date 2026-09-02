import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';

enum IpaDetailStatus { initial, loading, ready, failure, invalidRoute }

enum IpaDetailHistoryStatus { initial, loading, ready, failure }

final class IpaDetailState {
  const IpaDetailState({
    required this.status,
    required this.historyStatus,
    this.detail,
    this.history = const <IpaPracticeHistoryItem>[],
    this.failure,
    this.historyFailure,
  });

  const IpaDetailState.initial()
    : status = IpaDetailStatus.initial,
      historyStatus = IpaDetailHistoryStatus.initial,
      detail = null,
      history = const <IpaPracticeHistoryItem>[],
      failure = null,
      historyFailure = null;

  final IpaDetailStatus status;
  final IpaDetailHistoryStatus historyStatus;
  final IpaPhonemeDetail? detail;
  final List<IpaPracticeHistoryItem> history;
  final AppFailure? failure;
  final AppFailure? historyFailure;

  IpaDetailState copyWith({
    IpaDetailStatus? status,
    IpaDetailHistoryStatus? historyStatus,
    IpaPhonemeDetail? detail,
    List<IpaPracticeHistoryItem>? history,
    AppFailure? failure,
    AppFailure? historyFailure,
    bool clearFailure = false,
    bool clearHistoryFailure = false,
  }) {
    return IpaDetailState(
      status: status ?? this.status,
      historyStatus: historyStatus ?? this.historyStatus,
      detail: detail ?? this.detail,
      history: history ?? this.history,
      failure: clearFailure ? null : failure ?? this.failure,
      historyFailure: clearHistoryFailure
          ? null
          : historyFailure ?? this.historyFailure,
    );
  }
}

final class IpaDetailCubit extends Cubit<IpaDetailState> {
  IpaDetailCubit({required PronunciationLearningRepository repository})
    : _repository = repository,
      super(const IpaDetailState.initial());

  final PronunciationLearningRepository _repository;
  int _loadGeneration = 0;
  int _historyGeneration = 0;
  int? _loadedPhonemeId;

  Future<void> load(int phonemeId) async {
    if (phonemeId <= 0) {
      _loadedPhonemeId = null;
      _loadGeneration += 1;
      _historyGeneration += 1;
      emit(
        const IpaDetailState(
          status: IpaDetailStatus.invalidRoute,
          historyStatus: IpaDetailHistoryStatus.initial,
        ),
      );
      return;
    }

    final generation = ++_loadGeneration;
    _historyGeneration += 1;
    emit(
      const IpaDetailState(
        status: IpaDetailStatus.loading,
        historyStatus: IpaDetailHistoryStatus.initial,
      ),
    );

    final detailResult = await _repository.getPhonemeDetail(phonemeId);
    if (!_isCurrentLoad(generation)) {
      return;
    }

    final detail = detailResult.dataOrNull;
    if (detail == null) {
      _loadedPhonemeId = null;
      emit(
        IpaDetailState(
          status: IpaDetailStatus.failure,
          historyStatus: IpaDetailHistoryStatus.initial,
          failure: detailResult.failureOrNull,
        ),
      );
      return;
    }

    _loadedPhonemeId = detail.phoneme.id;
    emit(
      IpaDetailState(
        status: IpaDetailStatus.ready,
        historyStatus: IpaDetailHistoryStatus.loading,
        detail: detail,
      ),
    );
    await _loadHistory(detail.phoneme.id);
  }

  Future<void> refreshHistory() async {
    final phonemeId = _loadedPhonemeId;
    if (phonemeId == null || state.status != IpaDetailStatus.ready) {
      return;
    }
    await _loadHistory(phonemeId);
  }

  void onPracticeSucceeded(int phonemeId) {
    if (_loadedPhonemeId != phonemeId ||
        state.status != IpaDetailStatus.ready) {
      return;
    }
    _repository.invalidateAfterPracticeSuccess(phonemeId: phonemeId);
    unawaited(refreshHistory());
  }

  Future<void> _loadHistory(int phonemeId) async {
    final generation = ++_historyGeneration;
    emit(
      state.copyWith(
        historyStatus: IpaDetailHistoryStatus.loading,
        clearHistoryFailure: true,
      ),
    );

    final historyResult = await _repository.getPhonemeHistory(phonemeId);
    if (!_isCurrentHistory(generation)) {
      return;
    }

    final history = historyResult.dataOrNull;
    if (history == null) {
      emit(
        state.copyWith(
          historyStatus: IpaDetailHistoryStatus.failure,
          historyFailure: historyResult.failureOrNull,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        historyStatus: IpaDetailHistoryStatus.ready,
        history: history,
        clearHistoryFailure: true,
      ),
    );
  }

  bool _isCurrentLoad(int generation) =>
      !isClosed && generation == _loadGeneration;

  bool _isCurrentHistory(int generation) =>
      !isClosed && generation == _historyGeneration;
}
