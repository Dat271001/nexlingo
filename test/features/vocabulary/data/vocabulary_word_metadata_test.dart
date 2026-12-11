import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/vocabulary/data/dto/vocabulary_dtos.dart';

void main() {
  const codes = [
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
  ];

  test(
    'catalog and due DTOs preserve all supported codes in backend order',
    () {
      final ordered = codes.reversed.toList();
      final json = <String, dynamic>{
        'partsOfSpeech': ordered,
        'partOfSpeech': 'NOUN',
        'attribution': {'partOfSpeech': 'WIKTIONARY', 'definitionVi': 'EDITOR'},
      };
      final word = VocabularyWordDto.fromJson(json);
      final due = VocabularyDueWordDto.fromJson(json);
      expect(word.partsOfSpeech, ordered);
      expect(due.partsOfSpeech, ordered);
      expect(word.attribution['partOfSpeech'], 'WIKTIONARY');
      expect(due.attribution, word.attribution);
      expect(word.toJson()['partsOfSpeech'], ordered);
      expect(due.toJson()['partsOfSpeech'], ordered);
      expect(word.toJson().containsKey('partOfSpeech'), false);
      expect(
        VocabularyWordDto.fromJson(word.toJson()).attribution,
        word.attribution,
      );
    },
  );

  final cases = <(Map<String, dynamic>, List<String>)>[
    ({}, []),
    ({'partsOfSpeech': null}, []),
    ({'partsOfSpeech': <String>[], 'partOfSpeech': 'VERB'}, []),
    ({'partOfSpeech': 'NOUN'}, ['NOUN']),
    ({'partsOfSpeech': null, 'partOfSpeech': ' verb '}, ['VERB']),
    (
      {
        'partsOfSpeech': ['PHRASAL_VERB', 'FUTURE', null, 4, 'NOUN'],
      },
      ['PHRASAL_VERB', 'NOUN'],
    ),
    (
      {
        'partsOfSpeech': ['FUTURE'],
        'partOfSpeech': 'NOUN',
      },
      [],
    ),
    ({'partsOfSpeech': 7, 'partOfSpeech': false}, []),
    (
      {
        'attribution': {'partOfSpeech': 'NOUN'},
      },
      [],
    ),
  ];
  for (var i = 0; i < cases.length; i++) {
    final (json, expected) = cases[i];
    test('safe optional and legacy word metadata case $i', () {
      expect(VocabularyWordDto.fromJson(json).partsOfSpeech, expected);
      expect(VocabularyDueWordDto.fromJson(json).partsOfSpeech, expected);
    });
  }

  for (final attribution in [
    null,
    <String>[],
    1,
    {'partOfSpeech': null},
  ]) {
    test('invalid optional attribution is ignored: $attribution', () {
      expect(
        VocabularyWordDto.fromJson({'attribution': attribution}).attribution,
        isEmpty,
      );
    });
  }
}
