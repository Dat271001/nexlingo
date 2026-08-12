import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/dto/exercise_dto.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/difficulty_level.dart';

void main() {
  group('ExerciseDto', () {
    test('parses valid JSON with all fields', () {
      final json = {
        'id': 'ex001',
        'targetText': 'I think this is good',
        'translation': 'Tôi nghĩ điều này tốt',
        'difficulty': 'intermediate',
        'referenceAudioUrl': 'https://example.com/audio.mp3',
      };

      final dto = ExerciseDto.fromJson(json);

      expect(dto.id, equals('ex001'));
      expect(dto.targetText, equals('I think this is good'));
      expect(dto.translation, equals('Tôi nghĩ điều này tốt'));
      expect(dto.difficulty, equals('intermediate'));
      expect(dto.referenceAudioUrl, equals('https://example.com/audio.mp3'));
    });

    test('handles optional fields as null', () {
      final json = {'id': 'ex001', 'targetText': 'Hello'};

      final dto = ExerciseDto.fromJson(json);

      expect(dto.translation, isNull);
      expect(dto.difficulty, isNull);
      expect(dto.referenceAudioUrl, isNull);
    });

    test('toEntity maps beginner difficulty correctly', () {
      final json = {
        'id': 'ex001',
        'targetText': 'Hello',
        'difficulty': 'beginner',
      };

      final entity = ExerciseDto.fromJson(json).toEntity();

      expect(entity.difficulty, equals(DifficultyLevel.beginner));
    });

    test('toEntity maps intermediate difficulty correctly', () {
      final json = {
        'id': 'ex001',
        'targetText': 'Hello',
        'difficulty': 'intermediate',
      };

      final entity = ExerciseDto.fromJson(json).toEntity();

      expect(entity.difficulty, equals(DifficultyLevel.intermediate));
    });

    test('toEntity maps advanced difficulty correctly', () {
      final json = {
        'id': 'ex001',
        'targetText': 'Hello',
        'difficulty': 'advanced',
      };

      final entity = ExerciseDto.fromJson(json).toEntity();

      expect(entity.difficulty, equals(DifficultyLevel.advanced));
    });

    test('toEntity handles null difficulty', () {
      final json = {'id': 'ex001', 'targetText': 'Hello'};

      final entity = ExerciseDto.fromJson(json).toEntity();

      expect(entity.difficulty, isNull);
    });

    test('toEntity preserves all fields', () {
      final json = {
        'id': 'ex001',
        'targetText': 'I think this is good',
        'translation': 'Tôi nghĩ điều này tốt',
        'difficulty': 'intermediate',
        'referenceAudioUrl': 'https://example.com/audio.mp3',
      };

      final entity = ExerciseDto.fromJson(json).toEntity();

      expect(entity.id, equals('ex001'));
      expect(entity.targetText, equals('I think this is good'));
      expect(entity.translation, equals('Tôi nghĩ điều này tốt'));
      expect(entity.difficulty, equals(DifficultyLevel.intermediate));
      expect(entity.referenceAudioUrl, equals('https://example.com/audio.mp3'));
    });
  });
}
