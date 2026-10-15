import 'package:nexlingo/core/error/result.dart';

abstract interface class TranslationService {
  Future<Result<String>> translateEnglishToVietnamese(String text);
  Future<void> close();
}

abstract interface class PreparedTranslationService {
  Future<void> prepare();
}
