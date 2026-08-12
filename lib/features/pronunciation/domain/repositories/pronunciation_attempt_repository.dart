import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';

enum AttemptSortBy { createdAt, completedAt }

enum SortDirection { asc, desc }

final class PronunciationAttemptQuery {
  const PronunciationAttemptQuery({
    this.page = 1,
    this.pageSize = 20,
    this.status,
    this.classification,
    this.exerciseId,
    this.dateFrom,
    this.dateTo,
    this.sortBy = AttemptSortBy.createdAt,
    this.sortDirection = SortDirection.desc,
  });

  final int page;
  final int pageSize;
  final PronunciationAttemptStatus? status;
  final PronunciationClassification? classification;
  final String? exerciseId;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final AttemptSortBy sortBy;
  final SortDirection sortDirection;
}

abstract interface class PronunciationAttemptRepository {
  Future<Result<PronunciationAttemptPage>> listAttempts(
    PronunciationAttemptQuery query,
  );

  Future<Result<PronunciationAttemptDetail>> getAttempt(String attemptId);
}
