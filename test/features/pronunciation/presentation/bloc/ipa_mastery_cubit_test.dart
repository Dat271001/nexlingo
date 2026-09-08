import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_mastery.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_mastery_cubit.dart';

void main() {
  late MockPronunciationLearningRepository repository;

  setUp(() {
    repository = MockPronunciationLearningRepository();
  });

  blocTest<IpaMasteryCubit, IpaMasteryState>(
    'load exposes backend mastery summary after loading',
    build: () {
      when(
        () => repository.getMastery(),
      ).thenAnswer((_) async => Result<IpaMasterySummary>.success(_summary()));
      return IpaMasteryCubit(repository: repository);
    },
    act: (cubit) => cubit.load(),
    expect: () => <Matcher>[
      isA<IpaMasteryState>().having(
        (state) => state.status,
        'status',
        IpaMasteryStatus.loading,
      ),
      isA<IpaMasteryState>()
          .having((state) => state.status, 'status', IpaMasteryStatus.ready)
          .having((state) => state.mastery?.totalPhonemes, 'total phonemes', 12)
          .having(
            (state) => state.mastery?.overallMasteryPercent,
            'overall percent',
            42.5,
          ),
    ],
    verify: (_) => verify(() => repository.getMastery()).called(1),
  );

  blocTest<IpaMasteryCubit, IpaMasteryState>(
    'unknown mastery status keeps raw diagnostics in state',
    build: () {
      when(() => repository.getMastery()).thenAnswer(
        (_) async => Result<IpaMasterySummary>.success(
          _summary(
            phonemes: <IpaPhonemeMastery>[
              IpaPhonemeMastery(
                id: 9,
                symbol: '/x/',
                status: IpaMasteryStatusValue.fromRaw('EXPERIMENTAL'),
              ),
            ],
          ),
        ),
      );
      return IpaMasteryCubit(repository: repository);
    },
    act: (cubit) => cubit.load(),
    expect: () => <Matcher>[
      isA<IpaMasteryState>().having(
        (state) => state.status,
        'status',
        IpaMasteryStatus.loading,
      ),
      isA<IpaMasteryState>()
          .having((state) => state.status, 'status', IpaMasteryStatus.ready)
          .having(
            (state) => state.mastery?.phonemes.single.status.backendValue,
            'known backend value',
            isNull,
          )
          .having(
            (state) => state.mastery?.phonemes.single.status.rawValue,
            'raw diagnostics',
            'EXPERIMENTAL',
          ),
    ],
  );

  blocTest<IpaMasteryCubit, IpaMasteryState>(
    'retry reloads after a failure',
    build: () {
      when(() => repository.getMastery()).thenAnswer(
        (_) async => const Result<IpaMasterySummary>.failure(
          AppFailure(code: AppErrorCode.networkUnavailable, message: 'Offline'),
        ),
      );
      return IpaMasteryCubit(repository: repository);
    },
    act: (cubit) => cubit.retry(),
    expect: () => <Matcher>[
      isA<IpaMasteryState>().having(
        (state) => state.status,
        'status',
        IpaMasteryStatus.loading,
      ),
      isA<IpaMasteryState>()
          .having((state) => state.status, 'status', IpaMasteryStatus.failure)
          .having(
            (state) => state.failure?.message,
            'failure message',
            'Offline',
          ),
    ],
  );
}

IpaMasterySummary _summary({List<IpaPhonemeMastery>? phonemes}) {
  return IpaMasterySummary(
    totalPhonemes: 12,
    masteredCount: 3,
    learningCount: 4,
    needsPracticeCount: 2,
    unlearnedCount: 3,
    overallMasteryPercent: 42.5,
    phonemes: phonemes ?? const <IpaPhonemeMastery>[],
  );
}

final class MockPronunciationLearningRepository extends Mock
    implements PronunciationLearningRepository {}
