final class IpaMinimalPair {
  const IpaMinimalPair({
    required this.id,
    this.title,
    this.description,
    this.phoneme1Id,
    this.phoneme1Symbol,
    this.word1,
    this.ipa1,
    this.audio1Url,
    this.phoneme2Id,
    this.phoneme2Symbol,
    this.word2,
    this.ipa2,
    this.audio2Url,
  });

  final int id;
  final String? title;
  final String? description;
  final int? phoneme1Id;
  final String? phoneme1Symbol;
  final String? word1;
  final String? ipa1;
  final String? audio1Url;
  final int? phoneme2Id;
  final String? phoneme2Symbol;
  final String? word2;
  final String? ipa2;
  final String? audio2Url;
}
