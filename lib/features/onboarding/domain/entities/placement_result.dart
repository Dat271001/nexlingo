final class PlacementResult {
  const PlacementResult({
    required this.cefrLevel,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.vocabScore,
    required this.grammarScore,
    required this.readingScore,
    required this.listeningScore,
    required this.pronunciationScore,
    required this.radarChartData,
    required this.message,
    required this.cefrDescription,
    required this.strengths,
    required this.weaknesses,
    required this.roadmapGenerated,
    required this.suggestedModules,
    required this.diagnosticTips,
  });

  final String? cefrLevel;
  final int? totalQuestions;
  final int? correctAnswers;
  final int? vocabScore;
  final int? grammarScore;
  final int? readingScore;
  final int? listeningScore;
  final int? pronunciationScore;
  final Map<String, int> radarChartData;
  final String? message;
  final String? cefrDescription;
  final List<String> strengths;
  final List<String> weaknesses;
  final bool roadmapGenerated;
  final List<String> suggestedModules;
  final List<String> diagnosticTips;
}
