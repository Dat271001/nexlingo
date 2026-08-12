// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pronunciation_audio_quality_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AudioQualityResponseDto _$AudioQualityResponseDtoFromJson(
  Map<String, dynamic> json,
) => _AudioQualityResponseDto(
  version: json['version'] as String,
  status: json['status'] as String,
  durationMs: (json['durationMs'] as num).toInt(),
  sampleRate: (json['sampleRate'] as num).toInt(),
  sampleCount: (json['sampleCount'] as num).toInt(),
  peakAmplitude: (json['peakAmplitude'] as num).toDouble(),
  rmsEnergy: (json['rmsEnergy'] as num).toDouble(),
  nonSilentFrameRatio: (json['nonSilentFrameRatio'] as num).toDouble(),
  detectedSpeechRatio: (json['detectedSpeechRatio'] as num).toDouble(),
  speechDetected: json['speechDetected'] as bool,
);

Map<String, dynamic> _$AudioQualityResponseDtoToJson(
  _AudioQualityResponseDto instance,
) => <String, dynamic>{
  'version': instance.version,
  'status': instance.status,
  'durationMs': instance.durationMs,
  'sampleRate': instance.sampleRate,
  'sampleCount': instance.sampleCount,
  'peakAmplitude': instance.peakAmplitude,
  'rmsEnergy': instance.rmsEnergy,
  'nonSilentFrameRatio': instance.nonSilentFrameRatio,
  'detectedSpeechRatio': instance.detectedSpeechRatio,
  'speechDetected': instance.speechDetected,
};
