import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_mastery.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_home_cubit.dart';

void main() {
  late MockPronunciationLearningRepository repository;

  setUp(() {
    repository = MockPronunciationLearningRepository();
  });

  blocTest<PronunciationHomeCubit, PronunciationHomeState>(
    'load exposes backend mastery after loading',
    build: () {
      when(() => repository.getMastery()).thenAnswer(
        (_) async => const Result.success(
          IpaMasterySummary(phonemes: <IpaPhonemeMastery>[]),
        ),
      );
      return PronunciationHomeCubit(repository: repository);
    },
    act: (cubit) => cubit.load(),
    expect: () => <Matcher>[
      isA<PronunciationHomeState>().having(
        (state) => state.status,
        'status',
        PronunciationHomeStatus.loading,
      ),
      isA<PronunciationHomeState>()
          .having(
            (state) => state.status,
            'status',
            PronunciationHomeStatus.ready,
          )
          .having(
            (state) => state.mastery,
            'mastery',
            isA<IpaMasterySummary>(),
          ),
    ],
  );

  blocTest<PronunciationHomeCubit, PronunciationHomeState>(
    'retryMastery exposes a recoverable mastery failure',
    build: () {
      when(() => repository.getMastery()).thenAnswer(
        (_) async => const Result.failure(
          AppFailure(code: AppErrorCode.networkUnavailable, message: 'Offline'),
        ),
      );
      return PronunciationHomeCubit(repository: repository);
    },
    act: (cubit) => cubit.retryMastery(),
    expect: () => <Matcher>[
      isA<PronunciationHomeState>().having(
        (state) => state.status,
        'status',
        PronunciationHomeStatus.loading,
      ),
      isA<PronunciationHomeState>()
          .having(
            (state) => state.status,
            'status',
            PronunciationHomeStatus.ready,
          )
          .having(
            (state) => state.masteryFailure?.message,
            'failure message',
            'Offline',
          ),
    ],
  );
}

final class MockPronunciationLearningRepository extends Mock
    implements PronunciationLearningRepository {}
