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
  Future<void> load({bool more = false}) async {
    if (state.loading || (more && !state.hasMore)) return;
    final page = more ? state.page + 1 : 0;
    emit(
      SpeakingHomeState(
        items: state.items,
        loading: true,
        page: state.page,
        hasMore: state.hasMore,
        selected: state.selected,
      ),
    );
    final result = await _repository.scenarios(page: page);
    if (isClosed || isSpeakingCancellation(result.failureOrNull)) return;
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
