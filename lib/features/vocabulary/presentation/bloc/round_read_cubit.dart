import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import '../../domain/entities/vocabulary_models.dart';

final class RoundReadState<T> {
  const RoundReadState({this.data, this.loading = false, this.failure});
  final T? data;
  final bool loading;
  final AppFailure? failure;
}

/// Retains the last successful read during refresh.
final class RoundReadCubit<T> extends Cubit<RoundReadState<T>> {
  RoundReadCubit(this._read) : super(RoundReadState<T>());
  final Future<Result<T>> Function() _read;
  Future<void>? _request;
  Future<void> load() {
    if (isClosed) return Future.value();
    return _request ??= _load().whenComplete(() => _request = null);
  }

  Future<void> _load() async {
    emit(RoundReadState(data: state.data, loading: true));
    final result = await _read();
    if (isClosed) return;
    emit(
      RoundReadState(
        data: result.dataOrNull ?? state.data,
        failure: result.failureOrNull,
      ),
    );
  }
}

final class RoundPageState<T> {
  const RoundPageState({
    this.items = const [],
    this.page = -1,
    this.hasMore = true,
    this.loading = false,
    this.failure,
  });
  final List<T> items;
  final int page;
  final bool hasMore, loading;
  final AppFailure? failure;
}

final class RoundPageCubit<T> extends Cubit<RoundPageState<T>> {
  RoundPageCubit(this._read) : super(RoundPageState<T>());
  final Future<Result<VocabPage<T>>> Function(int page) _read;
  int _epoch = 0;
  Future<void> load({bool refresh = false}) async {
    if (isClosed || (!refresh && (state.loading || !state.hasMore))) return;
    final epoch = ++_epoch, page = refresh ? 0 : state.page + 1;
    emit(
      RoundPageState(
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
        loading: true,
      ),
    );
    final result = await _read(page);
    if (isClosed || epoch != _epoch) return;
    final data = result.dataOrNull;
    emit(
      data == null
          ? RoundPageState(
              items: state.items,
              page: state.page,
              hasMore: state.hasMore,
              failure: result.failureOrNull,
            )
          : RoundPageState(
              items: List.unmodifiable([
                if (!refresh) ...state.items,
                ...data.items,
              ]),
              page: data.page,
              hasMore: data.hasMore,
            ),
    );
  }

  Future<void> reset() async {
    if (isClosed) return;
    ++_epoch;
    emit(RoundPageState<T>());
    await load();
  }
}
