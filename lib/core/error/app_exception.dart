import 'package:nexlingo/core/error/app_error_code.dart';

final class AppException implements Exception {
  const AppException({required this.code, required this.message, this.cause});

  final AppErrorCode code;
  final String message;
  final Object? cause;

  @override
  String toString() {
    return 'AppException(code: $code, message: $message)';
  }
}
