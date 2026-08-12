import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/data_sources/exercise_local_data_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ExerciseLocalDataSource', () {
    late ExerciseLocalDataSource dataSource;

    setUp(() {
      dataSource = ExerciseLocalDataSource();
    });

    test('loads and parses exercises from JSON asset', () async {
      // This test uses the actual asset file
      final exercises = await dataSource.loadExercises();

      expect(exercises, isNotEmpty);
      expect(exercises.first.id, isNotNull);
      expect(exercises.first.targetText, isNotEmpty);
    });

    test('all exercises have required fields', () async {
      final exercises = await dataSource.loadExercises();

      for (final exercise in exercises) {
        expect(exercise.id, isNotEmpty, reason: 'Exercise must have ID');
        expect(
          exercise.targetText,
          isNotEmpty,
          reason: 'Exercise must have target text',
        );
      }
    });

    test('handles optional fields correctly', () async {
      final exercises = await dataSource.loadExercises();

      // Check that some exercises have optional fields
      final withTranslation = exercises
          .where((e) => e.translation != null)
          .toList();
      final withDifficulty = exercises
          .where((e) => e.difficulty != null)
          .toList();
      final withoutTranslation = exercises
          .where((e) => e.translation == null)
          .toList();

      expect(withTranslation, isNotEmpty);
      expect(withDifficulty, isNotEmpty);
      expect(withoutTranslation, isNotEmpty);
    });
  });
}
