final class IpaExampleWord {
  const IpaExampleWord({
    required this.id,
    this.word,
    this.ipaTranscription,
    this.audioUrl,
    this.ttsUrl,
  });

  final int id;
  final String? word;
  final String? ipaTranscription;
  final String? audioUrl;
  final String? ttsUrl;
}
