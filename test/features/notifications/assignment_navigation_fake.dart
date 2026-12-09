import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';

import '../vocabulary/round_fixtures.dart';

class NotificationAssignmentFake extends RoundFake {
  final pages = <int>[];
  Future<Result<VocabPage<WordAssignment>>> Function(int page)? onLoad;

  @override
  Future<Result<VocabPage<WordAssignment>>> courseAssignments(
    int courseId, {
    int page = 0,
  }) async {
    pages.add(page);
    return onLoad?.call(page) ??
        Result.success(notificationAssignmentPage('VOCABULARY'));
  }
}

VocabPage<WordAssignment> notificationAssignmentPage(
  String module, {
  String? status,
  int page = 0,
}) => VocabPage(
  items: [
    WordAssignment(
      id: 3,
      courseId: 10,
      title: 'Assignment fixture',
      moduleType: module,
      refId: 25,
      submissionStatus: status,
      createdAt: DateTime.utc(2026, 10, 29),
    ),
  ],
  page: page,
  totalPages: page + 1,
  totalElements: 1,
);
