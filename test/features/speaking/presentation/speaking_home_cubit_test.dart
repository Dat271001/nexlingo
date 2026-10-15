import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_feedback.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/speaking_home_cubit.dart';
import '../speaking_fakes.dart';

class _SearchRepository extends SpeakingFakeRepository {
  final searches = <(int, String?)>[];
  final pending = <String?, Completer<Result<SpeakingScenarioPage>>>{};
  @override
  Future<Result<SpeakingScenarioPage>> scenarios({
    int page = 0,
    String? title,
  }) {
    searches.add((page, title));
    return (pending[title] ??= Completer()).future;
  }
}

void main() {
  test(
    'search routes title to backend and stale results cannot overwrite latest query',
    () async {
      final repo = _SearchRepository();
      final cubit = SpeakingHomeCubit(repo);
      final old = cubit.search('hotel');
      final latest = cubit.search('  restaurant  ');
      repo.pending['restaurant']!.complete(
        const Result.success(
          SpeakingScenarioPage(
            items: [SpeakingScenario(id: 2, titleEn: 'Restaurant')],
            page: 0,
            totalPages: 1,
          ),
        ),
      );
      await latest;
      repo.pending['hotel']!.complete(
        const Result.success(
          SpeakingScenarioPage(
            items: [SpeakingScenario(id: 1, titleEn: 'Hotel')],
            page: 0,
            totalPages: 1,
          ),
        ),
      );
      await old;
      expect(repo.searches, [(0, 'hotel'), (0, 'restaurant')]);
      expect(cubit.state.items.single.id, 2);
      expect(cubit.state.loading, false);
      expect(repo.starts, isEmpty);
      await cubit.close();
    },
  );
}
