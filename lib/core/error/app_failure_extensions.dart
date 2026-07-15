import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';

extension AppFailureExtensions on AppFailure {
  static AppFailure modelNotReady([String? message]) {
    return AppFailure(
      code: AppErrorCode.server,
      message: message ?? 'Pronunciation assessment service is not ready',
    );
  }

  static AppFailure payloadTooLarge(String message) {
    return AppFailure(
      code: AppErrorCode.validation,
      message: message,
    );
  }

  static AppFailure unsupportedMediaType(String message) {
    return AppFailure(
      code: AppErrorCode.validation,
      message: message,
    );
  }

  static AppFailure recordingFailed(String message) {
    return AppFailure(
      code: AppErrorCode.unknown,
      message: message,
    );
  }

  static AppFailure playbackFailed(String message) {
    return AppFailure(
      code: AppErrorCode.unknown,
      message: message,
    );
  }

  static AppFailure permissionDenied([String? message]) {
    return AppFailure(
      code: AppErrorCode.validation,
      message: message ?? 'Microphone permission denied',
    );
  }
}
