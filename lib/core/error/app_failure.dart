import 'package:nexlingo/core/error/app_error_code.dart';

final class AppFailure {
  const AppFailure({required this.code, required this.message, this.cause});

  final AppErrorCode code;
  final String message;
  final Object? cause;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AppFailure &&
            runtimeType == other.runtimeType &&
            code == other.code &&
            message == other.message &&
            cause == other.cause;
  }

  @override
  int get hashCode => Object.hash(code, message, cause);

  @override
  String toString() {
    return 'AppFailure(code: $code, message: $message)';
  }
}
