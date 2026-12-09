import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_example_word.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/use_cases/resolve_assigned_example.dart';

class _Repository extends Fake implements PronunciationLearningRepository {
  final calls = <int>[];
  IpaPhoneme phoneme(int id) => IpaPhoneme(
    id: id,
    symbol: '/i:/',
    type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
    name: const BackendLocalizedText(en: 'Long ee'),
  );
  @override
  Future<Result<List<IpaPhoneme>>> getPhonemes({
    IpaPhonemeTypeValue? type,
    bool? isCommonError,
  }) async => Result.success([phoneme(1), phoneme(2)]);
  @override
  Future<Result<IpaPhonemeDetail>> getPhonemeDetail(int id) async {
    calls.add(id);
    return Result.success(
      IpaPhonemeDetail(
        phoneme: phoneme(id),
        examples: [IpaExampleWord(id: id == 1 ? 8 : 81)],
      ),
    );
  }
}

void main() {
  test(
    'assignment example 81 resolves parent phoneme 2, not phoneme 81',
    () async {
      final repo = _Repository();
      final result = await ResolveAssignedExample(repo)(
        81,
        isCurrent: () => true,
      );
      expect(result.dataOrNull, 2);
      expect(repo.calls, [1, 2]);
    },
  );
  test('leaving entry stops lookup without starting a practice', () async {
    final repo = _Repository();
    expect(
      (await ResolveAssignedExample(repo)(
        81,
        isCurrent: () => false,
      )).isFailure,
      isTrue,
    );
    expect(repo.calls, isEmpty);
  });
  test('unknown assigned example is not treated as a phoneme', () async {
    final repo = _Repository();
    expect(
      (await ResolveAssignedExample(repo)(
        999,
        isCurrent: () => true,
      )).isFailure,
      isTrue,
    );
  });
}
