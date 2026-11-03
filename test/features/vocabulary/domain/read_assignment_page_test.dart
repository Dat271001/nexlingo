import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/assignment_deadline_range.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';
import 'package:nexlingo/features/vocabulary/domain/use_cases/read_assignment_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/round_read_cubit.dart';

import '../round_fixtures.dart';

WordAssignment assignment(String? status) => WordAssignment(
  id: 1,
  courseId: 10,
  title: 'Assignment',
  moduleType: 'READING',
  submissionStatus: status,
);

VocabPage<WordAssignment> pageOf(
  int page,
  List<String?> statuses, {
  int pages = 3,
}) => VocabPage(
  items: statuses.map(assignment).toList(),
  page: page,
  totalPages: pages,
  totalElements: 6,
);

class _Repository extends RoundFake {
  final requests = <(int, int)>[];
  final filters = <String>[];
  late Future<Result<VocabPage<WordAssignment>>> Function(int) read;
  @override
  Future<Result<VocabPage<WordAssignment>>> courseAssignments(
    int courseId, {
    int page = 0,
  }) {
    requests.add((courseId, page));
    return read(page);
  }

  @override
  Future<Result<VocabPage<WordAssignment>>> assignments({
    int page = 0,
    int size = 20,
    String status = 'ALL',
  }) async {
    filters.add(status);
    return Result.success(pageOf(page, [], pages: 1));
  }
}

