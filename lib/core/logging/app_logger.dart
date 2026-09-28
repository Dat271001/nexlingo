import 'package:flutter/foundation.dart';

abstract interface class AppLogger {
  void debug(String message);

  void info(String message);

  void warning(String message);

  void error(String message, {Object? error, StackTrace? stackTrace});
}

final class NoopAppLogger implements AppLogger {
  const NoopAppLogger();

  @override
  void debug(String message) {}

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}

  @override
  void info(String message) {}

  @override
  void warning(String message) {}
}

final class ConsoleAppLogger implements AppLogger {
  const ConsoleAppLogger();

  @override
  void debug(String message) {
    if (kDebugMode) debugPrint('[Nexlingo][DEBUG] $message');
  }

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    if (!kDebugMode) return;
    debugPrint('[Nexlingo][ERROR] $message');
    if (error != null) {
      debugPrint('  error: $error');
    }
    if (stackTrace != null) {
      debugPrint('  stack: $stackTrace');
    }
  }

  @override
  void info(String message) {
    if (kDebugMode) debugPrint('[Nexlingo][INFO] $message');
  }

  @override
  void warning(String message) {
    if (kDebugMode) debugPrint('[Nexlingo][WARN] $message');
  }
}
