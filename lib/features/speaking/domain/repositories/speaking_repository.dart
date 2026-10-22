import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import '../entities/speaking_event.dart';
import '../entities/speaking_models.dart';
import '../entities/speaking_report_summary.dart';

/// Transport capability: each screen owner gets independent request ownership.
abstract interface class SpeakingRequestScope {
  SpeakingRepository createScope();
  void cancelRequests();
}

extension SpeakingScopedRequests on SpeakingRepository {
  SpeakingRepository scoped() => this is SpeakingRequestScope
      ? (this as SpeakingRequestScope).createScope()
      : this;

  void cancelPendingRequests() {
    if (this is SpeakingRequestScope) {
      (this as SpeakingRequestScope).cancelRequests();
    }
  }
}

final class SpeakingRequestCancelled {
  const SpeakingRequestCancelled();
}

bool isSpeakingCancellation(AppFailure? failure) =>
    failure?.cause is SpeakingRequestCancelled;

abstract interface class SpeakingRepository {
  Future<Result<SpeakingScenarioPage>> scenarios({int page = 0, String? title});
  Future<Result<SpeakingReportPageResult>> reports({
    int page = 0,
    int size = 20,
  });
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
