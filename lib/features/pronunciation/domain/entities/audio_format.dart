final class AudioFormat {
  const AudioFormat({
    required this.mimeType,
    required this.sampleRate,
    required this.channels,
    required this.bitDepth,
  });

  factory AudioFormat.standard() {
    return const AudioFormat(
      mimeType: 'audio/wav',
      sampleRate: 16000,
      channels: 1,
      bitDepth: 16,
    );
  }

  final String mimeType;
  final int sampleRate;
  final int channels;
  final int bitDepth;
}
