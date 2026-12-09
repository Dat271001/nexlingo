import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/speaking_feedback.dart';
import '../../domain/entities/speaking_models.dart';
import '../../domain/entities/speaking_report_summary.dart';

part 'speaking_dtos.g.dart';

@JsonSerializable(createFactory: false)
final class SpeakingTextRequestDto {
  const SpeakingTextRequestDto(this.transcript);
  final String transcript;
  Map<String, dynamic> toJson() => _$SpeakingTextRequestDtoToJson(this);
}

@JsonSerializable(createFactory: false)
final class SpeakingStartRequestDto {
  const SpeakingStartRequestDto(this.scenarioId);
  final int scenarioId;
  Map<String, dynamic> toJson() => _$SpeakingStartRequestDtoToJson(this);
}

class SpeakingInteger implements JsonConverter<int, Object> {
  const SpeakingInteger();
  @override
  int fromJson(Object value) {
    if (value is int) return value;
    throw const FormatException('Expected integer.');
  }

  @override
  Object toJson(int value) => value;
}

int speakingId(int? value) {
  if (value == null || value <= 0) {
    throw const FormatException('Invalid Speaking identity.');
  }
  return value;
}

Map<String, dynamic> speakingObject(Object? value) {
  if (value is Map<String, dynamic>) return value;
  throw const FormatException('Invalid Speaking object.');
}

SpeakingSessionStatus sessionStatus(String? value) => switch (value) {
  'ONGOING' => SpeakingSessionStatus.ongoing,
  'EVALUATING' => SpeakingSessionStatus.evaluating,
  'EVALUATION_FAILED' => SpeakingSessionStatus.evaluationFailed,
  'COMPLETED' => SpeakingSessionStatus.completed,
  'CANCELLED' => SpeakingSessionStatus.cancelled,
  _ => SpeakingSessionStatus.unknown,
};
SpeakingTurnStatus turnStatus(String? value) => switch (value) {
  'PENDING' => SpeakingTurnStatus.pending,
  'COMPLETED' => SpeakingTurnStatus.completed,
  'FAILED' => SpeakingTurnStatus.failed,
  'SKIPPED' => SpeakingTurnStatus.skipped,
  _ => SpeakingTurnStatus.unknown,
};
SpeakingRole speakingRole(String? value) => switch (value) {
  'STUDENT' => SpeakingRole.student,
  'AI' => SpeakingRole.ai,
  _ => SpeakingRole.unknown,
};
SpeakingAudioStatus audioStatus(String? value) => switch (value) {
  'PENDING' => SpeakingAudioStatus.pending,
  'READY' => SpeakingAudioStatus.ready,
  'FAILED' => SpeakingAudioStatus.failed,
  'NOT_APPLICABLE' => SpeakingAudioStatus.notApplicable,
  _ => SpeakingAudioStatus.unknown,
};
SpeakingEvaluationStatus evaluationStatus(String? value) => switch (value) {
  'PENDING' => SpeakingEvaluationStatus.pending,
  'COMPLETED' => SpeakingEvaluationStatus.completed,
  'FAILED' => SpeakingEvaluationStatus.failed,
  'NOT_APPLICABLE' => SpeakingEvaluationStatus.notApplicable,
  _ => SpeakingEvaluationStatus.unknown,
};
SpeakingAnalysisStatus analysisStatus(String? value) => switch (value) {
  'PENDING' => SpeakingAnalysisStatus.pending,
  'INSUFFICIENT_DATA' => SpeakingAnalysisStatus.insufficientData,
  'MEASURED' => SpeakingAnalysisStatus.measured,
  'UNSUPPORTED_OR_CORRUPT_AUDIO' =>
    SpeakingAnalysisStatus.unsupportedOrCorruptAudio,
  'NO_AUDIO' => SpeakingAnalysisStatus.noAudio,
  'NO_SPEECH' => SpeakingAnalysisStatus.noSpeech,
  'FAILED' => SpeakingAnalysisStatus.failed,
  _ => SpeakingAnalysisStatus.unknown,
};

