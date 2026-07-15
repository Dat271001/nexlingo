// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exercise_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExerciseDto _$ExerciseDtoFromJson(Map<String, dynamic> json) => ExerciseDto(
      id: json['id'] as String,
      targetText: json['targetText'] as String,
      translation: json['translation'] as String?,
      difficulty: json['difficulty'] as String?,
      referenceAudioUrl: json['referenceAudioUrl'] as String?,
    );

Map<String, dynamic> _$ExerciseDtoToJson(ExerciseDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'targetText': instance.targetText,
      'translation': instance.translation,
      'difficulty': instance.difficulty,
      'referenceAudioUrl': instance.referenceAudioUrl,
    };
