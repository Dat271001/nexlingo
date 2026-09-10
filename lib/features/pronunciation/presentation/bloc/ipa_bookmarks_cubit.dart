import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_bookmark.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';

enum IpaBookmarksStatus { initial, loading, ready, failure }

final class IpaBookmarksState {
  const IpaBookmarksState({
    required this.status,
    this.items = const <IpaBookmark>[],
    this.pendingPhonemeIds = const <int>{},
    this.failure,
    this.actionFailure,
  });

  const IpaBookmarksState.initial() : this(status: IpaBookmarksStatus.initial);

  final IpaBookmarksStatus status;
  final List<IpaBookmark> items;
  final Set<int> pendingPhonemeIds;
  final AppFailure? failure;
  final AppFailure? actionFailure;

  IpaBookmarksState copyWith({
    IpaBookmarksStatus? status,
    List<IpaBookmark>? items,
    Set<int>? pendingPhonemeIds,
    AppFailure? failure,
    AppFailure? actionFailure,
    bool clearFailure = false,
    bool clearActionFailure = false,
  }) {
    return IpaBookmarksState(
      status: status ?? this.status,
      items: items ?? this.items,
      pendingPhonemeIds: pendingPhonemeIds ?? this.pendingPhonemeIds,
      failure: clearFailure ? null : failure ?? this.failure,
      actionFailure: clearActionFailure
          ? null
          : actionFailure ?? this.actionFailure,
    );
  }
}

final class IpaBookmarksCubit extends Cubit<IpaBookmarksState> {
  IpaBookmarksCubit({required PronunciationLearningRepository repository})
    : _repository = repository,
      super(const IpaBookmarksState.initial());

  final PronunciationLearningRepository _repository;
  int _loadGeneration = 0;

  Future<void> load() async {
    final generation = ++_loadGeneration;
    emit(
      state.copyWith(
        status: IpaBookmarksStatus.loading,
        clearFailure: true,
        clearActionFailure: true,
      ),
    );

    final result = await _repository.getBookmarks();
    if (isClosed || generation != _loadGeneration) {
      return;
    }

    emit(
      result.fold(
        onSuccess: (items) => IpaBookmarksState(
          status: IpaBookmarksStatus.ready,
          items: items,
          pendingPhonemeIds: state.pendingPhonemeIds,
        ),
        onFailure: (failure) => state.copyWith(
          status: IpaBookmarksStatus.failure,
          failure: failure,
          clearActionFailure: true,
        ),
      ),
    );
  }

  Future<void> retry() => load();

  Future<void> toggleBookmark(int phonemeId) async {
    if (phonemeId <= 0 || state.pendingPhonemeIds.contains(phonemeId)) {
      return;
    }

    emit(
      state.copyWith(
        pendingPhonemeIds: _withPending(phonemeId),
        clearActionFailure: true,
      ),
    );

    final result = await _repository.toggleBookmark(phonemeId);
    if (isClosed) {
      return;
    }

    final pending = _withoutPending(phonemeId);
    final bookmarkState = result.dataOrNull;
    if (bookmarkState == null) {
      emit(
        state.copyWith(
          pendingPhonemeIds: pending,
          actionFailure: result.failureOrNull,
        ),
      );
      return;
    }

    _repository.invalidateAfterBookmarkSuccess(phonemeId: phonemeId);
    final items = bookmarkState.isBookmarked
        ? state.items
        : state.items
              .where((item) => item.phonemeId != bookmarkState.phonemeId)
              .toList(growable: false);
    emit(
      state.copyWith(
        status: state.status == IpaBookmarksStatus.initial
            ? IpaBookmarksStatus.ready
            : state.status,
        items: items,
        pendingPhonemeIds: pending,
        clearActionFailure: true,
      ),
    );
  }

  Set<int> _withPending(int phonemeId) =>
      Set<int>.unmodifiable(<int>{...state.pendingPhonemeIds, phonemeId});

  Set<int> _withoutPending(int phonemeId) {
    final pending = Set<int>.of(state.pendingPhonemeIds)..remove(phonemeId);
    return Set<int>.unmodifiable(pending);
  }
}
