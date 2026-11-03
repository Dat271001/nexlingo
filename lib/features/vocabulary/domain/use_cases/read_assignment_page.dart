import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';

import '../entities/assignment_deadline_range.dart';
import '../entities/vocabulary_models.dart';
import '../entities/word_assignment.dart';
import '../repositories/minigame_repository.dart';

enum AssignmentStatusFilter {
  all('ALL'),
  todo('TODO'),
  submitted('SUBMITTED'),
  graded('GRADED');

  const AssignmentStatusFilter(this.apiValue);
  final String apiValue;

  bool matches(WordAssignment assignment) => switch (this) {
    all => true,
    todo => assignment.submissionStatus == null,
    submitted => const {
      'SUBMITTED',
      'LATE',
    }.contains(assignment.submissionStatus),
    graded => assignment.submissionStatus == 'GRADED',
  };
}

final class ReadAssignmentPage {
  const ReadAssignmentPage(this.repository);
  final MinigameRepository repository;

  Future<Result<VocabPage<WordAssignment>>> call({
    required int page,
    required AssignmentStatusFilter filter,
    int? courseId,
    AssignmentDeadlineRange? deadlineRange,
  }) async {
    if (courseId == null && deadlineRange == null) {
      return repository.assignments(page: page, status: filter.apiValue);
    }
    var cursor = page;
    while (true) {
      final result = courseId == null
          ? await repository.assignments(page: cursor, status: filter.apiValue)
          : await repository.courseAssignments(courseId, page: cursor);
      final data = result.dataOrNull;
      if (data == null) return result;
      if (data.page != cursor) {
        return const Result.failure(
          AppFailure(
            code: AppErrorCode.unknown,
            message: 'Invalid page cursor',
          ),
        );
      }
      final items = data.items
          .where(
            (item) =>
                (courseId == null || filter.matches(item)) &&
                (deadlineRange == null ||
                    deadlineRange.contains(item.deadlineAt)),
          )
          .toList();
      if (items.isNotEmpty ||
          !data.hasMore ||
          (filter == AssignmentStatusFilter.all && deadlineRange == null)) {
        // Page metadata is the backend cursor, not a filtered result count.
        return Result.success(
          VocabPage(
            items: items,
            page: data.page,
            totalPages: data.totalPages,
            totalElements: data.totalElements,
          ),
        );
      }
      cursor = data.page + 1;
    }
  }
}
