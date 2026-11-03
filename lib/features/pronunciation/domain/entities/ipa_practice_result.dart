final class IpaPracticeResult {
  const IpaPracticeResult({
    this.practiceId,
    this.overallScore,
    this.fluencyScore,
    this.completenessScore,
    this.stressCorrect,
    required this.phonemeScores,
    this.syllableScores = const [],
    this.scoreLevel,
  });

  final int? practiceId;
  final num? overallScore;
  final num? fluencyScore;
  final num? completenessScore;
  final bool? stressCorrect;
  final List<IpaPhonemeScore> phonemeScores;
  final List<IpaSyllableScore> syllableScores;
  final String? scoreLevel;
}

final class IpaPhonemeScore {
  const IpaPhonemeScore({
    required this.phoneme,
    this.accuracyScore,
    this.color,
    this.expectedPhoneme,
    this.recognizedPhoneme,
    this.errorType,
    this.correctionHint,
    this.scoreLevel,
  });

  final String phoneme;
  final num? accuracyScore;
  final String? color;
  final String? expectedPhoneme,
      recognizedPhoneme,
      errorType,
      correctionHint,
      scoreLevel;
}

final class IpaSyllableScore {
  const IpaSyllableScore({
    required this.syllable,
    this.accuracyScore,
    this.scoreLevel,
    this.color,
  });
  final String syllable;
  final num? accuracyScore;
  final String? scoreLevel, color;
}

final class IpaRateLimit {
  const IpaRateLimit({this.message, this.retryAfterSeconds});
  final String? message;
  final int? retryAfterSeconds;
}
