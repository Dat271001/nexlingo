enum AudioQualityStatus {
  validSpeech,
  tooShort,
  silence,
  lowVolume,
  insufficientSpeech,
  invalidAudio;

  static AudioQualityStatus fromApiString(String? value) {
    return switch (value?.toUpperCase()) {
      'VALID_SPEECH' => AudioQualityStatus.validSpeech,
      'TOO_SHORT' => AudioQualityStatus.tooShort,
      'SILENCE' => AudioQualityStatus.silence,
      'LOW_VOLUME' => AudioQualityStatus.lowVolume,
      'INSUFFICIENT_SPEECH' => AudioQualityStatus.insufficientSpeech,
      'INVALID_AUDIO' => AudioQualityStatus.invalidAudio,
      _ => AudioQualityStatus.invalidAudio,
    };
  }

  String toApiString() {
    return switch (this) {
      AudioQualityStatus.validSpeech => 'VALID_SPEECH',
      AudioQualityStatus.tooShort => 'TOO_SHORT',
      AudioQualityStatus.silence => 'SILENCE',
      AudioQualityStatus.lowVolume => 'LOW_VOLUME',
      AudioQualityStatus.insufficientSpeech => 'INSUFFICIENT_SPEECH',
      AudioQualityStatus.invalidAudio => 'INVALID_AUDIO',
    };
  }
}

final class PronunciationAudioQuality {
  const PronunciationAudioQuality({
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

  final String version;
  final AudioQualityStatus status;
  final int durationMs;
  final int sampleRate;
  final int sampleCount;
  final double peakAmplitude;
  final double rmsEnergy;
  final double nonSilentFrameRatio;
  final double detectedSpeechRatio;
  final bool speechDetected;
}
