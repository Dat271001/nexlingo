import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_history_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_history_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_history_state.dart';

class MockPronunciationAttemptRepository extends Mock
    implements PronunciationAttemptRepository {}

void main() {
  late MockPronunciationAttemptRepository repository;

  setUpAll(() {
    registerFallbackValue(const PronunciationAttemptQuery());
  });

  setUp(() {
    repository = MockPronunciationAttemptRepository();
    when(() => repository.listAttempts(any())).thenAnswer(
      (_) async => Result.success(pageWithOneItem(page: 1, totalPages: 1)),
    );
  });

  blocTest<PronunciationHistoryBloc, PronunciationHistoryState>(
    'loads first page and emits loaded state',
    build: () => PronunciationHistoryBloc(repository: repository),
    act: (bloc) => bloc.add(const PronunciationHistoryRequested()),
    expect: () => <Matcher>[
      isA<PronunciationHistoryLoading>(),
      isA<PronunciationHistoryLoaded>().having(
        (state) => state.page.page,
        'page',
        1,
      ),
    ],
  );

  blocTest<PronunciationHistoryBloc, PronunciationHistoryState>(
    'emits empty state for empty first page',
    build: () {
      when(() => repository.listAttempts(any())).thenAnswer(
        (_) async => const Result.success(
          PronunciationAttemptPage(
            items: <PronunciationAttemptSummary>[],
            page: 1,
            pageSize: 20,
            totalItems: 0,
            totalPages: 0,
          ),
        ),
      );
      return PronunciationHistoryBloc(repository: repository);
    },
    act: (bloc) => bloc.add(const PronunciationHistoryRequested()),
    expect: () => <Matcher>[
      isA<PronunciationHistoryLoading>(),
      isA<PronunciationHistoryEmpty>(),
    ],
  );

  blocTest<PronunciationHistoryBloc, PronunciationHistoryState>(
    'requests next page after loaded page',
    build: () {
      when(() => repository.listAttempts(any())).thenAnswer(
        (_) async => Result.success(pageWithOneItem(page: 1, totalPages: 2)),
      );
      return PronunciationHistoryBloc(repository: repository);
    },
    act: (bloc) async {
      bloc.add(const PronunciationHistoryRequested());
      await Future<void>.delayed(Duration.zero);
      when(() => repository.listAttempts(any())).thenAnswer(
        (_) async => Result.success(pageWithOneItem(page: 2, totalPages: 2)),
      );
      bloc.add(const PronunciationHistoryNextPageRequested());
    },
    verify: (_) {
      verify(
        () => repository.listAttempts(
          any(
            that: isA<PronunciationAttemptQuery>().having(
              (query) => query.page,
              'page',
              2,
            ),
          ),
        ),
      ).called(1);
    },
  );

  blocTest<PronunciationHistoryBloc, PronunciationHistoryState>(
    'refresh loads first page again',
    build: () {
      when(() => repository.listAttempts(any())).thenAnswer(
        (_) async => Result.success(pageWithOneItem(page: 1, totalPages: 1)),
      );
      return PronunciationHistoryBloc(repository: repository);
    },
    act: (bloc) => bloc.add(const PronunciationHistoryRefreshed()),
    expect: () => <Matcher>[
      isA<PronunciationHistoryLoading>(),
      isA<PronunciationHistoryLoaded>(),
    ],
  );

  blocTest<PronunciationHistoryBloc, PronunciationHistoryState>(
    'emits failure for invalid pagination response',
    build: () {
      when(() => repository.listAttempts(any())).thenAnswer(
        (_) async => const Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Pagination parameters are invalid.',
          ),
        ),
      );
      return PronunciationHistoryBloc(repository: repository);
    },
    act: (bloc) => bloc.add(const PronunciationHistoryRequested()),
    expect: () => <Matcher>[
      isA<PronunciationHistoryLoading>(),
      isA<PronunciationHistoryFailure>(),
    ],
  );
}

PronunciationAttemptPage pageWithOneItem({
  required int page,
  required int totalPages,
}) {
  return PronunciationAttemptPage(
    items: <PronunciationAttemptSummary>[
      PronunciationAttemptSummary(
        attemptId: 'attempt-$page',
        targetText: 'Hello',
        status: PronunciationAttemptStatus.completed,
        createdAt: DateTime.utc(2026),
      ),
    ],
    page: page,
    pageSize: 20,
    totalItems: totalPages,
    totalPages: totalPages,
  );
}
