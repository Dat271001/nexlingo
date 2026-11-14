import 'package:nexlingo/core/error/result.dart';

abstract interface class LeagueRepository {
  Future<Result<LeagueSnapshot>> current();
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
}

final class LeagueStanding {
  const LeagueStanding({
    this.rank,
    this.name,
    this.xp,
    this.zone,
    this.currentViewer = false,
  });
  final int? rank, xp;
  final String? name, zone;
  final bool currentViewer;
}
