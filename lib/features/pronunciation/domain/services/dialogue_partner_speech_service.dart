import 'package:injectable/injectable.dart';

abstract interface class DialoguePartnerSpeechService {
  bool get supportsSpeech;

  Future<void> speak({required String text, required String locale});

  Future<void> stop();
}

@LazySingleton(as: DialoguePartnerSpeechService)
final class TextOnlyDialoguePartnerSpeechService
    implements DialoguePartnerSpeechService {
  const TextOnlyDialoguePartnerSpeechService();

  @override
  bool get supportsSpeech => false;

  @override
  Future<void> speak({required String text, required String locale}) async {}

  @override
  Future<void> stop() async {}
}
