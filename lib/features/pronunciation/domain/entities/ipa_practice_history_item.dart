final class IpaPracticeHistoryItem {
  const IpaPracticeHistoryItem({
    required this.id,
    this.word,
    this.ipaTranscription,
    this.overallScore,
    this.fluencyScore,
    this.completenessScore,
    this.stressCorrect,
    this.scoreColor,
    this.practicedAt,
  });

  final int id;
  final String? word;
  final String? ipaTranscription;
  final num? overallScore;
  final num? fluencyScore;
  final num? completenessScore;
  final bool? stressCorrect;
  final String? scoreColor;
  final DateTime? practicedAt;
}
