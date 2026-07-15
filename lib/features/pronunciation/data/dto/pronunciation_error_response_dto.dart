import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_failure_details.dart';

final class PronunciationErrorResponseDto {
  const PronunciationErrorResponseDto({
    required this.code,
    required this.message,
    this.retryable,
    this.attemptId,
    this.requestId,
  });

  factory PronunciationErrorResponseDto.fromJson(Map<String, dynamic> json) {
    return PronunciationErrorResponseDto(
      code: json['code'] as String? ?? 'UNKNOWN_BACKEND_ERROR',
      message:
          json['message'] as String? ?? 'The request could not be completed.',
      retryable: json['retryable'] as bool?,
      attemptId: (json['attemptId'] ?? json['attempt_id']) as String?,
      requestId: (json['requestId'] ?? json['request_id']) as String?,
    );
  }

  final String code;
  final String message;
  final bool? retryable;
  final String? attemptId;
  final String? requestId;

  PronunciationFailureDetails toDetails() {
    return PronunciationFailureDetails(
      code: code,
      message: message,
      retryable: retryable,
      attemptId: attemptId,
      requestId: requestId,
    );
  }
}
