import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/pronunciation/data/media/pronunciation_tts_temp_file_store.dart';

void main() {
  test('writes TTS bytes to a temporary MPEG file source', () async {
    const store = PronunciationTtsTempFileStore();

    final result = await store.writeMpegBytes(
      cacheKey: 'word-cat-male',
      bytes: <int>[0x49, 0x44, 0x33],
    );

    final source = result.dataOrNull;
    expect(source, isNotNull);
    expect(source!.isTemporaryFile, isTrue);
    expect(source.location, endsWith('.mp3'));
    expect(File(source.location).existsSync(), isTrue);

    await store.delete(source);
    expect(File(source.location).existsSync(), isFalse);
  });
}
