import 'package:json_annotation/json_annotation.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_audio_quality.dart';

part 'pronunciation_audio_quality_dto.g.dart';

@JsonSerializable()
final class AudioQualityResponseDto {
  const AudioQualityResponseDto({
    required this.version,
    required this.status,
    required this.durationMs,
    required this.sampleRate,
    required this.sampleCount,
    required this.peakAmplitude,
    required this.rmsEnergy,
    required this.nonSilentFrameRatio,
    required this.detectedSpeechRatio,
    required this.speechDetected,
  });

  factory AudioQualityResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AudioQualityResponseDtoFromJson(json);

  final String version;
  final String status;
  final int durationMs;
  final int sampleRate;
  final int sampleCount;
  final double peakAmplitude;
  final double rmsEnergy;
  final double nonSilentFrameRatio;
  final double detectedSpeechRatio;
  final bool speechDetected;

  Map<String, dynamic> toJson() => _$AudioQualityResponseDtoToJson(this);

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
