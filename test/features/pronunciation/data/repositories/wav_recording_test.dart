import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/repositories/wav_recording.dart';

Uint8List testWav({bool extraChunks = false, int rate = 16000}) {
  final extra = extraChunks ? 14 : 0;
  final bytes = Uint8List(48 + extra);
  final header = ByteData.sublistView(bytes);
  bytes.setRange(0, 4, 'RIFF'.codeUnits);
  header.setUint32(4, bytes.length - 8, Endian.little);
  bytes.setRange(8, 12, 'WAVE'.codeUnits);
  if (extraChunks) {
    bytes.setRange(12, 16, 'JUNK'.codeUnits);
    header.setUint32(16, 5, Endian.little);
  }
  bytes.setRange(12 + extra, 16 + extra, 'fmt '.codeUnits);
  header.setUint32(16 + extra, 16, Endian.little);
  header.setUint16(20 + extra, 1, Endian.little);
  header.setUint16(22 + extra, 1, Endian.little);
  header.setUint32(24 + extra, rate, Endian.little);
  header.setUint32(28 + extra, rate * 2, Endian.little);
  header.setUint16(32 + extra, 2, Endian.little);
  header.setUint16(34 + extra, 16, Endian.little);
  bytes.setRange(36 + extra, 40 + extra, 'data'.codeUnits);
  header.setUint32(40 + extra, 4, Endian.little);
  bytes.setRange(44 + extra, 48 + extra, [42, 0, 10, 0]);
  return bytes;
}

void main() {
  test('keeps Android PCM unchanged, removes padded native chunks', () {
    final android = testWav();
    expect(normalizeWavRecording(android).bytes, same(android));
    expect(normalizeWavRecording(testWav(extraChunks: true)).bytes, android);
  });

  test('reports actual native sample rate for backend normalization', () {
    final result = normalizeWavRecording(
      testWav(extraChunks: true, rate: 48000),
    );
    expect(result.format.sampleRate, 48000);
    expect(result.format.mimeType, 'audio/wav');
    expect(result.bytes, testWav(rate: 48000));
  });

  test('rejects unfinished, truncated, oversized chunks and non-PCM', () {
    for (final offset in [4, 16, 20, 32, 40]) {
      final bytes = testWav();
      ByteData.sublistView(bytes).setUint32(offset, 0xffffffff, Endian.little);
      expect(() => normalizeWavRecording(bytes), throwsFormatException);
    }
    expect(
      () => normalizeWavRecording(Uint8List.sublistView(testWav(), 0, 47)),
      throwsFormatException,
    );
  });
}
