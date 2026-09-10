import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';

final class IpaMasterySummary {
  const IpaMasterySummary({
    this.totalPhonemes,
    this.masteredCount,
    this.learningCount,
    this.needsPracticeCount,
    this.unlearnedCount,
    this.overallMasteryPercent,
    required this.phonemes,
  });

  final int? totalPhonemes;
  final int? masteredCount;
  final int? learningCount;
  final int? needsPracticeCount;
  final int? unlearnedCount;
  final num? overallMasteryPercent;
  final List<IpaPhonemeMastery> phonemes;
}

final class IpaPhonemeMastery {
  const IpaPhonemeMastery({
    required this.id,
    required this.symbol,
    required this.status,
    this.name,
    this.type,
    this.averageScore,
    this.maxScore,
    this.practiceCount,
    this.isCommonVietnameseError,
  });

  final int id;
  final String symbol;
  final IpaMasteryStatusValue status;
  final BackendLocalizedText? name;
  final IpaPhonemeTypeValue? type;
  final num? averageScore;
  final num? maxScore;
  final int? practiceCount;
  final bool? isCommonVietnameseError;
}
