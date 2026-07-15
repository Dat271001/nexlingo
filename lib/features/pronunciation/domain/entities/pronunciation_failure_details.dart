final class PronunciationFailureDetails {
  const PronunciationFailureDetails({
    required this.code,
    required this.message,
    this.retryable,
    this.attemptId,
    this.requestId,
  });

  final String code;
  final String message;
  final bool? retryable;
  final String? attemptId;
  final String? requestId;

  bool get preservesRecording => const <String>{
        'MODEL_NOT_READY',
        'ASSESSMENT_UNAVAILABLE',
        'AI_SERVICE_CONNECT_TIMEOUT',
        'AI_SERVICE_UNAVAILABLE',
        'ASSESSMENT_TIMEOUT',
        'REQUEST_IN_PROGRESS',
      }.contains(code);

  bool get isModelNotReady => code == 'MODEL_NOT_READY';

  bool get isRequestInProgress => code == 'REQUEST_IN_PROGRESS';
}
