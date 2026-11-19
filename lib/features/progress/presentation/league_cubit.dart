import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import '../domain/league.dart';

final class LeagueState {
  const LeagueState({this.data, this.loading = false, this.failure});
  final LeagueSnapshot? data;
  final bool loading;
  final AppFailure? failure;
}

final class LeagueCubit extends Cubit<LeagueState> {
  LeagueCubit(this._repository) : super(const LeagueState());
  final LeagueRepository _repository;
  Future<void>? _request;
  Future<void> load() =>
      _request ??= _load().whenComplete(() => _request = null);
  Future<void> _load() async {
    if (isClosed) return;
    emit(LeagueState(data: state.data, loading: true));
    final result = await _repository.current();
    if (!isClosed) {
      emit(
        LeagueState(
          data: result.dataOrNull ?? state.data,
          failure: result.failureOrNull,
        ),
      );
    }
  }
}
