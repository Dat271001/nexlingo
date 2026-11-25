// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'speaking_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$SpeakingTextRequestDtoToJson(
  SpeakingTextRequestDto instance,
) => <String, dynamic>{'transcript': instance.transcript};

Map<String, dynamic> _$SpeakingStartRequestDtoToJson(
  SpeakingStartRequestDto instance,
) => <String, dynamic>{'scenarioId': instance.scenarioId};

SpeakingEnvelopeDto<T> _$SpeakingEnvelopeDtoFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => $checkedCreate('SpeakingEnvelopeDto', json, ($checkedConvert) {
  final val = SpeakingEnvelopeDto<T>(
    success: $checkedConvert('success', (v) => v as bool?),
    data: $checkedConvert(
      'data',
      (v) => _$nullableGenericFromJson(v, fromJsonT),
    ),
  );
  return val;
});

T? _$nullableGenericFromJson<T>(
  Object? input,
  T Function(Object? json) fromJson,
) => input == null ? null : fromJson(input);

SpeakingAcknowledgementDto _$SpeakingAcknowledgementDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SpeakingAcknowledgementDto', json, ($checkedConvert) {
  final val = SpeakingAcknowledgementDto(
    success: $checkedConvert('success', (v) => v as bool?),
  );
  return val;
});

SpeakingScenarioDto _$SpeakingScenarioDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SpeakingScenarioDto', json, ($checkedConvert) {
  final val = SpeakingScenarioDto(
    id: $checkedConvert(
      'id',
      (v) => const SpeakingInteger().fromJson(v as Object),
    ),
    titleVi: $checkedConvert('titleVi', (v) => v as String?),
    titleEn: $checkedConvert('titleEn', (v) => v as String?),
    contextDescription: $checkedConvert(
      'contextDescription',
      (v) => v as String?,
    ),
    aiRoleName: $checkedConvert('aiRoleName', (v) => v as String?),
    aiRoleAvatarUrl: $checkedConvert('aiRoleAvatarUrl', (v) => v as String?),
    goalDescription: $checkedConvert('goalDescription', (v) => v as String?),
    cefrLevel: $checkedConvert('cefrLevel', (v) => v as String?),
  );
  return val;
});

SpeakingGrammarCorrectionDto _$SpeakingGrammarCorrectionDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SpeakingGrammarCorrectionDto', json, ($checkedConvert) {
  final val = SpeakingGrammarCorrectionDto(
    original: $checkedConvert('original', (v) => v as String?),
    correction: $checkedConvert('correction', (v) => v as String?),
    explanation: $checkedConvert('explanation', (v) => v as String?),
  );
  return val;
});

SpeakingVocabularySuggestionDto _$SpeakingVocabularySuggestionDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SpeakingVocabularySuggestionDto', json, ($checkedConvert) {
  final val = SpeakingVocabularySuggestionDto(
    original: $checkedConvert('original', (v) => v as String?),
    suggestion: $checkedConvert('suggestion', (v) => v as String?),
    reason: $checkedConvert('reason', (v) => v as String?),
  );
  return val;
});

SpeakingPitchPointDto _$SpeakingPitchPointDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SpeakingPitchPointDto', json, ($checkedConvert) {
  final val = SpeakingPitchPointDto(
    seconds: $checkedConvert('seconds', (v) => (v as num?)?.toDouble()),
    hz: $checkedConvert('hz', (v) => (v as num?)?.toDouble()),
  );
  return val;
});

