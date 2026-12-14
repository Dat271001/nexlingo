import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_example_word.dart';

final class IpaPhoneme {
  const IpaPhoneme({
    required this.id,
    required this.symbol,
    required this.type,
    required this.name,
    this.isCommonVietnameseError,
    this.audioMaleUrl,
    this.audioFemaleUrl,
    this.cefrIntroLevel,
  });

  final int id;
  final String symbol;
  final IpaPhonemeTypeValue type;
  final BackendLocalizedText name;
  final bool? isCommonVietnameseError;
  final String? audioMaleUrl;
  final String? audioFemaleUrl;
  final IpaCefrLevelValue? cefrIntroLevel;
}

final class IpaPhonemeDetail {
  const IpaPhonemeDetail({
    required this.phoneme,
    required this.examples,
    this.audioMaleTtsUrl,
    this.audioFemaleTtsUrl,
    this.videoMouthUrl,
    this.pronunciationTip,
  });

  final IpaPhoneme phoneme;
  final List<IpaExampleWord> examples;
  final String? audioMaleTtsUrl;
  final String? audioFemaleTtsUrl;
  final String? videoMouthUrl;
  final BackendLocalizedText? pronunciationTip;
}

final class IpaPracticeTarget {
  const IpaPracticeTarget({required this.phonemeId, required this.exampleWord});

  final int phonemeId;
  final IpaExampleWord exampleWord;
}
