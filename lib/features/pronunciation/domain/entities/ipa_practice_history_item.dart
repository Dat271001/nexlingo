import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';

final class IpaPracticeHistoryItem {
  const IpaPracticeHistoryItem({
    required this.id,
    this.exampleWordId,
    this.phonemeId,
    this.word,
    this.ipaTranscription,
    this.meaningVi,
    this.overallScore,
    this.scoreLevel,
    this.fluencyScore,
    this.completenessScore,
    this.stressCorrect,
    this.scoreColor,
    this.practicedAt,
  });

  final int id;
  final int? exampleWordId;
  final int? phonemeId;
  final String? word;
  final String? ipaTranscription;
  final String? meaningVi;
  final num? overallScore;
  final String? scoreLevel;
  final num? fluencyScore;
  final num? completenessScore;
  final bool? stressCorrect;
  final String? scoreColor;
  final DateTime? practicedAt;
}

final class IpaPracticeHistoryPage {
  const IpaPracticeHistoryPage({
    required this.currentPage,
    required this.pageSize,
    required this.totalPages,
    required this.totalElements,
    this.items = const <IpaPracticeHistoryItem>[],
  });

  final int currentPage;
  final int pageSize;
  final int totalPages;
  final int totalElements;
  final List<IpaPracticeHistoryItem> items;

  bool get hasMore => currentPage + 1 < totalPages;
}

final class IpaPracticeHistoryDetail {
  const IpaPracticeHistoryDetail({
    required this.practiceId,
    this.exampleWordId,
    this.phonemeId,
    this.phonemeSymbol,
    this.word,
    this.ipaTranscription,
    this.meaningVi,
    this.wordAudioUrl,
    this.ttsUrl,
    this.scoreColor,
    this.practicedAt,
    required this.result,
  });

  final int practiceId;
  final int? exampleWordId;
  final int? phonemeId;
  final String? phonemeSymbol;
  final String? word;
  final String? ipaTranscription;
  final String? meaningVi;
  final String? wordAudioUrl;
  final String? ttsUrl;
  final String? scoreColor;
  final DateTime? practicedAt;
  final IpaPracticeResult result;
}
