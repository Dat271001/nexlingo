import 'package:flutter/foundation.dart';
import 'package:nexlingo/core/logging/app_logger.dart';

/// Local debug-only spans. Call sites pass fixed stage names, never user data.
final class SpeakingPerformance {
  SpeakingPerformance(this.stage) {
    if (kDebugMode) _clock.start();
  }

  final String stage;
  final Stopwatch _clock = Stopwatch();

  void mark(String milestone) {
    if (!kDebugMode) return;
    const ConsoleAppLogger().debug(
      '[SPEAKING][PERF] $stage $milestone elapsedMs=${_clock.elapsedMilliseconds}',
    );
  }
}
