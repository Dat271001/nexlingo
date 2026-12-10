import 'dart:typed_data';

import '../../domain/entities/audio_format.dart';

/// Reads finalized PCM WAV chunks rather than assuming a 44-byte native header.
({Uint8List bytes, AudioFormat format}) normalizeWavRecording(Uint8List bytes) {
  Never invalid() => throw const FormatException('Invalid finalized PCM WAV');
  if (bytes.length < 44) invalid();
  final source = ByteData.sublistView(bytes);
  bool tag(int at, String name) {
    for (var i = 0; i < 4; i++) {
      if (bytes[at + i] != name.codeUnitAt(i)) return false;
    }
    return true;
  }

  if (!tag(0, 'RIFF') ||
      !tag(8, 'WAVE') ||
      source.getUint32(4, Endian.little) + 8 != bytes.length) {
    invalid();
  }
  int? formatAt, dataAt, dataLength;
  for (var pos = 12; pos < bytes.length;) {
    if (pos + 8 > bytes.length) invalid();
    final size = source.getUint32(pos + 4, Endian.little);
    final next = pos + 8 + size + (size & 1);
    if (next > bytes.length) invalid();
    if (tag(pos, 'fmt ')) {
      if (formatAt != null || size < 16) invalid();
      formatAt = pos + 8;
    } else if (tag(pos, 'data')) {
      if (dataAt != null || size == 0) invalid();
      dataAt = pos + 8;
      dataLength = size;
    }
    pos = next;
  }
  if (formatAt == null || dataAt == null || dataLength == null) invalid();
  final codec = source.getUint16(formatAt, Endian.little);
  final channels = source.getUint16(formatAt + 2, Endian.little);
  final sampleRate = source.getUint32(formatAt + 4, Endian.little);
  final align = source.getUint16(formatAt + 12, Endian.little);
  final bits = source.getUint16(formatAt + 14, Endian.little);
  if (codec != 1 ||
      bits != 16 ||
      channels < 1 ||
      channels > 2 ||
      sampleRate < 8000 ||
      sampleRate > 96000 ||
      align != channels * 2 ||
      source.getUint32(formatAt + 8, Endian.little) != sampleRate * align ||
      dataLength % align != 0) {
    invalid();
  }
  final format = AudioFormat(
    mimeType: 'audio/wav',
    sampleRate: sampleRate,
    channels: channels,
    bitDepth: bits,
  );
  if (formatAt == 20 && dataAt == 44 && bytes.length == 44 + dataLength) {
    return (bytes: bytes, format: format);
  }
  final out = Uint8List(44 + dataLength);
  final header = ByteData.sublistView(out);
  out.setRange(0, 4, 'RIFF'.codeUnits);
  header.setUint32(4, out.length - 8, Endian.little);
  out.setRange(8, 16, 'WAVEfmt '.codeUnits);
  header.setUint32(16, 16, Endian.little);
  header.setUint16(20, 1, Endian.little);
  header.setUint16(22, channels, Endian.little);
  header.setUint32(24, sampleRate, Endian.little);
  header.setUint32(28, sampleRate * align, Endian.little);
  header.setUint16(32, align, Endian.little);
  header.setUint16(34, bits, Endian.little);
  out.setRange(36, 40, 'data'.codeUnits);
  header.setUint32(40, dataLength, Endian.little);
  out.setRange(44, out.length, bytes, dataAt);
  return (bytes: out, format: format);
}
