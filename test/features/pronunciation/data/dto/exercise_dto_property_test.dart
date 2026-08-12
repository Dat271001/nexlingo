import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/dto/exercise_dto.dart';

void main() {
  group('ExerciseDto Property Tests', () {
    test('Property 1: Exercise Data Source Round Trip', () {
      // Property: fromJson(toJson(dto)) == dto
      final testCases = [
        const ExerciseDto(
          id: 'ex001',
          targetText: 'Hello world',
          translation: 'Xin chào thế giới',
          difficulty: 'beginner',
          referenceAudioUrl: 'https://example.com/audio.mp3',
        ),
        const ExerciseDto(id: 'ex002', targetText: 'Good morning'),
        const ExerciseDto(
          id: 'ex003',
          targetText: 'I think this is good',
          difficulty: 'intermediate',
        ),
      ];

      for (final dto in testCases) {
        for (var i = 0; i < 100; i++) {
          final json = dto.toJson();
          final roundTripped = ExerciseDto.fromJson(json);

          expect(roundTripped.id, equals(dto.id), reason: 'Iteration $i');
          expect(
            roundTripped.targetText,
            equals(dto.targetText),
            reason: 'Iteration $i',
          );
          expect(
            roundTripped.translation,
            equals(dto.translation),
            reason: 'Iteration $i',
          );
          expect(
            roundTripped.difficulty,
            equals(dto.difficulty),
            reason: 'Iteration $i',
          );
          expect(
            roundTripped.referenceAudioUrl,
            equals(dto.referenceAudioUrl),
            reason: 'Iteration $i',
          );
        }
      }
    });

    test(
      'Property 1: Exercise Data Source Round Trip - entity conversion preserves data',
      () {
        // Property: toEntity preserves essential data
        final testCases = [
          const ExerciseDto(
            id: 'ex001',
            targetText: 'Hello',
            translation: 'Xin chào',
            difficulty: 'beginner',
            referenceAudioUrl: 'https://example.com/audio.mp3',
          ),
          const ExerciseDto(id: 'ex002', targetText: 'Goodbye'),
        ];

        for (final dto in testCases) {
          for (var i = 0; i < 100; i++) {
            final entity = dto.toEntity();

            expect(entity.id, equals(dto.id), reason: 'Iteration $i');
            expect(
              entity.targetText,
              equals(dto.targetText),
              reason: 'Iteration $i',
            );
            expect(
              entity.translation,
              equals(dto.translation),
              reason: 'Iteration $i',
            );
            expect(
              entity.referenceAudioUrl,
              equals(dto.referenceAudioUrl),
              reason: 'Iteration $i',
            );
          }
        }
      },
    );
  });
}
