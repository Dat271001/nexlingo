import 'package:nexlingo/core/error/result.dart';
import '../entities/speaking_event.dart';
import '../entities/speaking_models.dart';

abstract interface class SpeakingRepository {
  Future<Result<SpeakingScenarioPage>> scenarios({int page = 0});
  Future<Result<SpeakingSession>> start(int scenarioId, String key);
  Future<Result<SpeakingSession>> recover(String startKey);
  Future<Result<List<SpeakingSession>>> active();
  Future<Result<SpeakingSession>> report(int sessionId);
  Future<Result<void>> retryTurn(int sessionId, int turnId);
  Future<Result<void>> retrySession(int sessionId);
  Future<Result<SpeakingSession>> end(int sessionId);
  Future<Result<List<String>>> hints(int sessionId, String key);
  Future<Result<SpeakingInputAccepted>> submitText(
    int sessionId,
    String key,
    String text,
  );
  Future<Result<SpeakingInputAccepted>> upload(
    int sessionId,
    String key,
    String path,
  );
  Stream<Result<SpeakingEvent>> watch(int sessionId);
  Future<Result<SpeakingMedia>> prepareAudio(int sessionId, int turnId);
  Future<void> releaseAudio(SpeakingMedia media);
}
