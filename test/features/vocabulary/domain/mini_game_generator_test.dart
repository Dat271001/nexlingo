import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/mini_game_question.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/use_cases/attempt_id_generator.dart';
import 'package:nexlingo/features/vocabulary/domain/use_cases/mini_game_generator.dart';

VocabularyWord word(
  int id,
  String text, {
  String? audio,
  String? meaning,
  String? example,
}) => VocabularyWord(
  id: id,
  word: text,
  audioUsUrl: audio,
  definitionVi: meaning,
  exampleSentences: [if (example != null) VocabularyExample(sentence: example)],
);

void main() {
  test(
    'scramble without a real meaning or usable image has no playable question',
    () {
      expect(
        MiniGameGenerator().generate(
          type: MiniGameType.wordScramble,
          pool: [word(1, 'cat')],
        ),
        isEmpty,
      );
    },
  );
  late MiniGameGenerator generator;
  setUp(() => generator = MiniGameGenerator(random: Random(7)));

  test('listen uses a real audio target and four distinct real choices', () {
    final pool = [
      word(1, 'cat', audio: 'https://media.test/cat.mp3'),
      word(2, ' CAT '),
      word(3, 'dog'),
      word(4, 'tree'),
      word(5, 'book'),
      word(6, 'invalid', audio: 'not a URL'),
    ];
    final questions = generator.generate(
      type: MiniGameType.listenChoose,
      pool: pool,
    );
    expect(questions, hasLength(1));
    final question = questions.single as ListenChooseQuestion;
    expect(question.target.id, 1);
    expect(question.options, hasLength(4));
    expect(
      question.options.map((w) => w.word.trim().toLowerCase()).toSet(),
      hasLength(4),
    );
    expect(question.options.every(pool.contains), isTrue);
    expect(question.options.where((w) => w.id == 1), hasLength(1));
  });

  test(
    'missing audio and insufficient distractors generate no fake questions',
    () {
      expect(
        generator.generate(
          type: MiniGameType.listenChoose,
          pool: [
            word(1, 'one'),
            word(2, 'two'),
            word(3, 'three'),
            word(4, 'four'),
          ],
        ),
        isEmpty,
      );
      expect(
        generator.generate(
          type: MiniGameType.listenChoose,
          pool: [word(1, 'one', audio: 'https://media.test/one.mp3')],
        ),
        isEmpty,
      );
    },
  );

  test('listen accepts UK audio when US URL is unusable', () {
    final questions = generator.generate(
      type: MiniGameType.listenChoose,
      pool: [
        const VocabularyWord(
          id: 1,
          word: 'one',
          audioUsUrl: ' ',
          audioUkUrl: 'https://media.test/one.mp3',
        ),
        word(2, 'two'),
        word(3, 'three'),
        word(4, 'four'),
      ],
    );
    expect(
      (questions.single as ListenChooseQuestion).audioUrl,
      'https://media.test/one.mp3',
    );
  });

  test(
    'fill blanks every case-insensitive whole-word match, not substrings',
    () {
      final pool = [
        word(1, 'cat', example: 'Cat, cat! A scatter of cats; CAT.'),
        word(2, 'dog'),
        word(3, 'tree'),
        word(4, 'book'),
      ];
      final question =
          generator.generate(type: MiniGameType.fillContext, pool: pool).single
              as FillContextQuestion;
      expect(question.sentence, '____, ____! A scatter of cats; ____.');
      expect(
        question.originalSentence,
        pool.first.exampleSentences.single.sentence,
      );
      expect(question.options.map((w) => w.id).toSet(), {1, 2, 3, 4});
    },
  );

  test(
    'fill escapes punctuation in multiword targets and does not fabricate context',
    () {
      final questions = generator.generate(
        type: MiniGameType.fillContext,
        pool: [
          word(
            1,
            'check-in',
            example: 'CHECK-IN starts. Recheck-ins do not count.',
          ),
          word(2, 'dog'),
          word(3, 'tree'),
          word(4, 'book'),
        ],
      );
      expect(
        (questions.single as FillContextQuestion).sentence,
        '____ starts. Recheck-ins do not count.',
      );
      expect(
        generator.generate(
          type: MiniGameType.fillContext,
          pool: [
            word(1, 'cat', example: 'Only scatter and cats.'),
            word(2, 'dog'),
            word(3, 'tree'),
            word(4, 'book'),
          ],
        ),
        isEmpty,
      );
    },
  );

  test(
    'scramble fixes punctuation, case and spaces while preserving all letters',
    () {
      final question =
          generator
                  .generate(
                    type: MiniGameType.wordScramble,
                    pool: [
                      word(1, "Ice-cream, don't!", meaning: 'A test phrase'),
                    ],
                  )
                  .single
              as WordScrambleQuestion;
      final remaining = List<int>.generate(question.tiles.length, (i) => i);
      final answer = <int>[];
      for (final letter in 'Icecreamdont'.split('')) {
        final index = remaining.firstWhere((i) => question.tiles[i] == letter);
        remaining.remove(index);
        answer.add(index);
      }
      expect(question.compose(answer), "Ice-cream, don't!");
      expect(
        question.compose(List.generate(question.tiles.length, (i) => i)),
        isNot(question.target.word),
      );
      expect(question.layout.whereType<String>().join(), "-, '!");
      expect(
        generator.generate(
          type: MiniGameType.wordScramble,
          pool: [word(1, '!'), word(2, 'aaa')],
        ),
        isEmpty,
      );
    },
  );

  test('matching requires three or four unique real words AND meanings', () {
    final pool = [
      word(1, 'one', meaning: 'first'),
      word(2, 'two', meaning: 'second'),
      word(3, 'three', meaning: 'third'),
      word(4, 'four', meaning: 'fourth'),
      word(5, 'ONE', meaning: 'other'),
      word(6, 'six', meaning: ' FIRST '),
      word(7, 'seven'),
    ];
    final question =
        generator.generate(type: MiniGameType.matchingFlash, pool: pool).first
            as MatchingFlashQuestion;
    expect(question.pairs, hasLength(4));
    expect(
      question.pairs.map((w) => w.word.trim().toLowerCase()).toSet(),
      hasLength(4),
    );
    expect(
      question.pairs.map((w) => w.definitionVi!.trim().toLowerCase()).toSet(),
      hasLength(4),
    );
    expect(question.meaningOrder.toSet(), question.pairs.toSet());
    expect(
      (generator
                  .generate(
                    type: MiniGameType.matchingFlash,
                    pool: pool.take(3).toList(),
                  )
                  .single
              as MatchingFlashQuestion)
          .pairs,
      hasLength(3),
    );
    expect(
      generator.generate(
        type: MiniGameType.matchingFlash,
        pool: pool.take(2).toList(),
      ),
      isEmpty,
    );
  });

  test('generation is bounded, seedable and does not mutate caller pool', () {
    final pool = List.generate(
      20,
      (i) => word(i + 1, 'word$i', meaning: 'Meaning $i'),
    );
    final before = pool.toList();
    final first = generator.generate(
      type: MiniGameType.wordScramble,
      pool: pool,
    );
    final second = MiniGameGenerator(
      random: Random(7),
    ).generate(type: MiniGameType.wordScramble, pool: pool);
    expect(first, hasLength(5));
    expect(first.map((q) => q.target.id), second.map((q) => q.target.id));
    expect(pool, before);
  });

  test('attempt IDs are unique RFC 4122 version 4 UUIDs', () {
    final ids = AttemptIdGenerator();
    final values = List.generate(200, (_) => ids.next());
    expect(values.toSet(), hasLength(200));
    final uuid = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );
    expect(values.every(uuid.hasMatch), isTrue);
  });
}
