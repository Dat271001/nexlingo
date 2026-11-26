/// Server-owned assessment evidence; scores are not answer accuracy.
final class AssessmentSkillResult {
  const AssessmentSkillResult({
    this.cefr,
    this.score,
    this.ability,
    this.posteriorSd,
    this.cefrProbabilities,
    this.answeredCount,
  });

  final String? cefr;
  final int? score;
  final double? ability, posteriorSd;
  final Map<String, double>? cefrProbabilities;
  final int? answeredCount;

  double? get estimatedProbability {
    final probability = cefrProbabilities?[cefr];
    return probability != null &&
            probability.isFinite &&
            probability >= 0 &&
            probability <= 1
        ? probability
        : null;
  }
}
