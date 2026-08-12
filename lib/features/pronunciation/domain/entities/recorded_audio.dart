import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';

final class RecordedAudio {
  const RecordedAudio({
    required this.filePath,
    required this.duration,
    required this.format,
  });

  final String filePath;
  final Duration duration;
  final AudioFormat format;
}
