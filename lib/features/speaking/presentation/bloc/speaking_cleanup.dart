import 'package:flutter/foundation.dart';
import 'package:nexlingo/core/logging/app_logger.dart';

/// Detached cleanup cannot re-enter presentation or delay other resource owners.
Future<void> speakingCleanup(Future<void> Function() action) async {
  try {
    await action();
  } on Object catch (error) {
    if (kDebugMode) {
      const ConsoleAppLogger().debug(
        'Speaking cleanup finished with ${error.runtimeType}',
      );
    }
  }
}
