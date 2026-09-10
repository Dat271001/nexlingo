import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_rule.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_rules_cubit.dart';

void main() {
  test('load calls repository with optional category backend value', () async {
    final repository = FakePronunciationLearningRepository(
      rules: <PronunciationRule>[rule(id: 1)],
    );
    final cubit = PronunciationRulesCubit(repository: repository);
    final category = PronunciationRuleCategoryValue.fromRaw('WORD_STRESS');

    await cubit.load(category: category);

    expect(repository.categoryCalls, <PronunciationRuleCategoryValue?>[
      category,
    ]);
    expect(repository.categoryCalls.single?.backendValue, 'WORD_STRESS');
    expect(cubit.state.status, PronunciationRulesStatus.ready);
    expect(cubit.state.rules.single.id, 1);
  });

  test(
    'unknown backend category preserves raw value in loaded rules',
    () async {
      final repository = FakePronunciationLearningRepository(
        rules: <PronunciationRule>[
          rule(
            id: 2,
            category: PronunciationRuleCategoryValue.fromRaw('FUTURE_CATEGORY'),
          ),
        ],
      );
      final cubit = PronunciationRulesCubit(repository: repository);

      await cubit.load();

      expect(cubit.state.status, PronunciationRulesStatus.ready);
      expect(cubit.state.rules.single.category.backendValue, isNull);
      expect(cubit.state.rules.single.category.rawValue, 'FUTURE_CATEGORY');
    },
  );

  test('list respects backend orderIndex when present', () async {
    final repository = FakePronunciationLearningRepository(
      rules: <PronunciationRule>[
        rule(id: 1, orderIndex: 20),
        rule(id: 2, orderIndex: 10),
        rule(id: 3),
      ],
    );
    final cubit = PronunciationRulesCubit(repository: repository);

    await cubit.load();

    expect(cubit.state.rules.map((rule) => rule.id), <int>[2, 1, 3]);
  });

  test('load exposes a recoverable error state', () async {
    final repository = FakePronunciationLearningRepository(
      error: const AppFailure(
        code: AppErrorCode.networkUnavailable,
        message: 'Offline',
      ),
    );
    final cubit = PronunciationRulesCubit(repository: repository);

    await cubit.load();

    expect(cubit.state.status, PronunciationRulesStatus.failure);
    expect(cubit.state.error?.message, 'Offline');
  });

  test('stale older loads do not overwrite newer category results', () async {
    final firstResult = Completer<Result<List<PronunciationRule>>>();
    final secondResult = Completer<Result<List<PronunciationRule>>>();
    final repository = FakePronunciationLearningRepository(
      queuedResults: <Future<Result<List<PronunciationRule>>>>[
        firstResult.future,
        secondResult.future,
      ],
    );
    final cubit = PronunciationRulesCubit(repository: repository);

    final firstLoad = cubit.selectCategory(
      PronunciationRuleCategoryValue.fromRaw('WORD_STRESS'),
    );
    final secondLoad = cubit.selectCategory(
      PronunciationRuleCategoryValue.fromRaw('INTONATION'),
    );

    secondResult.complete(Result.success(<PronunciationRule>[rule(id: 20)]));
    await secondLoad;
    expect(cubit.state.selectedCategory?.backendValue, 'INTONATION');
    expect(cubit.state.rules.single.id, 20);

    firstResult.complete(Result.success(<PronunciationRule>[rule(id: 10)]));
    await firstLoad;

    expect(cubit.state.selectedCategory?.backendValue, 'INTONATION');
    expect(cubit.state.rules.single.id, 20);
  });
}

final class FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  FakePronunciationLearningRepository({
    this.rules = const <PronunciationRule>[],
    this.error,
    List<Future<Result<List<PronunciationRule>>>>? queuedResults,
  }) : _queuedResults =
           queuedResults ?? <Future<Result<List<PronunciationRule>>>>[];

  final List<PronunciationRule> rules;
  final AppFailure? error;
  final List<Future<Result<List<PronunciationRule>>>> _queuedResults;
  final List<PronunciationRuleCategoryValue?> categoryCalls =
      <PronunciationRuleCategoryValue?>[];

  @override
  Future<Result<List<PronunciationRule>>> getRules({
    PronunciationRuleCategoryValue? category,
  }) async {
    categoryCalls.add(category);
    final error = this.error;
    if (error != null) {
      return Result<List<PronunciationRule>>.failure(error);
    }
    if (_queuedResults.isNotEmpty) {
      return _queuedResults.removeAt(0);
    }
    return Result<List<PronunciationRule>>.success(rules);
  }
}

PronunciationRule rule({
  required int id,
  PronunciationRuleCategoryValue? category,
  int? orderIndex,
}) {
  return PronunciationRule(
    id: id,
    category: category ?? PronunciationRuleCategoryValue.fromRaw('WORD_STRESS'),
    title: BackendLocalizedText(en: 'Rule $id'),
    summary: BackendLocalizedText(en: 'Summary $id'),
    orderIndex: orderIndex,
  );
}
