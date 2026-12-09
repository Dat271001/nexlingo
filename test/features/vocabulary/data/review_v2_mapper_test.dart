import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/vocabulary/data/dto/review_mapper.dart';
import 'package:nexlingo/features/vocabulary/data/dto/vocabulary_dtos.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/vocabulary_cache_codecs.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import '../review_v2_fixtures.dart';

void main() {
  for (final type in reviewTypes) {
    test('decodes $type without revealing an answer', () {
      final e = ReviewMapper.exercise(reviewExerciseJson(type));
      expect(e.supported, isTrue);
      expect(e.result, isNull);
      expect(e.position, 1);
    });
  }
  test('unknown and malformed exercises fail closed without skipping', () {
    expect(
      ReviewMapper.exercise(reviewExerciseJson('FUTURE')).supported,
      isFalse,
    );
    expect(
      ReviewMapper.exercise({
        ...reviewExerciseJson('MATCH_PAIRS'),
        'question': {'words': 'bad'},
      }).supported,
      isFalse,
    );
    expect(ReviewMapper.status('FUTURE'), VocabularyStatus.unknown);
    expect(ReviewMapper.status('PROFICIENT'), VocabularyStatus.proficient);
  });
  test('resumed results, hints and legacy rating decode', () {
    final e = ReviewMapper.exercise(
      reviewExerciseJson('DICTATION', answered: true),
    );
    expect(e.result!.answer, 'harvest');
    expect(e.result!.correct, isTrue);
    expect(
      ReviewMapper.hint({
        'firstLetter': 'h',
        'wordLengths': [7],
      }).wordLengths,
      [7],
    );
    expect(
      ReviewMapper.hint({
        'removedKeys': ['A', 'C'],
      }).removedKeys,
      ['A', 'C'],
    );
    expect(
      ReviewMapper.answer({...reviewAnswerJson(), 'rating': 'FAIR'}).rating,
      ReviewRating.fair,
    );
    expect(ReviewMapper.answer(reviewAnswerJson()).nextPosition, isNull);
    expect(ReviewMapper.answer(reviewAnswerJson()).wordResults, isEmpty);
  });
  test('summary and history retain authoritative numbers', () {
    final s = ReviewMapper.summary({
      ...reviewSummaryJson(),
      'unfinishedWords': 2,
      'levelDowns': 1,
    });
    expect(s.unfinishedWords, 2);
    expect(s.levelDowns, 1);
    final h = ReviewMapper.history(reviewHistoryJson());
    expect(h.status, VocabularyStatus.proficient);
    expect(h.recallPct, 82);
    expect(h.answers.single.rating, ReviewRating.fair);
    expect(
      ReviewMapper.history({
        ...reviewHistoryJson(),
        'recallPct': 'bad',
      }).recallPct,
      isNull,
    );
  });
  test(
    'inclusive mastery and backward-compatible cache never double count',
    () {
      const s = VocabularySummary(
        total: 20,
        masteredCount: 8,
        proficientCount: 3,
      );
      expect(s.masteredCount, 8);
      expect(s.masteredOnlyCount, 5);
      final cached = VocabularyCacheCodecs.summary.decode(
        VocabularyCacheCodecs.summary.encode(s),
      );
      expect(cached.proficientCount, 3);
      expect(
        VocabularyCacheCodecs.summary.decode([
          20,
          1,
          2,
          3,
          8,
          2,
        ]).proficientCount,
        isNull,
      );
      expect(
        VocabularySummaryDto.fromJson({'proficientCount': 3}).proficientCount,
        3,
      );
      expect(
        const VocabularySummary(
          masteredCount: 1,
          proficientCount: 2,
        ).masteredOnlyCount,
        isNull,
      );
    },
  );
  test('duplicate positions cannot replace server ordering', () {
    expect(
      () => ReviewMapper.session(
        reviewSessionJson(
          exercises: [
            reviewExerciseJson('DICTATION'),
            reviewExerciseJson('DICTATION'),
          ],
        ),
      ),
      throwsFormatException,
    );
    final s = ReviewMapper.session(
      reviewSessionJson(
        position: 7,
        exercises: [
          reviewExerciseJson('DICTATION', position: 7),
          reviewExerciseJson('DICTATION', position: 2),
        ],
      ),
    );
    expect(s.exercises.map((e) => e.position), [7, 2]);
  });
}
