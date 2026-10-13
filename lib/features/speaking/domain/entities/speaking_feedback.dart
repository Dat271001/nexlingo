final class SpeakingScenario {
  const SpeakingScenario({
    required this.id,
    this.titleVi,
    this.titleEn,
    this.contextDescription,
    this.aiRoleName,
    this.aiRoleAvatarUrl,
    this.goalDescription,
    this.cefrLevel,
    this.hintsAvailable,
  });
  final int id;
  final String? titleVi;
  final String? titleEn;
  final String? contextDescription;
  final String? aiRoleName;
  final String? aiRoleAvatarUrl;
  final String? goalDescription;
  final String? cefrLevel;
  final bool? hintsAvailable;
}

final class SpeakingGrammarCorrection {
  const SpeakingGrammarCorrection({
    this.original,
    this.correction,
    this.explanation,
  });
  final String? original;
  final String? correction;
  final String? explanation;
}

final class SpeakingVocabularySuggestion {
  const SpeakingVocabularySuggestion({
    this.original,
    this.suggestion,
    this.reason,
  });
  final String? original;
  final String? suggestion;
  final String? reason;
}

final class SpeakingPitchPoint {
  const SpeakingPitchPoint({this.seconds, this.hz});
  final double? seconds;
  final double? hz;
}

final class SpeakingAudioMetrics {
  const SpeakingAudioMetrics({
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
  final List<SpeakingPitchPoint>? pitchContour;
  final double? pitchChangeSemitones;
  final String? fillerMethod;
  final String? measurementSource;
  final String? durationSource;
  final String? fluencyStatus;
  final String? audioAnalysisStatus;
  final String? pauseStatus;
  final String? pauseMethod;
  final String? intonationStatus;
}

final class SpeakingCriterion {
  const SpeakingCriterion({
    this.goalIndex,
    this.goal,
    this.achieved,
    this.turnId,
    this.evidence,
    this.explanation,
  });
  final int? goalIndex;
  final String? goal;
  final bool? achieved;
  final int? turnId;
  final String? evidence;
  final String? explanation;
}

final class SpeakingGeneralFeedback {
  const SpeakingGeneralFeedback({
    this.strengths,
    this.weaknesses,
    this.overallFeedback,
  });
  final String? strengths;
  final String? weaknesses;
  final String? overallFeedback;
}

final class SpeakingFluency {
  const SpeakingFluency({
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
}

final class SpeakingEvaluation {
  const SpeakingEvaluation({
    this.criteria,
    this.generalFeedback,
    this.taskCompletionScore,
    this.fluency,
    this.intonationStatus,
  });
  final List<SpeakingCriterion>? criteria;
  final SpeakingGeneralFeedback? generalFeedback;
  final int? taskCompletionScore;
  final SpeakingFluency? fluency;
  final String? intonationStatus;
}
