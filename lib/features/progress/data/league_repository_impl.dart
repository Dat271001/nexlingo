import 'package:dio/dio.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import '../domain/league.dart';

final class LeagueRepositoryImpl implements LeagueRepository {
  const LeagueRepositoryImpl(this._dio, this._tokens);
  final Dio _dio;
  final TokenManager _tokens;
  @override
  Future<Result<LeagueSnapshot>> current() async {
    final revision = _tokens.sessionRevision;
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/leagues/me',
      );
      if (revision != _tokens.sessionRevision) {
        return const Result.failure(
          AppFailure(
            code: AppErrorCode.unauthorized,
            message: 'Session changed',
          ),
        );
      }
      final envelope = response.data;
      if (envelope?['success'] != true ||
          envelope?['data'] is! Map<String, dynamic>) {
        throw const FormatException('Invalid league response');
      }
      return Result.success(map(envelope!['data'] as Map<String, dynamic>));
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  static LeagueSnapshot map(Map<String, dynamic> j) {
    int? count(Object? v) => v is int && v >= 0 ? v : null;
    String? text(Object? v) =>
        v is String && v.trim().isNotEmpty ? v.trim() : null;
    return LeagueSnapshot(
      hidden: j['hidden'] == true,
      participating: j['participating'] == true,
      tier: text(j['tier']),
      cohortSize: count(j['cohortSize']),
      promoteSlots: count(j['promoteSlots']),
      demoteSlots: count(j['demoteSlots']),
      minXpToPromote: count(j['minXpToPromote']),
      myRank: count(j['myRank']),
      myXp: count(j['myXp']),
      myZone: text(j['myZone']),
      standings: List.unmodifiable(
        (j['standings'] is List
                ? j['standings'] as List<dynamic>
                : const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(
              (s) => LeagueStanding(
                rank: count(s['rank']),
                name: text(s['displayName']),
                xp: count(s['xp']),
                zone: text(s['zone']),
                currentViewer: s['currentViewer'] == true,
              ),
            ),
      ),
    );
  }
}
