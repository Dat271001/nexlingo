import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/features/pronunciation/data/data_sources/exercise_local_data_source.dart';
import 'package:nexlingo/features/pronunciation/data/dto/exercise_dto.dart';
import 'package:nexlingo/features/pronunciation/data/repositories/pronunciation_exercise_repository_impl.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/difficulty_level.dart';

class MockExerciseDataSource extends Mock implements ExerciseDataSource {}

void main() {
  late MockExerciseDataSource mockDataSource;
  late PronunciationExerciseRepositoryImpl repository;

  setUp(() {
    mockDataSource = MockExerciseDataSource();
    repository = PronunciationExerciseRepositoryImpl(mockDataSource);
  });

  group('PronunciationExerciseRepositoryImpl', () {
    group('getExercises', () {
      test(
        'returns success with exercises when data source succeeds',
        () async {
          // Arrange
          final dtos = [
            const ExerciseDto(
              id: 'ex_001',
              targetText: 'Hello World',
              translation: 'Xin chào thế giới',
              difficulty: 'beginner',
              referenceAudioUrl: 'https://example.com/audio.wav',
            ),
            const ExerciseDto(
              id: 'ex_002',
              targetText: 'Good morning',
              translation: null,
              difficulty: 'intermediate',
              referenceAudioUrl: null,
            ),
          ];
          when(
            () => mockDataSource.loadExercises(),
          ).thenAnswer((_) async => dtos);

          // Act
          final result = await repository.getExercises();

          // Assert
          expect(result.isSuccess, isTrue);
          final exercises = result.dataOrNull!;
          expect(exercises, hasLength(2));
          expect(exercises[0].id, 'ex_001');
          expect(exercises[0].targetText, 'Hello World');
          expect(exercises[0].translation, 'Xin chào thế giới');
          expect(exercises[0].difficulty, DifficultyLevel.beginner);
          expect(
            exercises[0].referenceAudioUrl,
            'https://example.com/audio.wav',
          );
          expect(exercises[1].id, 'ex_002');
          expect(exercises[1].translation, isNull);
          expect(exercises[1].referenceAudioUrl, isNull);
          verify(() => mockDataSource.loadExercises()).called(1);
        },
      );

      test('returns failure when data source throws exception', () async {
        // Arrange
        when(
          () => mockDataSource.loadExercises(),
        ).thenThrow(Exception('Failed to load'));

        // Act
        final result = await repository.getExercises();

        // Assert
        expect(result.isFailure, isTrue);
        verify(() => mockDataSource.loadExercises()).called(1);
      });
    });

    group('getExerciseById', () {
      test('returns success with exercise when found', () async {
        // Arrange
        final dtos = [
          const ExerciseDto(
            id: 'ex_001',
            targetText: 'Hello World',
            translation: null,
            difficulty: null,
            referenceAudioUrl: null,
          ),
          const ExerciseDto(
            id: 'ex_002',
            targetText: 'Good morning',
            translation: null,
            difficulty: null,
            referenceAudioUrl: null,
          ),
        ];
        when(
          () => mockDataSource.loadExercises(),
        ).thenAnswer((_) async => dtos);

        // Act
        final result = await repository.getExerciseById('ex_002');

        // Assert
        expect(result.isSuccess, isTrue);
        final exercise = result.dataOrNull!;
        expect(exercise.id, 'ex_002');
        expect(exercise.targetText, 'Good morning');
      });

      test('returns failure when exercise not found', () async {
        // Arrange
        final dtos = [
          const ExerciseDto(
            id: 'ex_001',
            targetText: 'Hello World',
            translation: null,
            difficulty: null,
            referenceAudioUrl: null,
          ),
        ];
        when(
          () => mockDataSource.loadExercises(),
        ).thenAnswer((_) async => dtos);

        // Act
        final result = await repository.getExerciseById('ex_999');

        // Assert
        expect(result.isFailure, isTrue);
        final failure = result.failureOrNull!;
        expect(failure.code, AppErrorCode.validation);
        expect(failure.message, contains('Exercise not found'));
      });

      test('returns failure when data source throws exception', () async {
        // Arrange
        when(
          () => mockDataSource.loadExercises(),
        ).thenThrow(Exception('Failed to load'));

        // Act
        final result = await repository.getExerciseById('ex_001');

        // Assert
        expect(result.isFailure, isTrue);
      });
    });
  });
}
