final class IpaPracticeResult {
  const IpaPracticeResult({
    this.practiceId,
    this.overallScore,
    this.fluencyScore,
    this.completenessScore,
    this.stressCorrect,
    required this.phonemeScores,
  });

  final int? practiceId;
  final num? overallScore;
  final num? fluencyScore;
  final num? completenessScore;
  final bool? stressCorrect;
  final List<IpaPhonemeScore> phonemeScores;
}

final class IpaPhonemeScore {
  const IpaPhonemeScore({
    required this.phoneme,
    this.accuracyScore,
    this.color,
  });

  final String phoneme;
  final num? accuracyScore;
  final String? color;
}
