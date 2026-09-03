import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_rule.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_rule_detail_cubit.dart';

void main() {
  test('invalid rule ID makes no repository call', () async {
    final repository = FakePronunciationLearningRepository();
    final cubit = PronunciationRuleDetailCubit(repository: repository);

    await cubit.load(-1);

    expect(cubit.state.status, PronunciationRuleDetailStatus.invalidRoute);
    expect(repository.detailCalls, isEmpty);
  });

  test('detail load calls repository and exposes backend markdown', () async {
    final repository = FakePronunciationLearningRepository(
      detail: ruleDetail(contentMarkdown: '# Backend heading'),
    );
    final cubit = PronunciationRuleDetailCubit(repository: repository);

    await cubit.load(12);

    expect(repository.detailCalls, <int>[12]);
    expect(cubit.state.status, PronunciationRuleDetailStatus.ready);
    expect(cubit.state.detail?.contentMarkdown, '# Backend heading');
  });

  test('unknown detail category preserves raw value', () async {
    final repository = FakePronunciationLearningRepository(
      detail: ruleDetail(
        category: PronunciationRuleCategoryValue.fromRaw('FUTURE_CATEGORY'),
      ),
    );
    final cubit = PronunciationRuleDetailCubit(repository: repository);

    await cubit.load(12);

    expect(cubit.state.detail?.category.backendValue, isNull);
    expect(cubit.state.detail?.category.rawValue, 'FUTURE_CATEGORY');
  });

  test('detail load exposes a recoverable error state', () async {
    final repository = FakePronunciationLearningRepository(
      error: const AppFailure(
        code: AppErrorCode.server,
        message: 'Rule unavailable',
      ),
    );
    final cubit = PronunciationRuleDetailCubit(repository: repository);

    await cubit.load(12);

    expect(cubit.state.status, PronunciationRuleDetailStatus.failure);
    expect(cubit.state.error?.message, 'Rule unavailable');
  });
}

final class FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  FakePronunciationLearningRepository({
    PronunciationRuleDetail? detail,
    this.error,
  }) : detail = detail ?? ruleDetail();

  final PronunciationRuleDetail detail;
  final AppFailure? error;
  final List<int> detailCalls = <int>[];

  @override
  Future<Result<PronunciationRuleDetail>> getRuleDetail(int id) async {
    detailCalls.add(id);
    final error = this.error;
    if (error != null) {
      return Result<PronunciationRuleDetail>.failure(error);
    }
    return Result<PronunciationRuleDetail>.success(detail);
  }
}

PronunciationRuleDetail ruleDetail({
  PronunciationRuleCategoryValue? category,
  String? contentMarkdown,
}) {
  return PronunciationRuleDetail(
    id: 12,
    category: category ?? PronunciationRuleCategoryValue.fromRaw('WORD_STRESS'),
    title: const BackendLocalizedText(en: 'Word stress'),
    summary: const BackendLocalizedText(en: 'Backend summary'),
    contentMarkdown: contentMarkdown,
  );
}
