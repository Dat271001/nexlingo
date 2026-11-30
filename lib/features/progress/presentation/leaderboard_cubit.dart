import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';

import '../domain/league.dart';
import '../domain/learning_progress.dart';

final class LeaderboardState {
  const LeaderboardState({
    this.league,
    this.summary,
    this.notificationsEnabled,
    this.global,
    this.leagueLoading = false,
    this.summaryLoading = false,
    this.globalLoading = false,
    this.settingsLoading = false,
    this.leagueFailure,
    this.summaryFailure,
    this.globalFailure,
    this.settingsFailure,
    this.leagueUnavailable = false,
  });

  final LeagueSnapshot? league;
  final LeaderboardSummary? summary;
  final bool? notificationsEnabled;
  final GlobalLeaderboard? global;
  final bool leagueLoading,
      summaryLoading,
      globalLoading,
      settingsLoading,
      leagueUnavailable;
  final AppFailure? leagueFailure,
      summaryFailure,
      globalFailure,
      settingsFailure;

  LeaderboardState copyWith({
    LeagueSnapshot? league,
    LeaderboardSummary? summary,
    GlobalLeaderboard? global,
    bool? notificationsEnabled,
    bool discardStandings = false,
    bool discardGlobal = false,
    bool? leagueLoading,
    bool? summaryLoading,
    bool? globalLoading,
    bool? settingsLoading,
    bool? leagueUnavailable,
    AppFailure? leagueFailure,
    AppFailure? summaryFailure,
    AppFailure? globalFailure,
    AppFailure? settingsFailure,
    bool clearLeagueFailure = false,
    bool clearSummaryFailure = false,
    bool clearGlobalFailure = false,
    bool clearSettingsFailure = false,
  }) => LeaderboardState(
    league: discardStandings ? null : league ?? this.league,
    summary: summary ?? this.summary,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    global: discardStandings || discardGlobal ? null : global ?? this.global,
    leagueLoading: leagueLoading ?? this.leagueLoading,
    summaryLoading: summaryLoading ?? this.summaryLoading,
    globalLoading: globalLoading ?? this.globalLoading,
    settingsLoading: settingsLoading ?? this.settingsLoading,
    leagueUnavailable: leagueUnavailable ?? this.leagueUnavailable,
    leagueFailure: clearLeagueFailure
        ? null
        : leagueFailure ?? this.leagueFailure,
    summaryFailure: clearSummaryFailure
        ? null
        : summaryFailure ?? this.summaryFailure,
    globalFailure: clearGlobalFailure
        ? null
        : globalFailure ?? this.globalFailure,
    settingsFailure: clearSettingsFailure
        ? null
        : settingsFailure ?? this.settingsFailure,
  );
}

final class LeaderboardCubit extends Cubit<LeaderboardState> {
  LeaderboardCubit(this._leagueRepository)
    : _leaderboardRepository = _leagueRepository is LeaderboardRepository
          ? _leagueRepository as LeaderboardRepository
          : null,
      super(const LeaderboardState());

  final LeagueRepository _leagueRepository;
  final LeaderboardRepository? _leaderboardRepository;
  Future<void>? _leagueRequest;
  Future<void>? _summaryRequest;
  final Map<String, Future<void>> _globalRequests = {};

  String? _selection;
  final _cache = <String, GlobalLeaderboard>{};
  int _epoch = 0;

  Future<void> loadLeague({bool force = false}) {
    if (state.leagueUnavailable || (!force && state.league != null)) {
      return Future<void>.value();
    }
    if (_leagueRequest != null) return _leagueRequest!;
    final epoch = _epoch;
    final request = _loadLeague();
    _leagueRequest = request.whenComplete(() {
      if (epoch == _epoch) _leagueRequest = null;
    });
    return _leagueRequest!;
  }

  Future<void> _loadLeague() async {
    if (!isClosed) {
      emit(
        state.copyWith(
          leagueLoading: true,
          clearLeagueFailure: true,
          leagueUnavailable: false,
        ),
      );
    }
    final epoch = _epoch;
    final result = await _leagueRepository.current();
    if (isClosed || epoch != _epoch) return;
    final failure = result.failureOrNull;
    final unavailable = failure != null && _isUnavailable(failure);
    emit(
      state.copyWith(
        league: result.dataOrNull,
        leagueLoading: false,
        leagueFailure: unavailable ? null : failure,
        clearLeagueFailure: result.isSuccess || unavailable,
        leagueUnavailable: unavailable,
      ),
    );
  }