SpeakingAudioMetricsDto _$SpeakingAudioMetricsDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SpeakingAudioMetricsDto', json, ($checkedConvert) {
  final val = SpeakingAudioMetricsDto(
    metricsVersion: $checkedConvert('metricsVersion', (v) => v as String?),
    wordCount: $checkedConvert(
      'wordCount',
      (v) => _$JsonConverterFromJson<Object, int>(
        v,
        const SpeakingInteger().fromJson,
      ),
    ),
    fillerCount: $checkedConvert(
      'fillerCount',
      (v) => _$JsonConverterFromJson<Object, int>(
        v,
        const SpeakingInteger().fromJson,
      ),
    ),
    durationSeconds: $checkedConvert(
      'durationSeconds',
      (v) => (v as num?)?.toDouble(),
    ),
    wpm: $checkedConvert('wpm', (v) => (v as num?)?.toDouble()),
    pauseCount: $checkedConvert(
      'pauseCount',
      (v) => _$JsonConverterFromJson<Object, int>(
        v,
        const SpeakingInteger().fromJson,
      ),
    ),
    pauseSeconds: $checkedConvert(
      'pauseSeconds',
      (v) => (v as num?)?.toDouble(),
    ),
    pitchContour: $checkedConvert(
      'pitchContour',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) => SpeakingPitchPointDto.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    pitchChangeSemitones: $checkedConvert(
      'pitchChangeSemitones',
      (v) => (v as num?)?.toDouble(),
    ),
    fillerMethod: $checkedConvert('fillerMethod', (v) => v as String?),
    measurementSource: $checkedConvert(
      'measurementSource',
      (v) => v as String?,
    ),
    durationSource: $checkedConvert('durationSource', (v) => v as String?),
    fluencyStatus: $checkedConvert('fluencyStatus', (v) => v as String?),
    audioAnalysisStatus: $checkedConvert(
      'audioAnalysisStatus',
      (v) => v as String?,
    ),
    pauseStatus: $checkedConvert('pauseStatus', (v) => v as String?),
    pauseMethod: $checkedConvert('pauseMethod', (v) => v as String?),
    intonationStatus: $checkedConvert('intonationStatus', (v) => v as String?),
  );
  return val;
});

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

SpeakingCriterionDto _$SpeakingCriterionDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'SpeakingCriterionDto',
  json,
  ($checkedConvert) {
    final val = SpeakingCriterionDto(
      goalIndex: $checkedConvert(
        'goal_index',
        (v) => _$JsonConverterFromJson<Object, int>(
          v,
          const SpeakingInteger().fromJson,
        ),
      ),
      goal: $checkedConvert('goal', (v) => v as String?),
      achieved: $checkedConvert('achieved', (v) => v as bool?),
      turnId: $checkedConvert(
        'turn_id',
        (v) => _$JsonConverterFromJson<Object, int>(
          v,
          const SpeakingInteger().fromJson,
        ),
      ),
      evidence: $checkedConvert('evidence', (v) => v as String?),
      explanation: $checkedConvert('explanation', (v) => v as String?),
    );
    return val;
  },
  fieldKeyMap: const {'goalIndex': 'goal_index', 'turnId': 'turn_id'},
);

SpeakingGeneralFeedbackDto _$SpeakingGeneralFeedbackDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'SpeakingGeneralFeedbackDto',
  json,
  ($checkedConvert) {
    final val = SpeakingGeneralFeedbackDto(
      strengths: $checkedConvert('strengths', (v) => v as String?),
      weaknesses: $checkedConvert('weaknesses', (v) => v as String?),
      overallFeedback: $checkedConvert('overall_feedback', (v) => v as String?),
    );
    return val;
  },
  fieldKeyMap: const {'overallFeedback': 'overall_feedback'},
);

