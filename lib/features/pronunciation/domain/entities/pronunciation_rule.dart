import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';

final class PronunciationRule {
  const PronunciationRule({
    required this.id,
    required this.category,
    required this.title,
    this.summary,
    this.orderIndex,
  });

  final int id;
  final PronunciationRuleCategoryValue category;
  final BackendLocalizedText title;
  final BackendLocalizedText? summary;
  final int? orderIndex;
}

final class PronunciationRuleDetail {
  const PronunciationRuleDetail({
    required this.id,
    required this.category,
    required this.title,
    this.summary,
    this.contentMarkdown,
    this.examples = const <PronunciationRuleExample>[],
    this.orderIndex,
  });

  final int id;
  final PronunciationRuleCategoryValue category;
  final BackendLocalizedText title;
  final BackendLocalizedText? summary;
  final String? contentMarkdown;
  final List<PronunciationRuleExample> examples;
  final int? orderIndex;
}

final class PronunciationRuleExample {
  const PronunciationRuleExample({
    this.word,
    this.ipa,
    this.meaning,
    this.audioUrl,
  });

  final String? word;
  final String? ipa;
  final String? meaning;
  final String? audioUrl;
}
