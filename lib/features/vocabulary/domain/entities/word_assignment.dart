import 'package:nexlingo/features/learning/domain/learning_module_type.dart';

final class WordAssignment {
  const WordAssignment({
    required this.id,
    required this.courseId,
    required this.title,
    required this.moduleType,
    this.wordCount,
    this.courseName,
    this.deadlineAt,
    this.submissionStatus,
    this.refId,
    this.description,
    this.createdAt,
  });
  final int id, courseId;
  final int? wordCount;
  final String title, moduleType;
  final String? courseName, submissionStatus;
  final int? refId;
  final String? description;
  final DateTime? deadlineAt;
  final DateTime? createdAt;
  LearningModuleType get learningType => LearningModuleType.fromApi(moduleType);
}

final class SubmittedWord {
  SubmittedWord({
    required this.id,
    required this.roundId,
    required this.word,
    required this.score,
    required this.attempts,
    required List<String> wrongGameTypes,
    this.completedAt,
  }) : wrongGameTypes = List.unmodifiable(wrongGameTypes);
  final int id, roundId, score, attempts;
  final String word;
  final List<String> wrongGameTypes;
  final DateTime? completedAt;
}

final class WordSubmission {
  WordSubmission({
    required this.id,
    required this.assignmentId,
    required this.status,
    this.teacherScore,
    this.teacherComment,
    this.teacherAudioUrl,
    this.submittedAt,
    this.commentedAt,
    this.overallScore,
    this.averageScore,
    this.wordCount,
    this.durationSeconds,
    List<SubmittedWord>? words,
  }) : words = words == null ? null : List.unmodifiable(words);
  final int id, assignmentId;
  final String status;
  final double? teacherScore, averageScore;
  final int? overallScore, wordCount, durationSeconds;
  final String? teacherComment, teacherAudioUrl;
  final DateTime? submittedAt, commentedAt;
  final List<SubmittedWord>? words;
}