void main() {
  WordAssignment dated(int day, {String? status, bool utc = false}) =>
      WordAssignment(
        id: day,
        courseId: 10,
        title: 'Day $day',
        moduleType: 'READING',
        deadlineAt: utc
            ? DateTime.utc(2026, 11, day, 23, 59)
            : DateTime(2026, 11, day, 23, 59),
        submissionStatus: status,
      );

  test(
    'deadline range includes both entire days and rejects missing dates',
    () {
      final range = AssignmentDeadlineRange(
        DateTime(2026, 11, 2),
        DateTime(2026, 11, 3),
      );
      expect(range.contains(DateTime(2026, 11, 2)), isTrue);
      expect(range.contains(DateTime(2026, 11, 3, 23, 59, 59, 999)), isTrue);
      expect(range.contains(DateTime(2026, 11, 1, 23, 59)), isFalse);
      expect(range.contains(DateTime(2026, 11, 4)), isFalse);
      expect(range.contains(null), isFalse);
      expect(range.contains(dated(3, utc: true).deadlineAt), isTrue);
      final sameDay = AssignmentDeadlineRange(
        DateTime(2026, 11, 2, 9),
        DateTime(2026, 11, 2, 10),
      );
      expect(sameDay.contains(DateTime(2026, 11, 2, 23)), isTrue);
      expect(
        () => AssignmentDeadlineRange(
          DateTime(2026, 11, 3),
          DateTime(2026, 11, 2),
        ),
        throwsArgumentError,
      );
    },
  );

  test(
    'date and status filters scan beyond unmatched pages and keep cursor',
    () async {
      final repo = _Repository()
        ..read = (page) async => Result.success(
          VocabPage(
            items: switch (page) {
              0 => [dated(1, status: 'GRADED'), assignment('GRADED')],
              1 => [dated(2), dated(3, status: 'GRADED')],
              _ => [dated(4, status: 'GRADED')],
            },
            page: page,
            totalPages: 3,
            totalElements: 5,
          ),
        );
      final range = AssignmentDeadlineRange(
        DateTime(2026, 11, 2),
        DateTime(2026, 11, 4),
      );
      final read = ReadAssignmentPage(repo);
      final first = (await read(
        page: 0,
        courseId: 10,
        filter: AssignmentStatusFilter.graded,
        deadlineRange: range,
      )).dataOrNull!;
      expect(first.items.map((e) => e.id), [3]);
      expect(first.page, 1);
      expect(first.hasMore, isTrue);
      final next = (await read(
        page: first.page + 1,
        courseId: 10,
        filter: AssignmentStatusFilter.graded,
        deadlineRange: range,
      )).dataOrNull!;
      expect(next.items.map((e) => e.id), [4]);
      expect(next.hasMore, isFalse);
      expect(repo.requests, [(10, 0), (10, 1), (10, 2)]);
    },
  );

  test(
    'All with dates scans to exhaustion instead of declaring a page empty',
    () async {
      final repo = _Repository()
        ..read = (page) async => Result.success(pageOf(page, [null]));
      final read = ReadAssignmentPage(repo);
      final result = (await read(
        page: 0,
        courseId: 10,
        filter: AssignmentStatusFilter.all,
        deadlineRange: AssignmentDeadlineRange(
          DateTime(2026, 11, 2),
          DateTime(2026, 11, 2),
        ),
      )).dataOrNull!;
      expect(result.items, isEmpty);
      expect(result.hasMore, isFalse);
      expect(repo.requests, [(10, 0), (10, 1), (10, 2)]);
      repo.requests.clear();
      final cleared = (await read(
        page: 0,
        courseId: 10,
        filter: AssignmentStatusFilter.all,
      )).dataOrNull!;
      expect(cleared.items, hasLength(1));
      expect(repo.requests, [(10, 0)]);
    },
  );

  test('clearing dates ignores a pending filtered response', () async {
    final delayed = Completer<Result<VocabPage<WordAssignment>>>();
    var calls = 0;
    final repo = _Repository()
      ..read = (_) async => ++calls == 1
          ? delayed.future
          : Result.success(pageOf(0, [null], pages: 1));
    AssignmentDeadlineRange? range = AssignmentDeadlineRange(
      DateTime(2026, 11, 2),
      DateTime(2026, 11, 2),
    );
    final cubit = RoundPageCubit<WordAssignment>(
      (page) => ReadAssignmentPage(repo)(
        page: page,
        courseId: 10,
        filter: AssignmentStatusFilter.all,
        deadlineRange: range,
      ),
    );
    final pending = cubit.load();
    range = null;
    await cubit.reset();
    delayed.complete(Result.success(pageOf(0, [], pages: 1)));
    await pending;
    expect(cubit.state.items, hasLength(1));
    await cubit.close();
  });

  test(
    'status groups match backend, including late submissions and unknown types',
    () {
      for (final (status, expected) in [
        (null, AssignmentStatusFilter.todo),
        ('SUBMITTED', AssignmentStatusFilter.submitted),
        ('LATE', AssignmentStatusFilter.submitted),
        ('GRADED', AssignmentStatusFilter.graded),
      ]) {
        expect(expected.matches(assignment(status)), isTrue);
        expect(AssignmentStatusFilter.all.matches(assignment(status)), isTrue);
      }
      for (final filter in AssignmentStatusFilter.values.where(
        (f) => f != AssignmentStatusFilter.all,
      )) {
        expect(filter.matches(assignment('FUTURE_STATUS')), isFalse);
      }
      expect(
        AssignmentStatusFilter.all.matches(assignment('FUTURE_STATUS')),
        isTrue,
      );
    },
  );

  test('global assignments retain server filtering', () async {
    final repo = _Repository();
    await ReadAssignmentPage(repo)(
      page: 0,
      filter: AssignmentStatusFilter.submitted,
    );
    expect(repo.filters, ['SUBMITTED']);
    expect(repo.requests, isEmpty);
  });

  test(
    'course filter skips unmatched pages and preserves backend cursor',
    () async {
      final repo = _Repository()
        ..read = (page) async => Result.success(
          pageOf(page, switch (page) {
            0 => [null],
            1 => ['GRADED', 'LATE'],
            _ => ['SUBMITTED'],
          }),
        );
      final read = ReadAssignmentPage(repo);
      final first = (await read(
        courseId: 10,
        page: 0,
        filter: AssignmentStatusFilter.submitted,
      )).dataOrNull!;
      expect(first.items.single.submissionStatus, 'LATE');
      expect(first.page, 1);
      expect(first.hasMore, isTrue);
      final next = (await read(
        courseId: 10,
        page: first.page + 1,
        filter: AssignmentStatusFilter.submitted,
      )).dataOrNull!;
      expect(next.items.single.submissionStatus, 'SUBMITTED');
      expect(next.hasMore, isFalse);
      expect(repo.requests, [(10, 0), (10, 1), (10, 2)]);
    },
  );

  test('All does not prefetch; filtered empty waits for final page', () async {
    final repo = _Repository()
      ..read = (page) async => Result.success(pageOf(page, ['GRADED']));
    await ReadAssignmentPage(repo)(
      courseId: 10,
      page: 0,
      filter: AssignmentStatusFilter.all,
    );
    expect(repo.requests, [(10, 0)]);
    repo.requests.clear();
    final result = (await ReadAssignmentPage(repo)(
      courseId: 10,
      page: 0,
      filter: AssignmentStatusFilter.todo,
    )).dataOrNull!;
    expect(result.items, isEmpty);
    expect(result.hasMore, isFalse);
    expect(repo.requests, [(10, 0), (10, 1), (10, 2)]);
  });

  test('failure during scan is retained and can be retried', () async {
    const failure = AppFailure(
      code: AppErrorCode.unknown,
      message: 'Unavailable',
    );
    var fail = true;
    final repo = _Repository()
      ..read = (page) async => page == 1 && fail
          ? const Result.failure(failure)
          : Result.success(pageOf(page, page == 0 ? ['GRADED'] : [null]));
    final read = ReadAssignmentPage(repo);
    expect(
      (await read(
        courseId: 10,
        page: 0,
        filter: AssignmentStatusFilter.todo,
      )).failureOrNull,
      failure,
    );
    fail = false;
    expect(
      (await read(
        courseId: 10,
        page: 0,
        filter: AssignmentStatusFilter.todo,
      )).dataOrNull!.items,
      hasLength(1),
    );
  });

  test('invalid server cursor cannot loop indefinitely', () async {
    final repo = _Repository()
      ..read = (_) async => Result.success(pageOf(0, ['GRADED']));
    final result = await ReadAssignmentPage(repo)(
      courseId: 10,
      page: 0,
      filter: AssignmentStatusFilter.todo,
    );
    expect(result.failureOrNull, isNotNull);
    expect(repo.requests, [(10, 0), (10, 1)]);
  });

  test('rapid filter changes ignore a stale page scan', () async {
    final delayed = Completer<Result<VocabPage<WordAssignment>>>();
    var calls = 0;
    final repo = _Repository()
      ..read = (_) async => ++calls == 1
          ? delayed.future
          : Result.success(pageOf(0, ['GRADED'], pages: 1));
    var filter = AssignmentStatusFilter.todo;
    final cubit = RoundPageCubit<WordAssignment>(
      (page) =>
          ReadAssignmentPage(repo)(courseId: 10, page: page, filter: filter),
    );
    final initial = cubit.load();
    filter = AssignmentStatusFilter.graded;
    await cubit.reset();
    delayed.complete(Result.success(pageOf(0, [null], pages: 1)));
    await initial;
    expect(cubit.state.items.single.submissionStatus, 'GRADED');
    await cubit.close();
  });
}
