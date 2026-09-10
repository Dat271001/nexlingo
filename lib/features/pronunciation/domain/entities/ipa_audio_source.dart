final class PlayableAudioSource {
  const PlayableAudioSource.url(this.location)
    : isTemporaryFile = false,
      isUnavailable = false;

  const PlayableAudioSource.file(this.location, {required this.isTemporaryFile})
    : isUnavailable = false;

  const PlayableAudioSource.unavailable()
    : location = '',
      isTemporaryFile = false,
      isUnavailable = true;

  final String location;
  final bool isTemporaryFile;
  final bool isUnavailable;
}

enum PronunciationAudioVoice { male, female }

enum PronunciationAudioTargetType { phoneme, exampleWord, ttsWord }

final class PronunciationAudioRequest {
  const PronunciationAudioRequest({
    required this.targetType,
    required this.text,
    this.directUrl,
    this.ttsUrl,
    this.voice = PronunciationAudioVoice.male,
  });

  final PronunciationAudioTargetType targetType;
  final String? text;
  final String? directUrl;
  final String? ttsUrl;
  final PronunciationAudioVoice voice;
}
