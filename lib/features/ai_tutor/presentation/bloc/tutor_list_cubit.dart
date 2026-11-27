import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import '../../domain/tutor.dart';

final class TutorListState {
  const TutorListState({
    this.items = const [],
    this.loading = false,
    this.loaded = false,
    this.hasMore = false,
    this.unavailable = false,
    this.failure,
    this.notice = 0,
  });
  final List<TutorConversation> items;
  final bool loading, loaded, hasMore, unavailable;
  final AppFailure? failure;
  final int notice;
}

final class TutorListCubit extends Cubit<TutorListState> {
  TutorListCubit(TutorRepository repository, TutorRealtime realtime)
    : repository = repository.createScope(),
      super(const TutorListState()) {
    _revision = this.repository.revision;
    _subscription = realtime.tutorEvents.listen((e) {
      if (e is TutorSessionEnded) {
        _ended = true;
        this.repository.clearSession();
        if (!isClosed) emit(const TutorListState());
      }
    });
  }
  final TutorRepository repository;
  late final int _revision;
  late final StreamSubscription<TutorEvent> _subscription;
  int _page = 0;
  bool _ended = false, _deleting = false;
  bool get _valid => !isClosed && !_ended && _revision == repository.revision;
  Future<void> load({bool more = false}) async {
    if (!_valid || state.loading || (more && !state.hasMore)) {
      return;
    }
    final old = state;
    emit(
      TutorListState(
        items: old.items,
        loading: true,
        loaded: old.loaded,
        hasMore: old.hasMore,
        notice: old.notice,
      ),
    );
    final result = await repository.conversations(page: more ? _page + 1 : 0);
    if (!_valid) return;
    if (result.isFailure) {
      emit(
        TutorListState(
          items: old.items,
          loaded: true,
          hasMore: old.hasMore,
          failure: result.failureOrNull,
          notice: old.notice + 1,
          unavailable: TutorIssue.from(result.failureOrNull) == 9512,
        ),
      );
      return;
    }
    final page = result.dataOrNull!;
    _page = page.page;
    final items = <int, TutorConversation>{
      if (more)
        for (final c in old.items) c.id: c,
      for (final c in page.items) c.id: c,
    };
    emit(
      TutorListState(
        items: List.unmodifiable(
          items.values.skip(items.length > 200 ? items.length - 200 : 0),
        ),
        loaded: true,
        hasMore: page.hasMore,
        notice: old.notice,
      ),
    );
  }

  Future<void> delete(int id) async {
    if (!_valid || _deleting) return;
    _deleting = true;
    final result = await repository.delete(id);
    _deleting = false;
    if (!_valid) return;
    if (result.isFailure) {
      emit(
        TutorListState(
          items: state.items,
          loaded: true,
          hasMore: state.hasMore,
          failure: result.failureOrNull,
          notice: state.notice + 1,
        ),
      );
      return;
    }
    emit(
      TutorListState(
        items: state.items.where((c) => c.id != id).toList(),
        loaded: true,
        hasMore: state.hasMore,
        notice: state.notice,
      ),
    );
    await load();
  }

  @override
  Future<void> close() async {
    _ended = true;
    repository.clearSession();
    await _subscription.cancel();
    await super.close();
  }
}