SpeakingFluencyDto _$SpeakingFluencyDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SpeakingFluencyDto', json, ($checkedConvert) {
      final val = SpeakingFluencyDto(
        wordCount: $checkedConvert(
          'wordCount',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
        fillerCount: $checkedConvert(
          'fillerCount',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
        cefr: $checkedConvert('cefr', (v) => v as String?),
        scoreStatus: $checkedConvert('scoreStatus', (v) => v as String?),
        durationSeconds: $checkedConvert(
          'durationSeconds',
          (v) => (v as num?)?.toDouble(),
        ),
        wpm: $checkedConvert('wpm', (v) => (v as num?)?.toDouble()),
        pauseCount: $checkedConvert(
          'pauseCount',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
        measurementStatus: $checkedConvert(
          'measurementStatus',
          (v) => v as String?,
        ),
        pauseStatus: $checkedConvert('pauseStatus', (v) => v as String?),
      );
      return val;
    });

SpeakingEvaluationDto _$SpeakingEvaluationDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'SpeakingEvaluationDto',
  json,
  ($checkedConvert) {
    final val = SpeakingEvaluationDto(
      criteria: $checkedConvert(
        'criteria',
        (v) => (v as List<dynamic>?)
            ?.map(
              (e) => SpeakingCriterionDto.fromJson(e as Map<String, dynamic>),
            )
            .toList(),
      ),
      generalFeedback: $checkedConvert(
        'general_feedback',
        (v) => v == null
            ? null
            : SpeakingGeneralFeedbackDto.fromJson(v as Map<String, dynamic>),
      ),
      taskCompletionScore: $checkedConvert(
        'task_completion_score',
        (v) => _$JsonConverterFromJson<Object, int>(
          v,
          const SpeakingInteger().fromJson,
        ),
      ),
      fluency: $checkedConvert(
        'fluency',
        (v) => v == null
            ? null
            : SpeakingFluencyDto.fromJson(v as Map<String, dynamic>),
      ),
      intonationStatus: $checkedConvert(
        'intonationStatus',
        (v) => v as String?,
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'generalFeedback': 'general_feedback',
    'taskCompletionScore': 'task_completion_score',
  },
);

SpeakingTurnDto _$SpeakingTurnDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SpeakingTurnDto', json, ($checkedConvert) {
  final val = SpeakingTurnDto(
    id: $checkedConvert(
      'id',
      (v) => _$JsonConverterFromJson<Object, int>(
        v,
        const SpeakingInteger().fromJson,
      ),
    ),
    turnIndex: $checkedConvert(
      'turnIndex',
      (v) => _$JsonConverterFromJson<Object, int>(
        v,
        const SpeakingInteger().fromJson,
      ),
    ),
    speaker: $checkedConvert('speaker', (v) => v as String?),
    status: $checkedConvert('status', (v) => v as String?),
    evaluationStatus: $checkedConvert('evaluationStatus', (v) => v as String?),
    errorCode: $checkedConvert('errorCode', (v) => v as String?),
    transcriptText: $checkedConvert('transcriptText', (v) => v as String?),
    audioUrl: $checkedConvert('audioUrl', (v) => v as String?),
    audioStatus: $checkedConvert('audioStatus', (v) => v as String?),
    audioErrorCode: $checkedConvert('audioErrorCode', (v) => v as String?),
    audioAnalysisStatus: $checkedConvert(
      'audioAnalysisStatus',
      (v) => v as String?,
    ),
    createdAt: $checkedConvert('createdAt', (v) => v as String?),
    audioMetrics: $checkedConvert('audioMetrics', (v) => v),
    durationSeconds: $checkedConvert(
      'durationSeconds',
      (v) => (v as num?)?.toDouble(),
    ),
    grammarErrors: $checkedConvert(
      'grammarErrors',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) => SpeakingGrammarCorrectionDto.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    vocabularySuggestions: $checkedConvert(
      'vocabularySuggestions',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) => SpeakingVocabularySuggestionDto.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

SpeakingStartDto _$SpeakingStartDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SpeakingStartDto', json, ($checkedConvert) {
      final val = SpeakingStartDto(
        id: $checkedConvert(
          'id',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
        greetingTurnId: $checkedConvert(
          'greetingTurnId',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
        scenarioId: $checkedConvert(
          'scenarioId',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
        status: $checkedConvert('status', (v) => v as String?),
        turns: $checkedConvert(
          'turns',
          (v) => (v as List<dynamic>?)
              ?.map((e) => SpeakingTurnDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        startedAt: $checkedConvert('startedAt', (v) => v as String?),
        hintUsedCount: $checkedConvert(
          'hintUsedCount',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
        studentTurnLimit: $checkedConvert(
          'studentTurnLimit',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
      );
      return val;
    });

SpeakingReportDto _$SpeakingReportDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SpeakingReportDto', json, ($checkedConvert) {
      final val = SpeakingReportDto(
        sessionId: $checkedConvert(
          'sessionId',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
        status: $checkedConvert('status', (v) => v as String?),
        turns: $checkedConvert(
          'turns',
          (v) => (v as List<dynamic>?)
              ?.map((e) => SpeakingTurnDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        hintUsedCount: $checkedConvert(
          'hintUsedCount',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
        studentTurnLimit: $checkedConvert(
          'studentTurnLimit',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
        taskCompletionScore: $checkedConvert(
          'taskCompletionScore',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
        fluencyScore: $checkedConvert(
          'fluencyScore',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
        intonationScore: $checkedConvert(
          'intonationScore',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
        xpEarned: $checkedConvert(
          'xpEarned',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
        evaluation: $checkedConvert('evaluation', (v) => v),
      );
      return val;
    });

SpeakingInputDto _$SpeakingInputDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SpeakingInputDto', json, ($checkedConvert) {
      final val = SpeakingInputDto(
        turnId: $checkedConvert(
          'turnId',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
        status: $checkedConvert('status', (v) => v as String?),
        transcript: $checkedConvert('transcript', (v) => v as String?),
      );
      return val;
    });

SpeakingHintsDto _$SpeakingHintsDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SpeakingHintsDto', json, ($checkedConvert) {
      final val = SpeakingHintsDto(
        phrases: $checkedConvert(
          'phrases',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
      );
      return val;
    });

SpeakingErrorDto _$SpeakingErrorDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SpeakingErrorDto', json, ($checkedConvert) {
      final val = SpeakingErrorDto(
        status: $checkedConvert(
          'status',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
        code: $checkedConvert(
          'code',
          (v) => _$JsonConverterFromJson<Object, int>(
            v,
            const SpeakingInteger().fromJson,
          ),
        ),
      );
      return val;
    });

SpeakingScenarioPageDto _$SpeakingScenarioPageDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SpeakingScenarioPageDto', json, ($checkedConvert) {
  final val = SpeakingScenarioPageDto(
    currentPage: $checkedConvert(
      'currentPage',
      (v) => _$JsonConverterFromJson<Object, int>(
        v,
        const SpeakingInteger().fromJson,
      ),
    ),
    totalPages: $checkedConvert(
      'totalPages',
      (v) => _$JsonConverterFromJson<Object, int>(
        v,
        const SpeakingInteger().fromJson,
      ),
    ),
    content: $checkedConvert(
      'content',
      (v) => (v as List<dynamic>?)
          ?.map((e) => SpeakingScenarioDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

SpeakingReportSummaryDto _$SpeakingReportSummaryDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SpeakingReportSummaryDto', json, ($checkedConvert) {
  final val = SpeakingReportSummaryDto(
    sessionId: $checkedConvert(
      'sessionId',
      (v) => const SpeakingInteger().fromJson(v as Object),
    ),
    status: $checkedConvert('status', (v) => v as String?),
    scenarioId: $checkedConvert(
      'scenarioId',
      (v) => _$JsonConverterFromJson<Object, int>(
        v,
        const SpeakingInteger().fromJson,
      ),
    ),
    scenarioTitleVi: $checkedConvert('scenarioTitleVi', (v) => v as String?),
    scenarioTitleEn: $checkedConvert('scenarioTitleEn', (v) => v as String?),
    cefrLevel: $checkedConvert('cefrLevel', (v) => v as String?),
    startedAt: $checkedConvert('startedAt', (v) => v as String?),
    endedAt: $checkedConvert('endedAt', (v) => v as String?),
    hintUsedCount: $checkedConvert(
      'hintUsedCount',
      (v) => _$JsonConverterFromJson<Object, int>(
        v,
        const SpeakingInteger().fromJson,
      ),
    ),
    taskCompletionScore: $checkedConvert(
      'taskCompletionScore',
      (v) => _$JsonConverterFromJson<Object, int>(
        v,
        const SpeakingInteger().fromJson,
      ),
    ),
    fluencyScore: $checkedConvert(
      'fluencyScore',
      (v) => _$JsonConverterFromJson<Object, int>(
        v,
        const SpeakingInteger().fromJson,
      ),
    ),
    intonationScore: $checkedConvert(
      'intonationScore',
      (v) => _$JsonConverterFromJson<Object, int>(
        v,
        const SpeakingInteger().fromJson,
      ),
    ),
    xpEarned: $checkedConvert(
      'xpEarned',
      (v) => _$JsonConverterFromJson<Object, int>(
        v,
        const SpeakingInteger().fromJson,
      ),
    ),
  );
  return val;
});

SpeakingReportPageDto _$SpeakingReportPageDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SpeakingReportPageDto', json, ($checkedConvert) {
  final val = SpeakingReportPageDto(
    currentPage: $checkedConvert(
      'currentPage',
      (v) => const SpeakingInteger().fromJson(v as Object),
    ),
    pageSize: $checkedConvert(
      'pageSize',
      (v) => const SpeakingInteger().fromJson(v as Object),
    ),
    totalPages: $checkedConvert(
      'totalPages',
      (v) => const SpeakingInteger().fromJson(v as Object),
    ),
    totalElements: $checkedConvert(
      'totalElements',
      (v) => const SpeakingInteger().fromJson(v as Object),
    ),
    content: $checkedConvert(
      'content',
      (v) => (v as List<dynamic>)
          .map(
            (e) => SpeakingReportSummaryDto.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});
