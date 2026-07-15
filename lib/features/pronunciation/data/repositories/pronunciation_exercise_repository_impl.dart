import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/data/data_sources/exercise_local_data_source.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_exercise_repository.dart';

@LazySingleton(as: PronunciationExerciseRepository)
final class PronunciationExerciseRepositoryImpl
    implements PronunciationExerciseRepository {
  const PronunciationExerciseRepositoryImpl(this._localDataSource);

  final ExerciseLocalDataSource _localDataSource;

  @override
  Future<Result<List<PronunciationExercise>>> getExercises() async {
    try {
      final dtos = await _localDataSource.loadExercises();
      final exercises = dtos.map((dto) => dto.toEntity()).toList();
      return Result.success(exercises);
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  @override
  Future<Result<PronunciationExercise>> getExerciseById(String id) async {
    try {
      final exercises = await getExercises();
      return exercises.fold(
        onSuccess: (list) {
          final exercise = list.where((e) => e.id == id).firstOrNull;
          if (exercise == null) {
            return Result.failure(
              AppFailure(
                code: AppErrorCode.validation,
                message: 'Exercise not found: $id',
              ),
            );
          }
          return Result.success(exercise);
        },
        onFailure: (failure) => Result.failure(failure),
      );
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }
}
