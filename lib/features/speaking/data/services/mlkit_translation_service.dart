import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';

import '../../domain/repositories/translation_service.dart';

final class MlKitTranslationService implements TranslationService {
  final _models = OnDeviceTranslatorModelManager();
  OnDeviceTranslator? _translator;
  Future<void>? _modelReady;
  Future<void> _pending = Future.value();
  bool _closed = false;

  Future<void> _prepare() async {
    for (final language in [
      TranslateLanguage.english,
      TranslateLanguage.vietnamese,
    ]) {
      final code = language.bcpCode;
      if (!await _models.isModelDownloaded(code) &&
          !await _models.downloadModel(code, isWifiRequired: false)) {
        throw StateError('Translation model unavailable.');
      }
    }
  }

  @override
  Future<Result<String>> translateEnglishToVietnamese(String text) {
    final result = _pending.then((_) async {
      if (_closed || text.trim().isEmpty) {
        return const Result<String>.failure(_failure);
      }
      try {
        await (_modelReady ??= _prepare());
        if (_closed) return const Result<String>.failure(_failure);
        final translator = _translator ??= OnDeviceTranslator(
          sourceLanguage: TranslateLanguage.english,
          targetLanguage: TranslateLanguage.vietnamese,
        );
        final translated = await translator.translateText(text);
        return translated.trim().isEmpty
            ? const Result<String>.failure(_failure)
            : Result.success(translated);
      } on Object {
        _modelReady = null;
        return const Result<String>.failure(_failure);
      }
    });
    _pending = result.then((_) {});
    return result;
  }

  @override
  Future<void> close() async {
    _closed = true;
    await _pending;
    await _translator?.close();
    _translator = null;
  }

  static const _failure = AppFailure(
    code: AppErrorCode.unknown,
    message: 'Translation unavailable.',
  );
}
