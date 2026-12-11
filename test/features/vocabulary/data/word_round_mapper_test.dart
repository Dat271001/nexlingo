import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/vocabulary/data/word_assignment_mapper.dart';
import 'package:nexlingo/features/vocabulary/data/word_round_mapper.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_round.dart';

import '../round_fixtures.dart';

void main() {
  test(
    'playable words retain ordered types, legacy fallback and provenance',
    () {
      final json = wordsJson();
      final words = json['words'] as List;
      (words[0] as Map<String, dynamic>).addAll(<String, Object>{
        'partsOfSpeech': ['VERB', 'UNKNOWN', 'NOUN'],
        'attribution': {'partOfSpeech': 'EDITOR'},
      });
      (words[1] as Map<String, dynamic>)['partOfSpeech'] = 'NOUN';
      final mapped = WordRoundMapper.words(json).words;
      expect(mapped.first.partsOfSpeech, ['VERB', 'NOUN']);
      expect(mapped.first.attribution['partOfSpeech'], 'EDITOR');
      expect(mapped.last.partsOfSpeech, ['NOUN']);
    },
  );

  test(
    'answer awards come from answered.xpEarned, never cumulative total deltas',
    () {
      final answer = WordRoundMapper.answer({
        'answered': {...questionJson(1, answered: true), 'xpEarned': 37},
        'speedBonus': true,
        'totalXp': 8000,
        'currentStreak': 2,
        'nextQuestion': questionJson(2),
        'xpEarned': 999,
      });
      expect(answer.answered.xpEarned, 37);
      expect(answer.totalXp, 8000);
      expect(answer.speedBonus, true);
      final noAward = {...questionJson(1, answered: true)}..remove('xpEarned');
      expect(
        WordRoundMapper.question(noAward, answered: true).xpEarned,
        isNull,
      );
      expect(
        WordRoundMapper.round({
          ...roundJson(completed: true),
          'xpEarned': 123,
        }).xpEarned,
        123,
      );
    },
  );
  test('start payload preserves server identity and missing optional data', () {
    final r = WordRoundMapper.round(roundJson());
    expect(r.id, 41);
    expect(r.vocabularyId, 3);
    expect(r.score, isNull);
    expect(r.currentQuestion!.correctAnswer, isNull);
    expect(r.currentQuestion!.options.map((o) => o.key), ['A', 'B', 'C', 'D']);
    expect(r.startedAt!.hour, 10);
    expect(r.startedAt!.isUtc, isFalse);
    expect(r.answered, isEmpty);
  });
  test('all four prompt variants are typed, fill has no options', () {
    expect(
      WordRoundMapper.question(questionJson(1)).prompt,
      isA<MeaningPrompt>(),
    );
    expect(
      WordRoundMapper.question(questionJson(2)).prompt,
      isA<ListeningPrompt>(),
    );
    expect(
      WordRoundMapper.question(questionJson(3)).prompt,
      isA<ScramblePrompt>(),
    );
    final q = WordRoundMapper.question(questionJson(4));
    expect(q.prompt, isA<ContextPrompt>());
    expect(q.options, isEmpty);
  });
  test(
    'multi-word scramble groups letters and retains duplicate identities',
    () {
      final q = questionJson(3)
        ..['prompt'] = {
          'definitionVi': 'Cất cánh',
          'letters': ['t', 'a', 'k', 'e', 'o', 'f', 'f'],
          'wordLengths': [4, 3],
        };
      final p = WordRoundMapper.question(q).prompt as ScramblePrompt;
      expect(p.compose([0, 1, 2, 3, 4, 5, 6]), 'take off');
      expect(() => p.compose([0, 1, 2, 3, 4, 5, 5]), throwsArgumentError);
    },
  );
  test('word statuses and original server order are preserved', () {
    final w = WordRoundMapper.words(wordsJson());
    expect(w.words.map((w) => w.id), [3, 4]);
    expect(w.words.first.status, WordPlayStatus.inProgress);
    expect(w.words.first.lastScore, isNull);
    expect(w.nextVocabularyId, 3);
  });
  test('completed round contains server score, review and answers', () {
    final r = WordRoundMapper.round(roundJson(completed: true));
    expect(r.completed, isTrue);
    expect(r.score, 100);
    expect(r.answered.length, 4);
    expect(r.answered.first.correctAnswerText, 'Option B');
    expect(r.nextReviewAt!.hour, 10);
  });
  test('history response keeps zero-based request page', () {
    final j = {
      'currentPage': 0,
      'pageSize': 20,
      'totalPages': 2,
      'totalElements': 21,
      'content': [roundJson()],
    };
    final p = WordRoundMapper.history(j);
    expect(p.page, 0);
    expect(p.hasMore, isTrue);
    expect(p.items.first.score, isNull);
    expect(
      () => WordRoundMapper.history({...j, 'currentPage': -1}),
      throwsFormatException,
    );
  });
  test('unknown type, malformed groups and missing grade fail safely', () {
    expect(
      () =>
          WordRoundMapper.question({...questionJson(1), 'gameType': 'FUTURE'}),
      throwsFormatException,
    );
    expect(
      () => WordRoundMapper.question({
        ...questionJson(3),
        'prompt': {
          'definitionVi': 'x',
          'letters': ['a'],
          'wordLengths': [2],
        },
      }),
      throwsFormatException,
    );
    expect(
      () => WordRoundMapper.question(questionJson(1), answered: true),
      throwsFormatException,
    );
  });
  test('old submission has no invented word snapshot', () {
    final s = WordAssignmentMapper.submission({
      'submission': {'id': 7, 'assignmentId': 6, 'status': 'SUBMITTED'},
      'result': {'overallScore': 75},
    }, detail: true);
    expect(s.overallScore, 75);
    expect(s.words, isNull);
    expect(s.teacherScore, isNull);
  });
}
