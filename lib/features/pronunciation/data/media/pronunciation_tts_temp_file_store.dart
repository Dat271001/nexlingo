import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:nexlingo/core/error/exception_mapper.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_audio_source.dart';

@lazySingleton
final class PronunciationTtsTempFileStore {
  const PronunciationTtsTempFileStore();

  Future<Result<PlayableAudioSource>> writeMpegBytes({
    required String cacheKey,
    required List<int> bytes,
  }) async {
    try {
      final safeKey = cacheKey.replaceAll(RegExp('[^a-zA-Z0-9_-]'), '_');
      final file = File(
        '${Directory.systemTemp.path}${Platform.pathSeparator}'
        'nexlingo-tts-$safeKey-${DateTime.now().microsecondsSinceEpoch}.mp3',
      );
      await file.writeAsBytes(bytes, flush: true);
      return Result.success(
        PlayableAudioSource.file(file.path, isTemporaryFile: true),
      );
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }

  Future<Result<void>> delete(PlayableAudioSource source) async {
    if (!source.isTemporaryFile) return const Result<void>.success(null);
    try {
      final file = File(source.location);
      if (await file.exists()) await file.delete();
      return const Result<void>.success(null);
    } catch (error) {
      return Result.failure(ExceptionMapper.toFailure(error));
    }
  }
}
