import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/features/pronunciation/data/api/pronunciation_assessment_api.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_detail_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_list_item_dto.dart';
import 'package:nexlingo/features/pronunciation/data/dto/attempt_list_response_dto.dart';
import 'package:nexlingo/features/pronunciation/data/repositories/pronunciation_attempt_repository_impl.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart';

class MockPronunciationAssessmentApi extends Mock
    implements PronunciationAssessmentApi {}

void main() {
  late MockPronunciationAssessmentApi api;
  late PronunciationAttemptRepositoryImpl repository;

  setUp(() {
    api = MockPronunciationAssessmentApi();
    repository = PronunciationAttemptRepositoryImpl(api);
  });

  test('maps query to verified Backend parameters', () async {
    when(
      () => api.listAttempts(
        page: any(named: 'page'),
        pageSize: any(named: 'pageSize'),
        status: any(named: 'status'),
        classification: any(named: 'classification'),
        exerciseId: any(named: 'exerciseId'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        sortBy: any(named: 'sortBy'),
        sortDirection: any(named: 'sortDirection'),
      ),
    ).thenAnswer(
      (_) async => const AttemptListResponseDto(
        items: <AttemptListItemDto>[],
        page: 1,
        pageSize: 20,
        totalItems: 0,
        totalPages: 0,
      ),
    );

    await repository.listAttempts(
      const PronunciationAttemptQuery(
        page: 1,
        pageSize: 20,
        classification: PronunciationClassification.correct,
        sortBy: AttemptSortBy.createdAt,
        sortDirection: SortDirection.desc,
      ),
    );

    verify(
      () => api.listAttempts(
        page: 1,
        pageSize: 20,
        status: null,
        classification: 'CORRECT',
        exerciseId: null,
        dateFrom: null,
        dateTo: null,
        sortBy: 'createdAt',
        sortDirection: 'desc',
      ),
    ).called(1);
  });

  test('rejects unsupported page size before network call', () async {
    final result = await repository.listAttempts(
      const PronunciationAttemptQuery(page: 1, pageSize: 101),
    );

    expect(result.isFailure, isTrue);
    verifyNever(
      () => api.listAttempts(
        page: any(named: 'page'),
        pageSize: any(named: 'pageSize'),
        status: any(named: 'status'),
        classification: any(named: 'classification'),
        exerciseId: any(named: 'exerciseId'),
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        sortBy: any(named: 'sortBy'),
        sortDirection: any(named: 'sortDirection'),
      ),
    );
  });

  test('maps attempt detail response', () async {
    when(() => api.getAttempt('attempt-1')).thenAnswer(
      (_) async => const AttemptDetailResponseDto(
        attemptId: 'attempt-1',
        targetText: 'Hello',
        status: 'COMPLETED',
        createdAt: '2026-07-15T13:32:09Z',
      ),
    );

    final result = await repository.getAttempt('attempt-1');

    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull?.attemptId, 'attempt-1');
    verify(() => api.getAttempt('attempt-1')).called(1);
  });
}
