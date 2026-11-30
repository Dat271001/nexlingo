import 'package:nexlingo/core/error/result.dart';

abstract interface class LeagueRepository {
  Future<Result<LeagueSnapshot>> current();
}

/// Reads and updates the account-wide leaderboard surfaces.
///
/// Kept separate from [LeagueRepository] so existing course/progress fakes and
/// integrations that only know about the weekly league remain source
/// compatible.
abstract interface class LeaderboardRepository {
  Future<Result<LeaderboardSummary>> summary();

  Future<Result<GlobalLeaderboard>> global({
    required String metric,
    required String period,
    String? from,
    String? to,
    int? limit,
    int? around,
  });

  Future<Result<LeaderboardSettings>> updateSettings({
    bool? visible,
    bool? notificationsEnabled,
  });
}

final class LeagueSnapshot {
  const LeagueSnapshot({
    required this.hidden,
    required this.participating,
    required this.standings,
    this.tier,
    this.cohortSize,
    this.promoteSlots,
    this.demoteSlots,
    this.minXpToPromote,
    this.myRank,
    this.myXp,
    this.myZone,
    this.weekStart,
    this.weekEnd,
    this.resetsAt,
    this.lastResult,
  });
  final bool hidden, participating;
  final String? tier, myZone;
  final int? cohortSize,
      promoteSlots,
      demoteSlots,
      minXpToPromote,
      myRank,
      myXp;
  final List<LeagueStanding> standings;
  final DateTime? weekStart, weekEnd, resetsAt;
  final LeagueLastResult? lastResult;
}

final class LeagueStanding {
  const LeagueStanding({
    this.rank,
    this.name,
    this.xp,
    this.zone,
    this.currentViewer = false,
    this.userId,
    this.avatarUrl,
  });
  final int? rank, xp;
  final String? name, zone;
  final bool currentViewer;
  final int? userId;
  final String? avatarUrl;
}

final class LeagueLastResult {
  const LeagueLastResult({
    this.weekStart,
    this.tier,
    this.rank,
    this.xp,
    this.outcome,
  });

  final DateTime? weekStart;
  final String? tier, outcome;
  final int? rank, xp;
}

final class LeaderboardMe {
  const LeaderboardMe({this.rank, this.score, this.gapToNext, this.hidden});

  final int? rank, score, gapToNext;
  final bool? hidden;
}

final class LeaderboardSummary {
  const LeaderboardSummary({this.visible, this.xpWeekly, this.studyTimeWeekly});

  final bool? visible;
  final LeaderboardMe? xpWeekly, studyTimeWeekly;
}

final class LeaderboardEntry {
  const LeaderboardEntry({
    this.rank,
    this.userId,
    this.displayName,
    this.avatarUrl,
    this.score,
    this.currentViewer = false,
    this.myStudent = false,
  });

  final int? rank, userId, score;
  final String? displayName, avatarUrl;
  final bool currentViewer, myStudent;
}

final class GlobalLeaderboard {
  const GlobalLeaderboard({
    this.metric,
    this.period,
    this.periodStart,
    this.periodEnd,
    this.resetsAt,
    this.totalParticipants,
    this.top = const [],
    this.around = const [],
    this.me,
  });

  final String? metric, period;
  final DateTime? periodStart, periodEnd, resetsAt;
  final int? totalParticipants;
  final List<LeaderboardEntry> top, around;
  final LeaderboardMe? me;
}

final class LeaderboardSettings {
  const LeaderboardSettings({this.visible, this.notificationsEnabled});

  final bool? visible, notificationsEnabled;
}
