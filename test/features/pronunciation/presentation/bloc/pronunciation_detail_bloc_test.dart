import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_failure_details.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_detail_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_detail_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_detail_state.dart';

class MockPronunciationAttemptRepository extends Mock
    implements PronunciationAttemptRepository {}

void main() {
  late MockPronunciationAttemptRepository repository;

  setUp(() {
    repository = MockPronunciationAttemptRepository();
    when(
      () => repository.getAttempt('attempt-1'),
    ).thenAnswer((_) async => Result.success(attemptDetail('attempt-1')));
  });

  blocTest<PronunciationDetailBloc, PronunciationDetailState>(
    'loads attempt detail',
    build: () => PronunciationDetailBloc(repository: repository),
    act: (bloc) => bloc.add(const PronunciationDetailRequested('attempt-1')),
    expect: () => <Matcher>[
      isA<PronunciationDetailLoading>(),
      isA<PronunciationDetailLoaded>().having(
        (state) => state.detail.attemptId,
        'attemptId',
        'attempt-1',
      ),
    ],
  );

  blocTest<PronunciationDetailBloc, PronunciationDetailState>(
    'maps ATTEMPT_NOT_FOUND to not found state',
    build: () {
      when(() => repository.getAttempt('missing')).thenAnswer(
        (_) async => const Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Assessment attempt was not found.',
            cause: PronunciationFailureDetails(
              code: 'ATTEMPT_NOT_FOUND',
              message: 'Assessment attempt was not found.',
            ),
          ),
        ),
      );
      return PronunciationDetailBloc(repository: repository);
    },
    act: (bloc) => bloc.add(const PronunciationDetailRequested('missing')),
    expect: () => <Matcher>[
      isA<PronunciationDetailLoading>(),
      isA<PronunciationDetailNotFound>(),
    ],
  );

  blocTest<PronunciationDetailBloc, PronunciationDetailState>(
    'emits failure for non not-found errors',
    build: () {
      when(() => repository.getAttempt('attempt-1')).thenAnswer(
        (_) async => const Result.failure(
          AppFailure(
            code: AppErrorCode.server,
            message: 'The server could not complete the request',
          ),
        ),
      );
      return PronunciationDetailBloc(repository: repository);
    },
    act: (bloc) => bloc.add(const PronunciationDetailRequested('attempt-1')),
    expect: () => <Matcher>[
      isA<PronunciationDetailLoading>(),
      isA<PronunciationDetailFailure>(),
    ],
  );
}

PronunciationAttemptDetail attemptDetail(String attemptId) {
  return PronunciationAttemptDetail(
    attemptId: attemptId,
    targetText: 'Hello',
    status: PronunciationAttemptStatus.completed,
    createdAt: DateTime.utc(2026),
  );
}
