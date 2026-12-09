// Original, deterministic UI cues; regenerate with `dart run tool/generate_game_sounds.dart`.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

void main() {
  for (final correct in [true, false]) {
    const rate = 22050;
    final duration = correct ? .24 : .18;
    final samples = (rate * duration).round();
    final bytes = Uint8List(44 + samples * 2);
    final data = ByteData.sublistView(bytes);
    bytes.setRange(0, 4, 'RIFF'.codeUnits);
    data.setUint32(4, bytes.length - 8, Endian.little);
    bytes.setRange(8, 16, 'WAVEfmt '.codeUnits);
    data.setUint32(16, 16, Endian.little);
    data.setUint16(20, 1, Endian.little);
    data.setUint16(22, 1, Endian.little);
    data.setUint32(24, rate, Endian.little);
    data.setUint32(28, rate * 2, Endian.little);
    data.setUint16(32, 2, Endian.little);
    data.setUint16(34, 16, Endian.little);
    bytes.setRange(36, 40, 'data'.codeUnits);
    data.setUint32(40, samples * 2, Endian.little);
    for (var i = 0; i < samples; i++) {
      final t = i / rate;
      final envelope = min(1.0, t / .012) * pow(1 - t / duration, 2);
      final tone = correct
          ? (sin(2 * pi * 660 * t) + .45 * sin(2 * pi * 990 * t)) / 1.45
          : sin(2 * pi * 330 * t);
      data.setInt16(
        44 + i * 2,
        (tone * envelope * 12000).round(),
        Endian.little,
      );
    }
    final file = File(
      'assets/audio/game_${correct ? 'correct' : 'incorrect'}.wav',
    );
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes);
  }
}
