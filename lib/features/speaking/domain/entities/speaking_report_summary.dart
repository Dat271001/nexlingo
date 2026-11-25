import 'speaking_models.dart';

final class SpeakingReportSummary {
  const SpeakingReportSummary({
    required this.sessionId,
    this.status = SpeakingSessionStatus.unknown,
    this.scenarioId,
    this.scenarioTitleVi,
    this.scenarioTitleEn,
    this.cefrLevel,
    this.startedAt,
    this.endedAt,
    this.hintUsedCount,
    this.taskCompletionScore,
    this.fluencyScore,
    this.intonationScore,
    this.xpEarned,
  });

  final int sessionId;
  final SpeakingSessionStatus status;
  final int? scenarioId,
      hintUsedCount,
      taskCompletionScore,
      fluencyScore,
      intonationScore,
      xpEarned;
  final String? scenarioTitleVi, scenarioTitleEn, cefrLevel;
  // Preserve backend LocalDateTime; do not invent a timezone offset.
  final String? startedAt, endedAt;
}

final class SpeakingReportPageResult {
  const SpeakingReportPageResult({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalPages,
    required this.totalElements,
  });
  final List<SpeakingReportSummary> items;
  final int page, pageSize, totalPages, totalElements;
  bool get hasMore => page + 1 < totalPages;
}
