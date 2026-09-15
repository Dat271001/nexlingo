import 'speaking_feedback.dart';

enum SpeakingSessionStatus {
  ongoing,
  evaluating,
  evaluationFailed,
  completed,
  unknown,
}

enum SpeakingTurnStatus { pending, completed, failed, unknown }

enum SpeakingEvaluationStatus {
  pending,
  completed,
  failed,
  notApplicable,
  unknown,
}

enum SpeakingAudioStatus { pending, ready, failed, notApplicable, unknown }

enum SpeakingRole { student, ai, unknown }

enum SpeakingAnalysisStatus {
  pending,
  insufficientData,
  measured,
  unsupportedOrCorruptAudio,
  noAudio,
  noSpeech,
  failed,
  unknown,
}

final class SpeakingTurn {
  const SpeakingTurn({
    required this.id,
    required this.turnIndex,
    required this.speaker,
    required this.status,
    required this.audioStatus,
    required this.evaluationStatus,
    required this.audioAnalysisStatus,
    this.transcriptText = '',
    this.audioUrl,
    this.errorCode,
    this.audioErrorCode,
    this.audioMetrics,
    this.durationSeconds,
    this.createdAt,
    this.grammarErrors = const [],
    this.vocabularySuggestions = const [],
    this.unsupportedContent = false,
  });
  final int id, turnIndex;
  final SpeakingRole speaker;
  final SpeakingTurnStatus status;
  final SpeakingAudioStatus audioStatus;
  final SpeakingEvaluationStatus evaluationStatus;
  final SpeakingAnalysisStatus audioAnalysisStatus;
  final String transcriptText;
  final String? audioUrl, errorCode, audioErrorCode;
  // Backend LocalDateTime has no offset; do not convert it to UTC implicitly.
  final String? createdAt;
  final SpeakingAudioMetrics? audioMetrics;
  final double? durationSeconds;
  final List<SpeakingGrammarCorrection> grammarErrors;
  final List<SpeakingVocabularySuggestion> vocabularySuggestions;
  final bool unsupportedContent;
}

final class SpeakingSession {
  const SpeakingSession({
    required this.id,
    required this.status,
    required this.turns,
    this.scenarioId,
    this.greetingTurnId,
    this.hintUsedCount,
    this.taskCompletionScore,
    this.fluencyScore,
    this.intonationScore,
    this.xpEarned,
    this.evaluation,
    this.unsupportedContent = false,
  });
  final int id;
  final SpeakingSessionStatus status;
  final List<SpeakingTurn> turns;
  final int? scenarioId,
      greetingTurnId,
      hintUsedCount,
      taskCompletionScore,
      fluencyScore,
      intonationScore,
      xpEarned;
  final SpeakingEvaluation? evaluation;
  final bool unsupportedContent;
  bool get canSubmit =>
      status == SpeakingSessionStatus.ongoing &&
      turns.isNotEmpty &&
      turns.length < 201 &&
      turns.every(
        (t) =>
            t.status == SpeakingTurnStatus.completed &&
            t.speaker != SpeakingRole.unknown,
      );
  SpeakingSession replace({
    SpeakingSessionStatus? status,
    List<SpeakingTurn>? turns,
  }) => SpeakingSession(
    id: id,
    status: status ?? this.status,
    turns: turns ?? this.turns,
    scenarioId: scenarioId,
    greetingTurnId: greetingTurnId,
    hintUsedCount: hintUsedCount,
    taskCompletionScore: taskCompletionScore,
    fluencyScore: fluencyScore,
    intonationScore: intonationScore,
    xpEarned: xpEarned,
    evaluation: evaluation,
    unsupportedContent: unsupportedContent,
  );
}

final class SpeakingInputAccepted {
  const SpeakingInputAccepted({
    required this.turnId,
    required this.status,
    required this.transcript,
  });
  final int turnId;
  final SpeakingTurnStatus status;
  final String transcript;
}

final class SpeakingScenarioPage {
  const SpeakingScenarioPage({
    required this.items,
    required this.page,
    required this.totalPages,
  });
  final List<SpeakingScenario> items;
  final int page, totalPages;
}

final class SpeakingMedia {
  const SpeakingMedia(this.path);
  final String path;
}

final class SpeakingError {
  const SpeakingError({this.httpStatus, this.code, this.symbolicCode});
  final int? httpStatus, code;
  final String? symbolicCode;
}
