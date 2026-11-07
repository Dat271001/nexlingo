import 'package:collection/collection.dart';
import 'speaking_feedback.dart';

enum SpeakingSessionStatus {
  ongoing,
  evaluating,
  evaluationFailed,
  completed,
  cancelled,
  unknown,
}

enum SpeakingTurnStatus { pending, completed, failed, skipped, unknown }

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
  List<Object?> get props => [
    id,
    turnIndex,
    speaker,
    status,
    audioStatus,
    evaluationStatus,
    audioAnalysisStatus,
    transcriptText,
    audioUrl,
    errorCode,
    audioErrorCode,
    if (audioMetrics case final m?)
      [
        m.metricsVersion,
        m.wordCount,
        m.fillerCount,
        m.durationSeconds,
        m.wpm,
        m.pauseCount,
        m.pauseSeconds,
        m.pitchContour?.map((p) => (p.seconds, p.hz)).toList(),
        m.pitchChangeSemitones,
        m.fillerMethod,
        m.measurementSource,
        m.durationSource,
        m.fluencyStatus,
        m.audioAnalysisStatus,
        m.pauseStatus,
        m.pauseMethod,
        m.intonationStatus,
      ]
    else
      null,
    durationSeconds,
    createdAt,
    grammarErrors
        .map((e) => (e.original, e.correction, e.explanation))
        .toList(),
    vocabularySuggestions
        .map((e) => (e.original, e.suggestion, e.reason))
        .toList(),
    unsupportedContent,
  ];
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpeakingTurn &&
          const DeepCollectionEquality().equals(props, other.props);
  @override
  int get hashCode => const DeepCollectionEquality().hash(props);
  bool get hasNoSpeech =>
      errorCode == 'SPEAKING_AUDIO_NO_SPEECH' ||
      audioAnalysisStatus == SpeakingAnalysisStatus.noSpeech;
  bool get skipped => status == SpeakingTurnStatus.skipped;
  bool get terminal =>
      status == SpeakingTurnStatus.completed ||
      status == SpeakingTurnStatus.failed ||
      skipped;

  SpeakingTurn withTranscript(String text) => SpeakingTurn(
    id: id,
    turnIndex: turnIndex,
    speaker: speaker,
    status: status,
    audioStatus: audioStatus,
    evaluationStatus: evaluationStatus,
    audioAnalysisStatus: audioAnalysisStatus,
    transcriptText: text,
    audioUrl: audioUrl,
    errorCode: errorCode,
    audioErrorCode: audioErrorCode,
    audioMetrics: audioMetrics,
    durationSeconds: durationSeconds,
    createdAt: createdAt,
    grammarErrors: grammarErrors,
    vocabularySuggestions: vocabularySuggestions,
    unsupportedContent: unsupportedContent,
  );

  SpeakingTurn withAudio(String url) => SpeakingTurn(
    id: id,
    turnIndex: turnIndex,
    speaker: speaker,
    status: status,
    audioStatus: SpeakingAudioStatus.ready,
    evaluationStatus: evaluationStatus,
    audioAnalysisStatus: audioAnalysisStatus,
    transcriptText: transcriptText,
    audioUrl: url,
    errorCode: errorCode,
    audioMetrics: audioMetrics,
    durationSeconds: durationSeconds,
    createdAt: createdAt,
    grammarErrors: grammarErrors,
    vocabularySuggestions: vocabularySuggestions,
    unsupportedContent: unsupportedContent,
  );
}

