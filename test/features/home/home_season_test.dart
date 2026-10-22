import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/home/data/home_season_repository.dart';
import 'package:nexlingo/features/home/domain/home_season.dart';
import 'package:nexlingo/features/home/presentation/seasonal/home_season_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const repository = SharedPreferencesHomeSeasonRepository();
  for (final value in [null, 'FUTURE_SEASON', 123, true]) {
    test(
      'invalid preference $value falls back without overwriting storage',
      () async {
        final key = SharedPreferencesHomeSeasonRepository.keyFor('user-a');
        SharedPreferences.setMockInitialValues({key: ?value});
        expect(await repository.read('user-a'), HomeSeason.summer);
        expect((await SharedPreferences.getInstance()).get(key), value);
      },
    );
  }
  test('account-specific selection survives owner recreation', () async {
    SharedPreferences.setMockInitialValues({});
    final first = HomeSeasonCubit(repository, 'a');
    await first.load();
    expect(await first.apply(HomeSeason.winter), isTrue);
    await first.close();
    final restored = HomeSeasonCubit(repository, 'a');
    final other = HomeSeasonCubit(repository, 'b');
    await restored.load();
    await other.load();
    expect(restored.state.season, HomeSeason.winter);
    expect(other.state.season, HomeSeason.summer);
    await restored.close();
    await other.close();
  });
  test(
    'loading is shared and an early Apply cannot race restoration',
    () async {
      final repo = SeasonFake()..pendingRead = Completer<HomeSeason>();
      final cubit = HomeSeasonCubit(repo, 'a');
      final first = cubit.load();
      final second = cubit.load();
      expect(repo.reads, 1);
      expect(await cubit.apply(HomeSeason.spring), isFalse);
      repo.pendingRead!.complete(HomeSeason.winter);
      await Future.wait([first, second]);
      expect(cubit.state.season, HomeSeason.winter);
      expect(repo.writes, isEmpty);
      await cubit.close();
    },
  );
  test(
    'duplicate, failure, retry and unchanged writes are deterministic',
    () async {
      final repo = SeasonFake();
      final cubit = HomeSeasonCubit(repo, 'a');
      await cubit.load();
      expect(await cubit.apply(HomeSeason.summer), isTrue);
      expect(repo.writes, isEmpty);
      repo.pendingSave = Completer<void>();
      final saving = cubit.apply(HomeSeason.spring);
      expect(cubit.state.saving, isTrue);
      expect(await cubit.apply(HomeSeason.winter), isFalse);
      repo.pendingSave!.completeError(StateError('storage unavailable'));
      expect(await saving, isFalse);
      expect(cubit.state.season, HomeSeason.summer);
      expect(cubit.state.saving, isFalse);
      repo.pendingSave = null;
      expect(await cubit.apply(HomeSeason.spring), isTrue);
      expect(repo.writes, [HomeSeason.spring, HomeSeason.spring]);
      await cubit.close();
    },
  );
  test(
    'read failure is safe and closed accounts ignore late completion',
    () async {
      final repo = SeasonFake()..failRead = true;
      final cubit = HomeSeasonCubit(repo, 'a');
      await cubit.load();
      expect(cubit.state.ready, isTrue);
      expect(cubit.state.season, HomeSeason.summer);
      repo.pendingSave = Completer<void>();
      final saving = cubit.apply(HomeSeason.autumn);
      await cubit.close();
      repo.pendingSave!.complete();
      expect(await saving, isFalse);
    },
  );
}

class SeasonFake implements HomeSeasonRepository {
  HomeSeason saved = HomeSeason.summer;
  int reads = 0;
  bool failRead = false;
  final writes = <HomeSeason>[];
  Completer<HomeSeason>? pendingRead;
  Completer<void>? pendingSave;
  @override
  Future<HomeSeason> read(String accountId) async {
    reads++;
    if (failRead) throw StateError('read failed');
    return pendingRead == null ? saved : pendingRead!.future;
  }

  @override
  Future<void> save(String accountId, HomeSeason season) async {
    writes.add(season);
    await pendingSave?.future;
    saved = season;
  }
}
