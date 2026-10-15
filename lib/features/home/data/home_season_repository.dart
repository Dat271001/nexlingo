import 'package:shared_preferences/shared_preferences.dart';

import '../domain/home_season.dart';

final class SharedPreferencesHomeSeasonRepository
    implements HomeSeasonRepository {
  const SharedPreferencesHomeSeasonRepository();

  static String keyFor(String accountId) =>
      'home.season.v1.${Uri.encodeComponent(accountId)}';

  @override
  Future<HomeSeason> read(String accountId) async {
    final preferences = await SharedPreferences.getInstance();
    final value = preferences.get(keyFor(accountId));
    return HomeSeason.values
            .where((season) => season.name == value)
            .firstOrNull ??
        HomeSeason.summer;
  }

  @override
  Future<void> save(String accountId, HomeSeason season) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setString(keyFor(accountId), season.name)) {
      throw StateError('Season preference was not saved');
    }
  }
}
