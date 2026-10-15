import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/home_season.dart';

final class HomeSeasonState {
  const HomeSeasonState({
    this.season = HomeSeason.summer,
    this.ready = false,
    this.saving = false,
  });
  final HomeSeason season;
  final bool ready, saving;
}

final class HomeSeasonCubit extends Cubit<HomeSeasonState> {
  HomeSeasonCubit(this.repository, this.accountId)
    : super(const HomeSeasonState());
  final HomeSeasonRepository repository;
  final String accountId;
  Future<void>? _loading;

  Future<void> load() => _loading ??= _read();

  Future<void> _read() async {
    HomeSeason season;
    try {
      season = await repository.read(accountId);
    } catch (_) {
      season = HomeSeason.summer;
    }
    if (!isClosed) emit(HomeSeasonState(season: season, ready: true));
  }

  Future<bool> apply(HomeSeason season) async {
    if (isClosed || !state.ready || state.saving) return false;
    if (season == state.season) return true;
    final previous = state.season;
    emit(HomeSeasonState(season: previous, ready: true, saving: true));
    try {
      await repository.save(accountId, season);
      if (isClosed) return false;
      emit(HomeSeasonState(season: season, ready: true));
      return true;
    } catch (_) {
      if (!isClosed) emit(HomeSeasonState(season: previous, ready: true));
      return false;
    }
  }
}
