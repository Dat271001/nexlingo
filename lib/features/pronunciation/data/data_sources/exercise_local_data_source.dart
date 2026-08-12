import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:nexlingo/features/pronunciation/data/dto/exercise_dto.dart';

abstract interface class ExerciseDataSource {
  Future<List<ExerciseDto>> loadExercises();
}

@LazySingleton(as: ExerciseDataSource)
final class ExerciseLocalDataSource implements ExerciseDataSource {
  @override
  Future<List<ExerciseDto>> loadExercises() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/data/pronunciation_exercises.json',
      );
      final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
      return jsonList
          .map((json) => ExerciseDto.fromJson(json as Map<String, dynamic>))
          .toList();
    } on FormatException catch (e) {
      throw Exception('Failed to parse exercises JSON: ${e.message}');
    } catch (e) {
      throw Exception('Failed to load exercises asset: $e');
    }
  }
}
