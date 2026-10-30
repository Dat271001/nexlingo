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
    if (!kReleaseMode) {
      debugPrint('[Nexlingo][DEBUG] $message', wrapWidth: 1000);
    }
  }

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    if (kReleaseMode) return;
    debugPrint('[Nexlingo][ERROR] $message', wrapWidth: 1000);
    if (error != null) {
      debugPrint('  error: $error', wrapWidth: 1000);
    }
    if (stackTrace != null) {
      debugPrint('  stack: $stackTrace', wrapWidth: 1000);
    }
  }

  @override
  void info(String message) {
    if (!kReleaseMode) debugPrint('[Nexlingo][INFO] $message', wrapWidth: 1000);
  }

  @override
  void warning(String message) {
    if (!kReleaseMode) debugPrint('[Nexlingo][WARN] $message', wrapWidth: 1000);
  }
}