final class SpeakingSession {
  const SpeakingSession({
    required this.id,
    required this.status,
    required this.turns,
    this.scenarioId,
    this.greetingTurnId,
    this.hintUsedCount,
    this.studentTurnLimit,
    this.taskCompletionScore,
    this.fluencyScore,
    this.intonationScore,
    this.xpEarned,
    this.evaluation,
    this.startedAt,
    this.turnsIncluded = true,
    this.unsupportedContent = false,
  });
  final int id;
  final SpeakingSessionStatus status;
  final List<SpeakingTurn> turns;
  final int? scenarioId,
      studentTurnLimit,
      greetingTurnId,
      hintUsedCount,
      taskCompletionScore,
      fluencyScore,
      intonationScore,
      xpEarned;
  final SpeakingEvaluation? evaluation;
  // Preserve the backend LocalDateTime without inventing an offset.
  final String? startedAt;
  final bool unsupportedContent;
  final bool turnsIncluded;
  int get studentTurnCount => turns
      .where((turn) => turn.speaker == SpeakingRole.student && !turn.skipped)
      .map((t) => t.id)
      .toSet()
      .length;
  int? get remainingStudentTurns => studentTurnLimit == null
      ? null
      : studentTurnLimit! <= 0
      ? 0
      : (studentTurnLimit! - studentTurnCount).clamp(0, studentTurnLimit!);
  bool get canEvaluateAndEndSession => status == SpeakingSessionStatus.ongoing;
  bool get hasReport =>
      status == SpeakingSessionStatus.evaluating ||
      status == SpeakingSessionStatus.evaluationFailed ||
      status == SpeakingSessionStatus.completed;
  bool get hasGeneratedReport =>
      status == SpeakingSessionStatus.completed &&
      (evaluation != null ||
          taskCompletionScore != null ||
          fluencyScore != null ||
          intonationScore != null ||
          xpEarned != null);
  bool get endedWithoutStudentTurns =>
      status == SpeakingSessionStatus.cancelled ||
      (status == SpeakingSessionStatus.completed &&
          turnsIncluded &&
          studentTurnCount == 0 &&
          turns.every((turn) => turn.speaker == SpeakingRole.ai) &&
          !hasGeneratedReport);
  bool get canSubmit => remainingStudentTurns != 0 && responseComplete;
  bool get responseComplete =>
      status == SpeakingSessionStatus.ongoing &&
      turns.isNotEmpty &&
      turns.length < 201 &&
      turns.every(
        (t) =>
            (t.status == SpeakingTurnStatus.completed ||
                t.skipped ||
                hasCompletedStudentReply(t)) &&
            t.speaker != SpeakingRole.unknown,
      );

  // Evaluation and the following reply can finish before the student status
  // snapshot catches up. Do not turn that independent lag into a mic lock.
  bool hasCompletedStudentReply(SpeakingTurn turn) =>
      turn.speaker == SpeakingRole.student &&
      turn.status == SpeakingTurnStatus.pending &&
      turn.evaluationStatus == SpeakingEvaluationStatus.completed &&
      !turn.hasNoSpeech &&
      turns.any(
        (reply) =>
            reply.speaker == SpeakingRole.ai &&
            reply.turnIndex == turn.turnIndex + 1 &&
            reply.status == SpeakingTurnStatus.completed,
      );
  SpeakingSession replace({
    SpeakingSessionStatus? status,
    List<SpeakingTurn>? turns,
    int? scenarioId,
    int? greetingTurnId,
    String? startedAt,
    int? studentTurnLimit,
    bool replaceTurnLimit = false,
  }) => SpeakingSession(
    id: id,
    status: status ?? this.status,
    turns: turns ?? this.turns,
    scenarioId: scenarioId ?? this.scenarioId,
    greetingTurnId: greetingTurnId ?? this.greetingTurnId,
    hintUsedCount: hintUsedCount,
    studentTurnLimit: replaceTurnLimit
        ? studentTurnLimit
        : studentTurnLimit ?? this.studentTurnLimit,
    taskCompletionScore: taskCompletionScore,
    fluencyScore: fluencyScore,
    intonationScore: intonationScore,
    xpEarned: xpEarned,
    evaluation: evaluation,
    startedAt: startedAt ?? this.startedAt,
    turnsIncluded: turnsIncluded,
    unsupportedContent: unsupportedContent,
  );
}

/// A backend-selected snapshot shared by every Continue surface.
final class SpeakingResumeCandidate {
  const SpeakingResumeCandidate(this.session);

  final SpeakingSession session;
  int get sessionId => session.id;
  int? get scenarioId => session.scenarioId;
  SpeakingSessionStatus get status => session.status;
  String? get startedAt => session.startedAt;
  int get studentTurnCount => session.studentTurnCount;
  bool get canEvaluateAndEndSession => session.canEvaluateAndEndSession;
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
