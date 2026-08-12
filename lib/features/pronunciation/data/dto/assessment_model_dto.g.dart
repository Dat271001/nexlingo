// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assessment_model_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AssessmentModelDto _$AssessmentModelDtoFromJson(Map<String, dynamic> json) =>
    _AssessmentModelDto(
      name: json['name'] as String,
      version: json['version'] as String,
      dataFreezeVersion: json['dataFreezeVersion'] as String,
      scoreMappingVersion: json['scoreMappingVersion'] as String,
    );

Map<String, dynamic> _$AssessmentModelDtoToJson(_AssessmentModelDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'version': instance.version,
      'dataFreezeVersion': instance.dataFreezeVersion,
      'scoreMappingVersion': instance.scoreMappingVersion,
    };
