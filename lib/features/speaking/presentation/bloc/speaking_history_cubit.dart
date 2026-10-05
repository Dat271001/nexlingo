import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import '../../domain/entities/speaking_report_summary.dart';
import '../../domain/repositories/speaking_repository.dart';

enum SpeakingHistoryPhase {
  initial,
  loading,
  loaded,
  refreshing,
  loadingMore,
  failure,
}

final class SpeakingHistoryState {
  const SpeakingHistoryState({
    this.phase = SpeakingHistoryPhase.initial,
    this.items = const [],
    this.page = -1,
    this.hasMore = false,
    this.failure,
    this.failedMore = false,
  });
  final SpeakingHistoryPhase phase;
  final List<SpeakingReportSummary> items;
  final int page;
  final bool hasMore;
  final AppFailure? failure;
  final bool failedMore;
}

final class SpeakingHistoryCubit extends Cubit<SpeakingHistoryState> {
  SpeakingHistoryCubit(SpeakingRepository repository)
    : _repository = repository.scoped(),
      super(const SpeakingHistoryState());
  final SpeakingRepository _repository;
  Future<void>? _request;
  bool _closing = false;

  Future<void> refresh() async {
    // Serialize refresh behind an already accepted page request.
    if (_request != null) await _request;
    if (_closing || isClosed) return;
    await _load();
  }

  Future<void> loadMore() {
    if (!state.hasMore || state.page < 0) return Future.value();
    return _load(more: true);
  }

  Future<void> _load({bool more = false}) =>
      _request ??= _read(more: more).whenComplete(() => _request = null);

  Future<void> _read({required bool more}) async {
    if (_closing || isClosed) return;
    final previous = state;
    emit(
      SpeakingHistoryState(
        phase: more
            ? SpeakingHistoryPhase.loadingMore
            : previous.page < 0
            ? SpeakingHistoryPhase.loading
            : SpeakingHistoryPhase.refreshing,
        items: previous.items,
        page: previous.page,
        hasMore: previous.hasMore,
      ),
    );
    final result = await _repository.reports(
      page: more ? previous.page + 1 : 0,
    );
    if (_closing || isClosed) return;
    if (result.isFailure) {
      emit(
        SpeakingHistoryState(
          phase: previous.page < 0
              ? SpeakingHistoryPhase.failure
              : SpeakingHistoryPhase.loaded,
          items: previous.items,
          page: previous.page,
          hasMore: previous.hasMore,
          failure: result.failureOrNull,
          failedMore: more,
        ),
      );
      return;
    }
    final page = result.dataOrNull!;
    final byId = <int, SpeakingReportSummary>{
      if (more)
        for (final item in previous.items) item.sessionId: item,
      for (final item in page.items) item.sessionId: item,
    };
    emit(
      SpeakingHistoryState(
        phase: SpeakingHistoryPhase.loaded,
        items: List.unmodifiable(byId.values),
        page: page.page,
        hasMore: page.hasMore,
      ),
    );
  }

  @override
  Future<void> close() {
    _closing = true;
    _repository.cancelPendingRequests();
    return super.close();
  }
}
