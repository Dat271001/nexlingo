import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import '../../domain/entities/speaking_feedback.dart';
import '../../domain/repositories/speaking_repository.dart';

final class SpeakingHomeState {
  const SpeakingHomeState({
    this.items = const [],
    this.loading = false,
    this.failure,
    this.page = -1,
    this.hasMore = true,
    this.selected,
  });
  final List<SpeakingScenario> items;
  final bool loading, hasMore;
  final AppFailure? failure;
  final int page;
  final SpeakingScenario? selected;
}

final class SpeakingHomeCubit extends Cubit<SpeakingHomeState> {
  SpeakingHomeCubit(SpeakingRepository repository)
    : _repository = repository.scoped(),
      super(const SpeakingHomeState());
  final SpeakingRepository _repository;
  String _query = '';
  int _generation = 0;
  Future<void> search(String text) async {
    _query = text.trim();
    _generation++;
    _repository.cancelPendingRequests();
    emit(SpeakingHomeState(selected: state.selected));
    await loadCatalog();
  }

  Future<void> loadCatalog({bool more = false}) async {
    if (state.loading || isClosed || (more && !state.hasMore)) return;
    final generation = _generation;
    final previous = state;
    final items = <int, SpeakingScenario>{
      if (more)
        for (final item in previous.items) item.id: item,
    };
    var page = more ? previous.page + 1 : 0;
    var lastPage = more ? previous.page : -1;
    var hasMore = true;
    AppFailure? failure;

    emit(
      SpeakingHomeState(
        items: previous.items,
        loading: true,
        page: more ? previous.page : -1,
        hasMore: more ? previous.hasMore : true,
        selected: previous.selected,
      ),
    );

    while (true) {
      final result = await _repository.scenarios(
        page: page,
        title: _query.isEmpty ? null : _query,
      );
      if (isClosed ||
          generation != _generation ||
          isSpeakingCancellation(result.failureOrNull)) {
        return;
      }
      if (result.isFailure) {
        failure = result.failureOrNull;
        hasMore = true;
        break;
      }
      final data = result.dataOrNull!;
      for (final item in data.items) {
        items[item.id] = item;
      }
      lastPage = data.page;
      hasMore = data.page + 1 < data.totalPages;
      if (!hasMore) break;
      page = data.page + 1;
    }

    emit(
      SpeakingHomeState(
        items: List.unmodifiable(items.values),
        page: lastPage,
        hasMore: hasMore,
        selected: state.selected,
        failure: failure,
      ),
    );
  }

  Future<void> load({bool more = false}) async {
    if (state.loading || (more && !state.hasMore)) return;
    final page = more ? state.page + 1 : 0;
    final gen = _generation;
    emit(
      SpeakingHomeState(
        items: state.items,
        loading: true,
        page: state.page,
        hasMore: state.hasMore,
        selected: state.selected,
      ),
    );
    final result = await _repository.scenarios(
      page: page,
      title: _query.isEmpty ? null : _query,
    );
    if (isClosed ||
        gen != _generation ||
        isSpeakingCancellation(result.failureOrNull)) {
      return;
    }
    if (result.isFailure) {
      emit(
        SpeakingHomeState(
          items: state.items,
          page: state.page,
          selected: state.selected,
          hasMore: state.hasMore,
          failure: result.failureOrNull,
        ),
      );
      return;
    }
    final data = result.dataOrNull!;
    final items = {
      if (more)
        for (final item in state.items) item.id: item,
      for (final item in data.items) item.id: item,
    };
    emit(
      SpeakingHomeState(
        items: List.unmodifiable(items.values),
        page: data.page,
        hasMore: data.page + 1 < data.totalPages,
        selected: state.selected,
      ),
    );
  }

  void select(SpeakingScenario? scenario) => emit(
    SpeakingHomeState(
      items: state.items,
      loading: state.loading,
      page: state.page,
      hasMore: state.hasMore,
      selected: scenario,
    ),
  );

  @override
  Future<void> close() {
    _repository.cancelPendingRequests();
    return super.close();
  }
}
