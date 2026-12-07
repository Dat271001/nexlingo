import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/result.dart';

import '../domain/notification_item.dart';
import '../domain/notification_repository.dart';

final class NotificationState {
  const NotificationState({
    this.items = const [],
    this.unreadCount = 0,
    this.loading = false,
    this.loadingMore = false,
    this.loaded = false,
    this.hasMore = false,
    this.readingId,
    this.markingAll = false,
    this.errorVersion = 0,
  });
  final List<NotificationItem> items;
  final int unreadCount, errorVersion;
  final bool loading, loadingMore, loaded, hasMore, markingAll;
  final int? readingId;
  bool get mutating => markingAll || readingId != null;
  NotificationState copyWith({
    List<NotificationItem>? items,
    int? unreadCount,
    int? errorVersion,
    bool? loading,
    bool? loadingMore,
    bool? loaded,
    bool? hasMore,
    int? readingId,
    bool? markingAll,
    bool clearReading = false,
  }) => NotificationState(
    items: items ?? this.items,
    unreadCount: unreadCount ?? this.unreadCount,
    errorVersion: errorVersion ?? this.errorVersion,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    loaded: loaded ?? this.loaded,
    hasMore: hasMore ?? this.hasMore,
    readingId: clearReading ? null : readingId ?? this.readingId,
    markingAll: markingAll ?? this.markingAll,
  );
}

final class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit(this._repository) : super(const NotificationState());
  final NotificationRepository _repository;
  String? _account;
  String? get accountId => _account;
  int _generation = 0, _page = 0, _mutation = 0;
  bool _countBusy = false, _countAgain = false, _refreshAgain = false;
  bool inboxVisible = false;
  bool _initialCountDeferred = false;

  void bindAccount(String? account, {bool deferInitialCount = false}) {
    if (_account == account || isClosed) return;
    _account = account;
    _generation++;
    _page = 0;
    _mutation = 0;
    _countBusy = _countAgain = _refreshAgain = false;
    inboxVisible = false;
    _initialCountDeferred = account != null && deferInitialCount;
    emit(const NotificationState());
    if (account != null && !deferInitialCount) refreshCount();
  }

  /// Home releases its optional badge read after the initial overview settles.
  Future<void> loadDeferredCount() {
    if (!_initialCountDeferred || isClosed) return Future.value();
    _initialCountDeferred = false;
    return refreshCount();
  }

  bool _current(int generation) => !isClosed && _generation == generation;

  /// Look only as far back as the newest unseen league result. Inbox paging
  /// and badge state must not change underneath a user opening notifications.
  Future<NotificationItem?> unreadLeagueResult(int seenId) async {
    final account = _account, generation = _generation;
    var unread = state.unreadCount;
    if (account == null || unread == 0 || isClosed) return null;
    for (var page = 0; unread > 0; page++) {
      final response = await _repository.load(account, page: page);
      if (!_current(generation)) return null;
      final data = response.dataOrNull;
      if (data == null || data.currentPage != page || data.items.isEmpty) break;
      for (final item in data.items) {
        if (item.id <= seenId) return null;
        if (item.type == 'LEAGUE_RESULT') return item.read ? null : item;
        if (!item.read) unread--;
      }
      if (!data.hasMore) break;
    }
    return null;
  }

  Future<void> refreshCount() async {
    final account = _account;
    if (account == null || isClosed) return;
    _initialCountDeferred = false;
    if (_countBusy) {
      _countAgain = true;
      return;
    }
    _countBusy = true;
    final generation = _generation;
    final result = await _repository.unreadCount(account);
    if (!_current(generation)) return;
    if (result case Success<int>(:final data)) {
      emit(state.copyWith(unreadCount: data));
    }
    _countBusy = false;
    if (_countAgain) {
      _countAgain = false;
      await refreshCount();
    }
  }

  Future<void> refresh() => _load(false);
  Future<void> loadMore() => _load(true);
  Future<void> _load(bool more) async {
    final account = _account;
    if (account == null || isClosed || (more && !state.hasMore)) return;
    if (state.loading || state.loadingMore || state.mutating) {
      if (!more) _refreshAgain = true;
      return;
    }
    final generation = _generation, mutation = _mutation;
    final page = more ? _page + 1 : 0;
    emit(state.copyWith(loading: !more, loadingMore: more));
    final result = await _repository.load(account, page: page);
    if (!_current(generation)) return;
    if (mutation != _mutation) {
      _refreshAgain = true;
    } else if (result case Success<NotificationPageData>(:final data)) {
      final byId = {
        if (more)
          for (final item in state.items) item.id: item,
      };
      for (final item in data.items) {
        byId[item.id] = item;
      }
      _page = data.currentPage;
      emit(
        state.copyWith(
          items: List.unmodifiable(byId.values),
          loaded: true,
          hasMore: data.hasMore,
        ),
      );
    } else {
      emit(state.copyWith(errorVersion: state.errorVersion + 1));
    }
    emit(state.copyWith(loading: false, loadingMore: false));
    if (_refreshAgain) {
      _refreshAgain = false;
      await refresh();
    }
  }

  Future<bool> markRead(NotificationItem item) async {
    if (state.mutating || _account == null || isClosed) return false;
    if (item.read) return true;
    final generation = _generation;
    emit(state.copyWith(readingId: item.id));
    final result = await _repository.markRead(_account!, item.id);
    if (!_current(generation)) return false;
    if (result.isSuccess) {
      _mutation++;
      emit(
        state.copyWith(
          items: [
            for (final entry in state.items)
              entry.id == item.id ? entry.asRead() : entry,
          ],
        ),
      );
      refreshCount();
    }
    emit(state.copyWith(clearReading: true));
    _refreshAfterMutation();
    return result.isSuccess;
  }

  Future<void> markAllRead() async {
    if (state.mutating || _account == null || isClosed) return;
    final generation = _generation;
    emit(state.copyWith(markingAll: true));
    final result = await _repository.markAllRead(_account!);
    if (!_current(generation)) return;
    if (result.isSuccess) {
      _mutation++;
      emit(
        state.copyWith(items: [for (final item in state.items) item.asRead()]),
      );
      refreshCount();
    } else {
      emit(state.copyWith(errorVersion: state.errorVersion + 1));
    }
    emit(state.copyWith(markingAll: false));
    _refreshAfterMutation();
  }

  void _refreshAfterMutation() {
    if (_refreshAgain) {
      _refreshAgain = false;
      refresh();
    }
  }

  void onForeground() {
    refreshCount();
    if (inboxVisible) refresh();
  }
}
