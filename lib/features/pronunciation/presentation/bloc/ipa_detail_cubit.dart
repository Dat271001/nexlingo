import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';

enum IpaDetailStatus { initial, loading, ready, failure, invalidRoute }

enum IpaDetailHistoryStatus { initial, loading, ready, failure }

enum IpaDetailBookmarkStatus { unknown, loading, ready, failure }

const Object _unchanged = Object();

final class IpaDetailState {
  const IpaDetailState({
    required this.status,
    required this.historyStatus,
    this.detail,
    this.history = const <IpaPracticeHistoryItem>[],
    this.failure,
    this.historyFailure,
    this.bookmarkStatus = IpaDetailBookmarkStatus.unknown,
    this.isBookmarked,
    this.bookmarkFailure,
  });

  const IpaDetailState.initial()
    : status = IpaDetailStatus.initial,
      historyStatus = IpaDetailHistoryStatus.initial,
      detail = null,
      history = const <IpaPracticeHistoryItem>[],
      failure = null,
      historyFailure = null,
      bookmarkStatus = IpaDetailBookmarkStatus.unknown,
      isBookmarked = null,
      bookmarkFailure = null;

  final IpaDetailStatus status;
  final IpaDetailHistoryStatus historyStatus;
  final IpaDetailBookmarkStatus bookmarkStatus;
  final IpaPhonemeDetail? detail;
  final List<IpaPracticeHistoryItem> history;
  final AppFailure? failure;
  final AppFailure? historyFailure;
  final bool? isBookmarked;
  final AppFailure? bookmarkFailure;

  IpaDetailState copyWith({
    IpaDetailStatus? status,
    IpaDetailHistoryStatus? historyStatus,
    IpaPhonemeDetail? detail,
    List<IpaPracticeHistoryItem>? history,
    AppFailure? failure,
    AppFailure? historyFailure,
    IpaDetailBookmarkStatus? bookmarkStatus,
    Object? isBookmarked = _unchanged,
    AppFailure? bookmarkFailure,
    bool clearFailure = false,
    bool clearHistoryFailure = false,
    bool clearBookmarkFailure = false,
  }) {
    return IpaDetailState(
      status: status ?? this.status,
      historyStatus: historyStatus ?? this.historyStatus,
      bookmarkStatus: bookmarkStatus ?? this.bookmarkStatus,
      detail: detail ?? this.detail,
      history: history ?? this.history,
      failure: clearFailure ? null : failure ?? this.failure,
      historyFailure: clearHistoryFailure
          ? null
          : historyFailure ?? this.historyFailure,
      isBookmarked: identical(isBookmarked, _unchanged)
          ? this.isBookmarked
          : isBookmarked as bool?,
      bookmarkFailure: clearBookmarkFailure
          ? null
          : bookmarkFailure ?? this.bookmarkFailure,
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
  int _bookmarkGeneration = 0;
  final Set<int> _pendingBookmarkPhonemeIds = <int>{};
  int? _loadedPhonemeId;

  Future<void> load(int phonemeId) async {
    if (phonemeId <= 0) {
      _loadedPhonemeId = null;
      _loadGeneration += 1;
      _historyGeneration += 1;
      _bookmarkGeneration += 1;
      _pendingBookmarkPhonemeIds.clear();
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
    _bookmarkGeneration += 1;
    _pendingBookmarkPhonemeIds.clear();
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
        bookmarkStatus: IpaDetailBookmarkStatus.loading,
        detail: detail,
      ),
    );
    await Future.wait(<Future<void>>[
      _loadHistory(detail.phoneme.id),
      resolveBookmarkMembership(detail.phoneme.id),
    ]);
  }

  Future<void> refreshHistory() async {
    final phonemeId = _loadedPhonemeId;
    if (phonemeId == null || state.status != IpaDetailStatus.ready) {
      return;
    }
    await _loadHistory(phonemeId);
  }

  Future<void> resolveBookmarkMembership(int phonemeId) async {
    if (phonemeId <= 0 ||
        _loadedPhonemeId != phonemeId ||
        state.status != IpaDetailStatus.ready) {
      return;
    }

    final generation = ++_bookmarkGeneration;
    emit(
      state.copyWith(
        bookmarkStatus: IpaDetailBookmarkStatus.loading,
        isBookmarked: null,
        clearBookmarkFailure: true,
      ),
    );

    final result = await _repository.getBookmarks();
    if (!_isCurrentBookmark(generation)) {
      return;
    }

    final bookmarks = result.dataOrNull;
    if (bookmarks == null) {
      emit(
        state.copyWith(
          bookmarkStatus: IpaDetailBookmarkStatus.failure,
          isBookmarked: null,
          bookmarkFailure: result.failureOrNull,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        bookmarkStatus: IpaDetailBookmarkStatus.ready,
        isBookmarked: bookmarks.any((item) => item.phonemeId == phonemeId),
        clearBookmarkFailure: true,
      ),
    );
  }

  Future<void> toggleBookmark() async {
    final phonemeId = _loadedPhonemeId;
    final previousValue = state.isBookmarked;
    if (phonemeId == null ||
        previousValue == null ||
        state.status != IpaDetailStatus.ready ||
        _pendingBookmarkPhonemeIds.contains(phonemeId)) {
      return;
    }

    _pendingBookmarkPhonemeIds.add(phonemeId);
    emit(
      state.copyWith(
        bookmarkStatus: IpaDetailBookmarkStatus.loading,
        clearBookmarkFailure: true,
      ),
    );

    final result = await _repository.toggleBookmark(phonemeId);
    if (isClosed || _loadedPhonemeId != phonemeId) {
      _pendingBookmarkPhonemeIds.remove(phonemeId);
      return;
    }

    _pendingBookmarkPhonemeIds.remove(phonemeId);
    final bookmarkState = result.dataOrNull;
    if (bookmarkState == null) {
      emit(
        state.copyWith(
          bookmarkStatus: IpaDetailBookmarkStatus.ready,
          isBookmarked: previousValue,
          bookmarkFailure: result.failureOrNull,
        ),
      );
      return;
    }

    _repository.invalidateAfterBookmarkSuccess(phonemeId: phonemeId);
    emit(
      state.copyWith(
        bookmarkStatus: IpaDetailBookmarkStatus.ready,
        isBookmarked: bookmarkState.isBookmarked,
        clearBookmarkFailure: true,
      ),
    );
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

  bool _isCurrentBookmark(int generation) =>
      !isClosed && generation == _bookmarkGeneration;
}