  Future<void> loadSummary({bool force = false}) {
    if (_summaryRequest != null) return _summaryRequest!;
    if (_leaderboardRepository == null) {
      return Future<void>.value();
    }
    if (!force && state.summary != null) return Future<void>.value();
    final epoch = _epoch;
    final request = _loadSummary();
    _summaryRequest = request.whenComplete(() {
      if (epoch == _epoch) _summaryRequest = null;
    });
    return _summaryRequest!;
  }

  Future<void> _loadSummary() async {
    if (!isClosed) {
      emit(state.copyWith(summaryLoading: true, clearSummaryFailure: true));
    }
    final epoch = _epoch;
    final result = await _leaderboardRepository!.summary();
    if (isClosed || epoch != _epoch) return;
    emit(
      state.copyWith(
        summary: result.dataOrNull,
        summaryLoading: false,
        summaryFailure: result.failureOrNull,
        clearSummaryFailure: result.isSuccess,
      ),
    );
  }

  Future<void> loadGlobal({
    required String metric,
    required String period,
    bool force = false,
  }) {
    final key = '$metric|$period';
    final changed = _selection != key;
    _selection = key;
    final cached = _cache[key];
    final pending = _globalRequests[key];
    if (changed || pending == null && (force || cached == null)) {
      emit(
        state.copyWith(
          global: cached,
          discardGlobal: cached == null,
          globalLoading: pending != null || force || cached == null,
          clearGlobalFailure: true,
        ),
      );
    }
    if (pending != null) return pending;
    if (!force && cached != null) return Future.value();
    final epoch = _epoch;
    final request = _fetchGlobal(metric, period, key, epoch);
    return _globalRequests[key] = request.whenComplete(() {
      if (epoch == _epoch) _globalRequests.remove(key);
    });
  }

  Future<void> _fetchGlobal(
    String metric,
    String period,
    String key,
    int epoch,
  ) async {
    final result = await _leaderboardRepository?.global(
      metric: metric,
      period: period,
    );
    if (isClosed || epoch != _epoch) return;
    final data = result?.dataOrNull;
    if (data != null) _cache[key] = data;
    if (key != _selection) return;
    emit(
      state.copyWith(
        global: data,
        globalLoading: false,
        globalFailure: result?.failureOrNull,
        clearGlobalFailure: result?.isSuccess == true,
      ),
    );
  }

  /// A privacy change is a boundary: pre-change responses must never reappear.
  Future<bool> saveSettings({bool? visible, bool? notificationsEnabled}) async {
    final repository = _leaderboardRepository;
    if (repository == null || state.settingsLoading) return false;
    emit(state.copyWith(settingsLoading: true, clearSettingsFailure: true));
    final result = await repository.updateSettings(
      visible: visible,
      notificationsEnabled: notificationsEnabled,
    );
    if (isClosed) return false;
    final settings = result.dataOrNull;
    if (settings == null) {
      emit(
        state.copyWith(
          settingsLoading: false,
          settingsFailure: result.failureOrNull,
        ),
      );
      return false;
    }
    if (visible != null) {
      ++_epoch;
      _cache.clear();
      _globalRequests.clear();
      _selection = null;
      _leagueRequest = null;
      _summaryRequest = null;
    }
    emit(
      state.copyWith(
        summary: LeaderboardSummary(
          visible: settings.visible ?? state.summary?.visible,
          xpWeekly: state.summary?.xpWeekly,
          studyTimeWeekly: state.summary?.studyTimeWeekly,
        ),
        notificationsEnabled: settings.notificationsEnabled,
        settingsLoading: false,
        discardStandings: visible != null,
        leagueLoading: visible == null ? null : false,
        globalLoading: visible == null ? null : false,
        summaryLoading: visible == null ? null : false,
      ),
    );
    return true;
  }

  static bool _isUnavailable(AppFailure failure) {
    final cause = failure.cause;
    return cause is ProgressFailureDetails && cause.code == 9473 ||
        cause is DioException && cause.response?.statusCode == 404;
  }
}
