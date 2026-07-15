// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'probabilities_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProbabilitiesResponseDto _$ProbabilitiesResponseDtoFromJson(
        Map<String, dynamic> json) =>
    ProbabilitiesResponseDto(
      wrong: (json['WRONG'] as num).toDouble(),
      nearlyCorrect: (json['NEARLY_CORRECT'] as num).toDouble(),
      correct: (json['CORRECT'] as num).toDouble(),
    );

Map<String, dynamic> _$ProbabilitiesResponseDtoToJson(
        ProbabilitiesResponseDto instance) =>
    <String, dynamic>{
      'WRONG': instance.wrong,
      'NEARLY_CORRECT': instance.nearlyCorrect,
      'CORRECT': instance.correct,
    };
