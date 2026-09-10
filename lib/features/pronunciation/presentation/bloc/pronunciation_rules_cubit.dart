import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_rule.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';

enum PronunciationRulesStatus { initial, loading, ready, failure }

final class PronunciationRulesState {
  const PronunciationRulesState({
    required this.status,
    required this.selectedCategory,
    required this.rules,
    this.error,
  });

  const PronunciationRulesState.initial()
    : status = PronunciationRulesStatus.initial,
      selectedCategory = null,
      rules = const <PronunciationRule>[],
      error = null;

  final PronunciationRulesStatus status;
  final PronunciationRuleCategoryValue? selectedCategory;
  final List<PronunciationRule> rules;
  final AppFailure? error;

  bool get isError => status == PronunciationRulesStatus.failure;
}

final class PronunciationRulesCubit extends Cubit<PronunciationRulesState> {
  PronunciationRulesCubit({required PronunciationLearningRepository repository})
    : _repository = repository,
      super(const PronunciationRulesState.initial());

  final PronunciationLearningRepository _repository;
  int _requestGeneration = 0;

  Future<void> load({PronunciationRuleCategoryValue? category}) async {
    final selectedCategory = _knownCategoryOrNull(category);
    final requestGeneration = ++_requestGeneration;
    emit(
      PronunciationRulesState(
        status: PronunciationRulesStatus.loading,
        selectedCategory: selectedCategory,
        rules: state.rules,
      ),
    );

    final result = await _repository.getRules(category: selectedCategory);
    if (isClosed || requestGeneration != _requestGeneration) {
      return;
    }

    emit(
      result.fold(
        onSuccess: (rules) => PronunciationRulesState(
          status: PronunciationRulesStatus.ready,
          selectedCategory: selectedCategory,
          rules: _orderedByBackendIndex(rules),
        ),
        onFailure: (error) => PronunciationRulesState(
          status: PronunciationRulesStatus.failure,
          selectedCategory: selectedCategory,
          rules: state.rules,
          error: error,
        ),
      ),
    );
  }

  Future<void> selectCategory(PronunciationRuleCategoryValue? category) {
    return load(category: category);
  }

  Future<void> retry() {
    return load(category: state.selectedCategory);
  }
}

PronunciationRuleCategoryValue? _knownCategoryOrNull(
  PronunciationRuleCategoryValue? category,
) {
  return category?.backendValue == null ? null : category;
}

List<PronunciationRule> _orderedByBackendIndex(List<PronunciationRule> rules) {
  final indexedRules = <({int index, PronunciationRule rule})>[
    for (var index = 0; index < rules.length; index += 1)
      (index: index, rule: rules[index]),
  ];
  indexedRules.sort((left, right) {
    final leftOrder = left.rule.orderIndex;
    final rightOrder = right.rule.orderIndex;
    if (leftOrder != null && rightOrder != null) {
      final orderComparison = leftOrder.compareTo(rightOrder);
      if (orderComparison != 0) {
        return orderComparison;
      }
      return left.index.compareTo(right.index);
    }
    if (leftOrder != null) {
      return -1;
    }
    if (rightOrder != null) {
      return 1;
    }
    return left.index.compareTo(right.index);
  });
  return <PronunciationRule>[
    for (final indexedRule in indexedRules) indexedRule.rule,
  ];
}
