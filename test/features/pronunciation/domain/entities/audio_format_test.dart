import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';

void main() {
  group('AudioFormat', () {
    test('standard factory creates WAV 16kHz mono 16-bit format', () {
      final format = AudioFormat.standard();

      expect(format.mimeType, equals('audio/wav'));
      expect(format.sampleRate, equals(16000));
      expect(format.channels, equals(1));
      expect(format.bitDepth, equals(16));
    });

    test('creates custom format', () {
      const format = AudioFormat(
        mimeType: 'audio/mp3',
        sampleRate: 44100,
        channels: 2,
        bitDepth: 24,
      );

      expect(format.mimeType, equals('audio/mp3'));
      expect(format.sampleRate, equals(44100));
      expect(format.channels, equals(2));
      expect(format.bitDepth, equals(24));
    });
  });
}
