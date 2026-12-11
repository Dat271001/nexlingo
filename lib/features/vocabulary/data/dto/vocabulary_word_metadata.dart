/// Prefer the ordered backend list. An explicit empty list remains empty.
Object? readVocabularyPartsOfSpeech(Map<dynamic, dynamic> json, String key) =>
    json[key] ?? json['partOfSpeech'];

List<String> parseVocabularyPartsOfSpeech(Object? value) {
  final values = value is List ? value : [value];
  const supported = {
    'NOUN',
    'VERB',
    'MODAL_VERB',
    'PHRASAL_VERB',
    'ADJECTIVE',
    'ADVERB',
    'PRONOUN',
    'PREPOSITION',
    'CONJUNCTION',
    'DETERMINER',
    'INTERJECTION',
    'NUMERAL',
    'PHRASE',
  };
  return List.unmodifiable(
    values
        .whereType<String>()
        .map((code) => code.trim().toUpperCase())
        .where(supported.contains),
  );
}

Map<String, String> parseVocabularyAttribution(Object? value) =>
    Map.unmodifiable({
      if (value is Map)
        for (final entry in value.entries)
          if (entry.key is String && entry.value is String)
            entry.key as String: entry.value as String,
    });
