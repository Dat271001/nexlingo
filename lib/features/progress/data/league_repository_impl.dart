import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';

import '../domain/league.dart';
import '../domain/learning_progress.dart';

final class LeagueRepositoryImpl
    implements LeagueRepository, LeaderboardRepository {
  const LeagueRepositoryImpl(this._dio, this._tokens);

  final Dio _dio;
  final TokenManager _tokens;

  @override
  Future<Result<LeagueSnapshot>> current() =>
      _read(() => _dio.get<Map<String, dynamic>>('/api/v1/leagues/me'), map);

  @override
  Future<Result<LeaderboardSummary>> summary() => _read(
    () => _dio.get<Map<String, dynamic>>('/api/v1/leaderboards/me'),
    mapSummary,
  );

  @override
  Future<Result<GlobalLeaderboard>> global({
    required String metric,
    required String period,
    String? from,
    String? to,
    int? limit,
    int? around,
  }) => _read(
    () => _dio.get<Map<String, dynamic>>(
      '/api/v1/leaderboards/global',
      queryParameters: <String, Object?>{
        'metric': metric,
        'period': period,
        if (from != null && from.isNotEmpty) 'from': from,
        if (to != null && to.isNotEmpty) 'to': to,
        'limit': ?limit,
        'around': ?around,
      },
    ),
    mapGlobal,
  );

  @override
  Future<Result<LeaderboardSettings>> updateSettings({
    bool? visible,
    bool? notificationsEnabled,
  }) => _read(
    () => _dio.patch<Map<String, dynamic>>(
      '/api/v1/users/me/leaderboard-settings',
      data: <String, Object?>{
        'visible': ?visible,
        'notificationsEnabled': ?notificationsEnabled,
      },
    ),
    mapSettings,
  );

  Future<Result<T>> _read<T>(
    Future<Response<Map<String, dynamic>>> Function() request,
    T Function(Map<String, dynamic> data) mapper,
  ) async {
    final revision = _tokens.sessionRevision;
    try {
      final response = await request();
      if (revision != _tokens.sessionRevision) {
        return const Result.failure(
          AppFailure(
            code: AppErrorCode.unauthorized,
            message: 'Session changed',
          ),
        );
      }
      final envelope = response.data;
      final data = envelope?['data'];
      if (envelope?['success'] != true || data is! Map) {
        throw const FormatException('Invalid leaderboard response');
      }
      return Result.success(mapper(Map<String, dynamic>.from(data)));
    } catch (error) {
      final failure = error is AppFailure
          ? error
          : ExceptionMapper.toFailure(error);
      final responseData = error is DioException ? error.response?.data : null;
      final code = responseData is Map && responseData['code'] is num
          ? (responseData['code'] as num).toInt()
          : null;
      return Result.failure(
        code == null
            ? failure
            : AppFailure(
                code: failure.code,
                message: failure.message,
                cause: ProgressFailureDetails(code),
              ),
      );
    }
  }

  static LeagueSnapshot map(Map<String, dynamic> j) {
    final rawStandings = j['standings'];
    final standings = rawStandings is List
        ? rawStandings
              .whereType<Map<String, dynamic>>()
              .map((raw) {
                final entry = Map<String, dynamic>.from(raw);
                return LeagueStanding(
                  rank: _integer(entry['rank']),
                  userId: _integer(entry['userId']),
                  name: _text(entry['displayName']),
                  avatarUrl: _text(entry['avatarUrl']),
                  xp: _integer(entry['xp']),
                  zone: _text(entry['zone']),
                  currentViewer: entry['currentViewer'] == true,
                );
              })
              .toList(growable: false)
        : const <LeagueStanding>[];
    final last = j['lastResult'];
    return LeagueSnapshot(
      hidden: j['hidden'] == true,
      participating: j['participating'] == true,
      tier: _text(j['tier']),
      cohortSize: _integer(j['cohortSize']),
      promoteSlots: _integer(j['promoteSlots']),
      demoteSlots: _integer(j['demoteSlots']),
      minXpToPromote: _integer(j['minXpToPromote']),
      myRank: _integer(j['myRank']),
      myXp: _integer(j['myXp']),
      myZone: _text(j['myZone']),
      weekStart: _date(j['weekStart']),
      weekEnd: _date(j['weekEnd']),
      resetsAt: _resetInstant(j['resetsAt']),
      standings: List.unmodifiable(standings),
      lastResult: last is Map
          ? LeagueLastResult(
              weekStart: _date(last['weekStart']),
              tier: _text(last['tier']),
              rank: _integer(last['rank']),
              xp: _integer(last['xp']),
              outcome: _text(last['outcome']),
            )
          : null,
    );
  }

  static LeaderboardSummary mapSummary(Map<String, dynamic> j) {
    return LeaderboardSummary(
      visible: j['visible'] is bool ? j['visible'] as bool : null,
      xpWeekly: _me(j['xpWeekly']),
      studyTimeWeekly: _me(j['studyTimeWeekly']),
    );
  }

  static GlobalLeaderboard mapGlobal(Map<String, dynamic> j) {
    return GlobalLeaderboard(
      metric: _text(j['metric']),
      period: _text(j['period']),
      periodStart: _date(j['periodStart']),
      periodEnd: _date(j['periodEnd']),
      resetsAt: _resetInstant(j['resetsAt']),
      totalParticipants: _integer(j['totalParticipants']),
      top: List.unmodifiable(_entries(j['top'])),
      around: List.unmodifiable(_entries(j['around'])),
      me: _me(j['me']),
    );
  }

  static LeaderboardSettings mapSettings(Map<String, dynamic> j) =>
      LeaderboardSettings(
        visible: j['visible'] is bool ? j['visible'] as bool : null,
        notificationsEnabled: j['notificationsEnabled'] is bool
            ? j['notificationsEnabled'] as bool
            : null,
      );

  static List<LeaderboardEntry> _entries(Object? raw) => raw is List
      ? raw
            .whereType<Map<String, dynamic>>()
            .map((value) {
              final entry = Map<String, dynamic>.from(value);
              return LeaderboardEntry(
                rank: _integer(entry['rank']),
                userId: _integer(entry['userId']),
                displayName: _text(entry['displayName']),
                avatarUrl: _text(entry['avatarUrl']),
                score: _integer(entry['score']),
                currentViewer: entry['currentViewer'] == true,
                myStudent: entry['myStudent'] == true,
              );
            })
            .toList(growable: false)
      : const <LeaderboardEntry>[];

  static LeaderboardMe? _me(Object? raw) => raw is Map
      ? LeaderboardMe(
          rank: _integer(raw['rank']),
          score: _integer(raw['score']),
          gapToNext: _integer(raw['gapToNext']),
          hidden: raw['hidden'] is bool ? raw['hidden'] as bool : null,
        )
      : null;

  static int? _integer(Object? value) =>
      value is int && value >= 0 ? value : null;

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  // Offset-less reset timestamps are Vietnam wall time, not device wall time.
  static DateTime? _resetInstant(Object? value) {
    if (value is! String) return null;
    final parsed = DateTime.tryParse(value);
    if (parsed == null || parsed.isUtc) return parsed;
    return DateTime.tryParse('$value+07:00');
  }

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}
