import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_audio_quality.dart';

part 'pronunciation_audio_quality_dto.freezed.dart';
part 'pronunciation_audio_quality_dto.g.dart';

@freezed
abstract class AudioQualityResponseDto with _$AudioQualityResponseDto {
  const factory AudioQualityResponseDto({
    required String version,
    required String status,
    required int durationMs,
    required int sampleRate,
    required int sampleCount,
    required double peakAmplitude,
    required double rmsEnergy,
    required double nonSilentFrameRatio,
    required double detectedSpeechRatio,
    required bool speechDetected,
  }) = _AudioQualityResponseDto;

  const AudioQualityResponseDto._();

  factory AudioQualityResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AudioQualityResponseDtoFromJson(json);

  PronunciationAudioQuality toEntity() {
    return PronunciationAudioQuality(
      version: version,
      status: AudioQualityStatus.fromApiString(status),
      durationMs: durationMs,
      sampleRate: sampleRate,
      sampleCount: sampleCount,
      peakAmplitude: peakAmplitude,
      rmsEnergy: rmsEnergy,
      nonSilentFrameRatio: nonSilentFrameRatio,
      detectedSpeechRatio: detectedSpeechRatio,
      speechDetected: speechDetected,
    );
  }
}
