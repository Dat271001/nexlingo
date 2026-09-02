import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_library_cubit.dart';

void main() {
  test('loads phonemes and keeps unknown type usable', () async {
    final repository = FakePronunciationLearningRepository(
      phonemes: <IpaPhoneme>[
        IpaPhoneme(
          id: 1,
          symbol: '/i:/',
          type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
          name: const BackendLocalizedText(vi: 'Nguyen am don'),
          isCommonVietnameseError: false,
        ),
        IpaPhoneme(
          id: 2,
          symbol: '/future/',
          type: IpaPhonemeTypeValue.fromRaw('FUTURE_TYPE'),
          name: const BackendLocalizedText(vi: 'Am moi'),
          isCommonVietnameseError: false,
        ),
      ],
    );
    final cubit = IpaLibraryCubit(repository: repository);

    await cubit.load();

    expect(cubit.state.status, IpaLibraryStatus.ready);
    expect(cubit.state.phonemes, hasLength(2));
    expect(cubit.state.phonemes.last.type.rawValue, 'FUTURE_TYPE');
  });

  test('selecting a backend filter requests the matching type only', () async {
    final repository = FakePronunciationLearningRepository();
    final cubit = IpaLibraryCubit(repository: repository);

    await cubit.selectType(IpaPhonemeTypeValue.fromRaw('CONSONANT'));

    expect(repository.lastType?.backendValue, 'CONSONANT');
    expect(repository.lastIsCommonError, isNull);
  });

  test('common-error filter requests common backend phonemes only', () async {
    final repository = FakePronunciationLearningRepository();
    final cubit = IpaLibraryCubit(repository: repository);

    await cubit.toggleCommonErrorsOnly();

    expect(repository.lastType, isNull);
    expect(repository.lastIsCommonError, true);
  });

  test('load exposes a recoverable failure state', () async {
    final repository = FakePronunciationLearningRepository(
      failure: const AppFailure(
        code: AppErrorCode.networkUnavailable,
        message: 'Offline',
      ),
    );
    final cubit = IpaLibraryCubit(repository: repository);

    await cubit.load();

    expect(cubit.state.status, IpaLibraryStatus.failure);
    expect(cubit.state.failure?.message, 'Offline');
  });
}

final class FakePronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  FakePronunciationLearningRepository({
    this.phonemes = const <IpaPhoneme>[],
    this.failure,
  });

  final List<IpaPhoneme> phonemes;
  final AppFailure? failure;
  IpaPhonemeTypeValue? lastType;
  bool? lastIsCommonError;

  @override
  Future<Result<List<IpaPhoneme>>> getPhonemes({
    IpaPhonemeTypeValue? type,
    bool? isCommonError,
  }) async {
    lastType = type;
    lastIsCommonError = isCommonError;
    final failure = this.failure;
    if (failure != null) {
      return Result.failure(failure);
    }
    return Result.success(phonemes);
  }
}
