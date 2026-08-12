import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_audio_quality.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_classification.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_content_match.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_practice_context.dart';

final class PronunciationAttemptSummary {
  const PronunciationAttemptSummary({
    required this.attemptId,
    required this.targetText,
    required this.status,
    required this.createdAt,
    this.practiceMode = 'SENTENCE',
    this.dialogue,
    this.dialogueTurn,
    this.exerciseId,
    this.score,
    this.classification,
    this.confidence,
    this.modelVersion,
    this.contentMatchStatus,
    this.audioQualityStatus,
    this.scoreStatus,
    this.scoreValid,
    this.finalScore,
    this.detailedFeedbackAvailable,
    this.detailedFeedbackVersion,
    this.failureCode,
    this.completedAt,
  });

  final String attemptId;
  final String? exerciseId;
  final String targetText;
  final String practiceMode;
  final PronunciationAttemptDialogueContext? dialogue;
  final PronunciationAttemptDialogueTurnContext? dialogueTurn;
  final PronunciationAttemptStatus status;
  final int? score;
  final PronunciationClassification? classification;
  final double? confidence;
  final String? modelVersion;
  final ContentMatchStatus? contentMatchStatus;
  final AudioQualityStatus? audioQualityStatus;
  final PronunciationScoreStatus? scoreStatus;
  final bool? scoreValid;
  final int? finalScore;
  final bool? detailedFeedbackAvailable;
  final String? detailedFeedbackVersion;
  final String? failureCode;
  final DateTime createdAt;
  final DateTime? completedAt;
}

final class PronunciationAttemptPage {
  const PronunciationAttemptPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalItems,
    required this.totalPages,
  });

  final List<PronunciationAttemptSummary> items;
  final int page;
  final int pageSize;
  final int totalItems;
  final int totalPages;
}