@JsonSerializable(
  checked: true,
  genericArgumentFactories: true,
  createToJson: false,
)
final class SpeakingEnvelopeDto<T> {
  const SpeakingEnvelopeDto({this.success, this.data});
  final bool? success;
  final T? data;
  factory SpeakingEnvelopeDto.fromJson(
    Map<String, dynamic> json,
    T Function(Object?) fromJsonT,
  ) => _$SpeakingEnvelopeDtoFromJson(json, fromJsonT);
}

@JsonSerializable(checked: true, createToJson: false)
final class SpeakingAcknowledgementDto {
  const SpeakingAcknowledgementDto({this.success});
  final bool? success;
  // Processing retry has no resource payload; data:null is a valid receipt.
  factory SpeakingAcknowledgementDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingAcknowledgementDtoFromJson(json);
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingScenarioDto {
  const SpeakingScenarioDto({
    required this.id,
    this.titleVi,
    this.titleEn,
    this.contextDescription,
    this.aiRoleName,
    this.aiRoleAvatarUrl,
    this.goalDescription,
    this.cefrLevel,
  });
  final int id;
  final String? titleVi;
  final String? titleEn;
  final String? contextDescription;
  final String? aiRoleName;
  final String? aiRoleAvatarUrl;
  final String? goalDescription;
  final String? cefrLevel;
  factory SpeakingScenarioDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingScenarioDtoFromJson(json);
  SpeakingScenario toDomain() => SpeakingScenario(
    id: id,
    titleVi: titleVi,
    titleEn: titleEn,
    contextDescription: contextDescription,
    aiRoleName: aiRoleName,
    aiRoleAvatarUrl: aiRoleAvatarUrl,
    goalDescription: goalDescription,
    cefrLevel: cefrLevel,
  );
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingGrammarCorrectionDto {
  const SpeakingGrammarCorrectionDto({
    this.original,
    this.correction,
    this.explanation,
  });
  final String? original;
  final String? correction;
  final String? explanation;
  factory SpeakingGrammarCorrectionDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingGrammarCorrectionDtoFromJson(json);
  SpeakingGrammarCorrection toDomain() => SpeakingGrammarCorrection(
    original: original,
    correction: correction,
    explanation: explanation,
  );
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingVocabularySuggestionDto {
  const SpeakingVocabularySuggestionDto({
    this.original,
    this.suggestion,
    this.reason,
  });
  final String? original;
  final String? suggestion;
  final String? reason;
  factory SpeakingVocabularySuggestionDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingVocabularySuggestionDtoFromJson(json);
  SpeakingVocabularySuggestion toDomain() => SpeakingVocabularySuggestion(
    original: original,
    suggestion: suggestion,
    reason: reason,
  );
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingPitchPointDto {
  const SpeakingPitchPointDto({this.seconds, this.hz});
  final double? seconds;
  final double? hz;
  factory SpeakingPitchPointDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingPitchPointDtoFromJson(json);
  SpeakingPitchPoint toDomain() => SpeakingPitchPoint(seconds: seconds, hz: hz);
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingAudioMetricsDto {
  const SpeakingAudioMetricsDto({
    this.metricsVersion,
    this.wordCount,
    this.fillerCount,
    this.durationSeconds,
    this.wpm,
    this.pauseCount,
    this.pauseSeconds,
    this.pitchContour,
    this.pitchChangeSemitones,
    this.fillerMethod,
    this.measurementSource,
    this.durationSource,
    this.fluencyStatus,
    this.audioAnalysisStatus,
    this.pauseStatus,
    this.pauseMethod,
    this.intonationStatus,
  });
  final String? metricsVersion;
  final int? wordCount;
  final int? fillerCount;
  final double? durationSeconds;
  final double? wpm;
  final int? pauseCount;
  final double? pauseSeconds;
  final List<SpeakingPitchPointDto>? pitchContour;
  final double? pitchChangeSemitones;
  final String? fillerMethod;
  final String? measurementSource;
  final String? durationSource;
  final String? fluencyStatus;
  final String? audioAnalysisStatus;
  final String? pauseStatus;
  final String? pauseMethod;
  final String? intonationStatus;
  factory SpeakingAudioMetricsDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingAudioMetricsDtoFromJson(json);
  SpeakingAudioMetrics toDomain() => SpeakingAudioMetrics(
    metricsVersion: metricsVersion,
    wordCount: wordCount,
    fillerCount: fillerCount,
    durationSeconds: durationSeconds,
    wpm: wpm,
    pauseCount: pauseCount,
    pauseSeconds: pauseSeconds,
    pitchContour: pitchContour
        ?.map((e) => e.toDomain())
        .toList(growable: false),
    pitchChangeSemitones: pitchChangeSemitones,
    fillerMethod: fillerMethod,
    measurementSource: measurementSource,
    durationSource: durationSource,
    fluencyStatus: fluencyStatus,
    audioAnalysisStatus: audioAnalysisStatus,
    pauseStatus: pauseStatus,
    pauseMethod: pauseMethod,
    intonationStatus: intonationStatus,
  );
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingCriterionDto {
  const SpeakingCriterionDto({
    this.goalIndex,
    this.goal,
    this.achieved,
    this.turnId,
    this.evidence,
    this.explanation,
  });
  @JsonKey(name: 'goal_index')
  final int? goalIndex;
  final String? goal;
  final bool? achieved;
  @JsonKey(name: 'turn_id')
  final int? turnId;
  final String? evidence;
  final String? explanation;
  factory SpeakingCriterionDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingCriterionDtoFromJson(json);
  SpeakingCriterion toDomain() => SpeakingCriterion(
    goalIndex: goalIndex,
    goal: goal,
    achieved: achieved,
    turnId: turnId,
    evidence: evidence,
    explanation: explanation,
  );
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingGeneralFeedbackDto {
  const SpeakingGeneralFeedbackDto({
    this.strengths,
    this.weaknesses,
    this.overallFeedback,
  });
  final String? strengths;
  final String? weaknesses;
  @JsonKey(name: 'overall_feedback')
  final String? overallFeedback;
  factory SpeakingGeneralFeedbackDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingGeneralFeedbackDtoFromJson(json);
  SpeakingGeneralFeedback toDomain() => SpeakingGeneralFeedback(
    strengths: strengths,
    weaknesses: weaknesses,
    overallFeedback: overallFeedback,
  );
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingFluencyDto {
  const SpeakingFluencyDto({
    this.wordCount,
    this.fillerCount,
    this.cefr,
    this.scoreStatus,
    this.durationSeconds,
    this.wpm,
    this.pauseCount,
    this.measurementStatus,
    this.pauseStatus,
  });
  final int? wordCount;
  final int? fillerCount;
  final String? cefr;
  final String? scoreStatus;
  final double? durationSeconds;
  final double? wpm;
  final int? pauseCount;
  final String? measurementStatus;
  final String? pauseStatus;
  factory SpeakingFluencyDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingFluencyDtoFromJson(json);
  SpeakingFluency toDomain() => SpeakingFluency(
    wordCount: wordCount,
    fillerCount: fillerCount,
    cefr: cefr,
    scoreStatus: scoreStatus,
    durationSeconds: durationSeconds,
    wpm: wpm,
    pauseCount: pauseCount,
    measurementStatus: measurementStatus,
    pauseStatus: pauseStatus,
  );
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingEvaluationDto {
  const SpeakingEvaluationDto({
    this.criteria,
    this.generalFeedback,
    this.taskCompletionScore,
    this.fluency,
    this.intonationStatus,
  });
  final List<SpeakingCriterionDto>? criteria;
  @JsonKey(name: 'general_feedback')
  final SpeakingGeneralFeedbackDto? generalFeedback;
  @JsonKey(name: 'task_completion_score')
  final int? taskCompletionScore;
  final SpeakingFluencyDto? fluency;
  final String? intonationStatus;
  factory SpeakingEvaluationDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingEvaluationDtoFromJson(json);
  SpeakingEvaluation toDomain() => SpeakingEvaluation(
    criteria: criteria?.map((e) => e.toDomain()).toList(growable: false),
    generalFeedback: generalFeedback?.toDomain(),
    taskCompletionScore: taskCompletionScore,
    fluency: fluency?.toDomain(),
    intonationStatus: intonationStatus,
  );
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingTurnDto {
  const SpeakingTurnDto({
    this.id,
    this.turnIndex,
    this.speaker,
    this.status,
    this.evaluationStatus,
    this.errorCode,
    this.transcriptText,
    this.audioUrl,
    this.audioStatus,
    this.audioErrorCode,
    this.audioAnalysisStatus,
    this.createdAt,
    this.audioMetrics,
    this.durationSeconds,
    this.grammarErrors,
    this.vocabularySuggestions,
  });
  final int? id;
  final int? turnIndex;
  final String? speaker;
  final String? status;
  final String? evaluationStatus;
  final String? errorCode;
  final String? transcriptText;
  final String? audioUrl;
  final String? audioStatus;
  final String? audioErrorCode;
  final String? audioAnalysisStatus;
  final String? createdAt;
  final Object? audioMetrics;
  final double? durationSeconds;
  final List<SpeakingGrammarCorrectionDto>? grammarErrors;
  final List<SpeakingVocabularySuggestionDto>? vocabularySuggestions;
  factory SpeakingTurnDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingTurnDtoFromJson(json);
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingStartDto {
  const SpeakingStartDto({
    this.id,
    this.greetingTurnId,
    this.scenarioId,
    this.status,
    this.turns,
    this.startedAt,
    this.hintUsedCount,
    this.studentTurnLimit,
  });
  final int? id;
  final int? greetingTurnId;
  final int? scenarioId;
  final int? hintUsedCount;
  final int? studentTurnLimit;
  final String? startedAt;
  final String? status;
  final List<SpeakingTurnDto>? turns;
  factory SpeakingStartDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingStartDtoFromJson(json);
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingReportDto {
  const SpeakingReportDto({
    this.sessionId,
    this.status,
    this.turns,
    this.hintUsedCount,
    this.studentTurnLimit,
    this.taskCompletionScore,
    this.fluencyScore,
    this.intonationScore,
    this.xpEarned,
    this.evaluation,
  });
  final int? sessionId;
  final String? status;
  final List<SpeakingTurnDto>? turns;
  final int? hintUsedCount;
  final int? studentTurnLimit;
  final int? taskCompletionScore;
  final int? fluencyScore;
  final int? intonationScore;
  final int? xpEarned;
  final Object? evaluation;
  factory SpeakingReportDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingReportDtoFromJson(json);
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingInputDto {
  const SpeakingInputDto({this.turnId, this.status, this.transcript});
  final int? turnId;
  final String? status;
  final String? transcript;
  factory SpeakingInputDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingInputDtoFromJson(json);
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingHintsDto {
  const SpeakingHintsDto({this.phrases});
  final List<String>? phrases;
  factory SpeakingHintsDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingHintsDtoFromJson(json);
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingErrorDto {
  const SpeakingErrorDto({this.status, this.code});
  final int? status;
  final int? code;
  factory SpeakingErrorDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingErrorDtoFromJson(json);
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingScenarioPageDto {
  const SpeakingScenarioPageDto({
    this.currentPage,
    this.totalPages,
    this.content,
  });
  final int? currentPage;
  final int? totalPages;
  final List<SpeakingScenarioDto>? content;
  factory SpeakingScenarioPageDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingScenarioPageDtoFromJson(json);
}

extension SpeakingTurnMapping on SpeakingTurnDto {
  SpeakingTurn toDomain() {
    if (turnIndex == null || turnIndex! < 0) {
      throw const FormatException('Invalid turn order.');
    }
    return SpeakingTurn(
      id: speakingId(id),
      turnIndex: turnIndex!,
      speaker: speakingRole(speaker),
      status: turnStatus(status),
      evaluationStatus: evaluationStatusValue,
      audioStatus: audioStatusValue,
      audioAnalysisStatus: analysisStatus(audioAnalysisStatus),
      transcriptText: transcriptText ?? '',
      audioUrl: audioUrl,
      errorCode: errorCode,
      audioErrorCode: audioErrorCode,
      audioMetrics: audioMetrics is Map<String, dynamic>
          ? SpeakingAudioMetricsDto.fromJson(
              audioMetrics! as Map<String, dynamic>,
            ).toDomain()
          : null,
      unsupportedContent:
          audioMetrics != null && audioMetrics is! Map<String, dynamic>,
      durationSeconds: durationSeconds,
      createdAt: createdAt,
      grammarErrors: List.unmodifiable(
        (grammarErrors ?? []).map((e) => e.toDomain()),
      ),
      vocabularySuggestions: List.unmodifiable(
        (vocabularySuggestions ?? []).map((e) => e.toDomain()),
      ),
    );
  }

  SpeakingEvaluationStatus get evaluationStatusValue =>
      _evaluationStatus(this.evaluationStatus);
  SpeakingAudioStatus get audioStatusValue => _audioStatus(this.audioStatus);
}

SpeakingEvaluationStatus _evaluationStatus(String? value) =>
    evaluationStatus(value);
SpeakingAudioStatus _audioStatus(String? value) => audioStatus(value);

extension SpeakingStartMapping on SpeakingStartDto {
  SpeakingSession toDomain() => SpeakingSession(
    id: speakingId(id),
    status: sessionStatus(status),
    scenarioId: scenarioId,
    greetingTurnId: greetingTurnId,
    startedAt: startedAt,
    hintUsedCount: hintUsedCount,
    studentTurnLimit: studentTurnLimit,
    turnsIncluded: turns != null,
    turns: List.unmodifiable((turns ?? []).map((e) => e.toDomain())),
  );
}

extension SpeakingReportMapping on SpeakingReportDto {
  SpeakingSession toDomain() => SpeakingSession(
    id: speakingId(sessionId),
    status: sessionStatus(status),
    turns: List.unmodifiable((turns ?? []).map((e) => e.toDomain())),
    turnsIncluded: turns != null,
    hintUsedCount: hintUsedCount,
    studentTurnLimit: studentTurnLimit,
    taskCompletionScore: taskCompletionScore,
    fluencyScore: fluencyScore,
    intonationScore: intonationScore,
    xpEarned: xpEarned,
    evaluation: evaluation is Map<String, dynamic>
        ? SpeakingEvaluationDto.fromJson(
            evaluation! as Map<String, dynamic>,
          ).toDomain()
        : null,
    unsupportedContent:
        evaluation != null && evaluation is! Map<String, dynamic>,
  );
}

extension SpeakingInputMapping on SpeakingInputDto {
  SpeakingInputAccepted toDomain() => SpeakingInputAccepted(
    turnId: speakingId(turnId),
    status: turnStatus(status),
    transcript: transcript ?? '',
  );
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingReportSummaryDto {
  const SpeakingReportSummaryDto({
    required this.sessionId,
    this.status,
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
  final int? scenarioId,
      hintUsedCount,
      taskCompletionScore,
      fluencyScore,
      intonationScore,
      xpEarned;
  final String? status,
      scenarioTitleVi,
      scenarioTitleEn,
      cefrLevel,
      startedAt,
      endedAt;
  factory SpeakingReportSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingReportSummaryDtoFromJson(json);
  SpeakingReportSummary toDomain() => SpeakingReportSummary(
    sessionId: speakingId(sessionId),
    status: sessionStatus(status),
    scenarioId: scenarioId,
    scenarioTitleVi: scenarioTitleVi,
    scenarioTitleEn: scenarioTitleEn,
    cefrLevel: cefrLevel,
    startedAt: startedAt,
    endedAt: endedAt,
    hintUsedCount: hintUsedCount,
    taskCompletionScore: taskCompletionScore,
    fluencyScore: fluencyScore,
    intonationScore: intonationScore,
    xpEarned: xpEarned,
  );
}

@JsonSerializable(checked: true, createToJson: false)
@SpeakingInteger()
final class SpeakingReportPageDto {
  const SpeakingReportPageDto({
    required this.currentPage,
    required this.pageSize,
    required this.totalPages,
    required this.totalElements,
    required this.content,
  });
  final int currentPage, pageSize, totalPages, totalElements;
  final List<SpeakingReportSummaryDto> content;
  factory SpeakingReportPageDto.fromJson(Map<String, dynamic> json) =>
      _$SpeakingReportPageDtoFromJson(json);
  SpeakingReportPageResult toDomain() {
    if (currentPage < 0 ||
        pageSize < 1 ||
        totalPages < 0 ||
        totalElements < 0) {
      throw const FormatException('Invalid report page.');
    }
    return SpeakingReportPageResult(
      items: List.unmodifiable(content.map((e) => e.toDomain())),
      page: currentPage,
      pageSize: pageSize,
      totalPages: totalPages,
      totalElements: totalElements,
    );
  }
}
