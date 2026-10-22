import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/speaking/domain/entities/custom_scenario.dart';
import 'package:nexlingo/features/speaking/presentation/bloc/custom_scenario_cubit.dart';
import '../custom_scenario_fakes.dart';

const _offline = AppFailure(
  code: AppErrorCode.networkUnavailable,
  message: 'Offline',
);

void main() {
  test(
    'pagination deduplicates IDs and failed refresh preserves content',
    () async {
      final repo = CustomScenarioFakeRepository();
      const second = CustomScenario(id: 132, draft: scenarioDraft);
      repo.pages[0] = const Result.success(
        CustomScenarioPage(
          items: [customScenario],
          currentPage: 0,
          pageSize: 1,
          totalPages: 2,
          totalElements: 2,
        ),
      );
      repo.pages[1] = const Result.success(
        CustomScenarioPage(
          items: [customScenario, second],
          currentPage: 1,
          pageSize: 1,
          totalPages: 2,
          totalElements: 2,
        ),
      );
      final cubit = CustomScenarioCubit(repo);
      await cubit.load();
      await cubit.load(more: true);
      expect(cubit.state.items.map((s) => s.id), [131, 132]);
      expect(cubit.state.hasMore, false);
      await cubit.load(more: true);
      expect(repo.requests, [0, 1]);
      repo.pages[0] = const Result.failure(_offline);
      await cubit.load();
      expect(cubit.state.items.map((s) => s.id), [131, 132]);
      expect(cubit.state.failure, _offline);
      await cubit.close();
      expect(repo.cancellations, 1);
    },
  );

  test(
    'suggest is explicit, deduplicated and never saves automatically',
    () async {
      final repo = CustomScenarioFakeRepository()..suggestPending = Completer();
      final cubit = ScenarioEditorCubit(repo);
      expect(repo.suggestions, isEmpty);
      final pending = cubit.suggest('Ordering dinner', scenarioDraft);
      expect(cubit.state.suggesting, true);
      await cubit.suggest('Ordering dinner', scenarioDraft);
      expect(repo.suggestions, hasLength(1));
      repo.suggestPending!.complete(repo.suggestionResult);
      await pending;
      expect(cubit.state.suggestion?.suggestion, scenarioDraft);
      expect(cubit.state.busy, false);
      expect(repo.saves, isEmpty);
      expect(repo.usageReads, 0);
      cubit.clearSuggestion();
      expect(cubit.state.suggestion, isNull);
      await cubit.close();
    },
  );

  test(
    'saving is exclusive; a failed save preserves suggested draft',
    () async {
      final repo = CustomScenarioFakeRepository()..savePending = Completer();
      final cubit = ScenarioEditorCubit(repo);
      await cubit.suggest('Dinner', scenarioDraft);
      final pending = cubit.save(scenarioDraft, id: 131);
      expect(cubit.state.saving, true);
      await cubit.save(scenarioDraft, id: 131);
      await cubit.delete(131);
      expect(repo.saves, hasLength(1));
      expect(repo.deletions, isEmpty);
      repo.savePending!.complete(const Result.failure(_offline));
      expect(await pending, isNull);
      expect(cubit.state.suggestion?.suggestion, scenarioDraft);
      expect(cubit.state.failure, _offline);
      expect(cubit.state.busy, false);
      await cubit.close();
    },
  );

  test('server quota errors surface without a usage preflight', () async {
    final repo = CustomScenarioFakeRepository();
    final cubit = ScenarioEditorCubit(repo);
    repo.suggestionResult = const Result.failure(_offline);
    await cubit.suggest('Dinner', scenarioDraft);
    expect(repo.suggestions, hasLength(1));
    expect(repo.usageReads, 0);
    expect(cubit.state.failure, _offline);
    await cubit.close();
  });

  test(
    'closed editor ignores late suggestion and never starts a save',
    () async {
      final repo = CustomScenarioFakeRepository()..suggestPending = Completer();
      final cubit = ScenarioEditorCubit(repo);
      final pending = cubit.suggest('Dinner', scenarioDraft);
      await cubit.close();
      final last = cubit.state;
      repo.suggestPending!.complete(repo.suggestionResult);
      await pending;
      expect(cubit.state, same(last));
      expect(repo.saves, isEmpty);
      expect(repo.cancellations, 1);
    },
  );
}
