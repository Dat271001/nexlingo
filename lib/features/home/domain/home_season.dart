enum HomeSeason { spring, summer, autumn, winter }

abstract interface class HomeSeasonRepository {
  Future<HomeSeason> read(String accountId);
  Future<void> save(String accountId, HomeSeason season);
}
