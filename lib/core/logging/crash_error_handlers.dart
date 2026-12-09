import 'package:flutter/foundation.dart';
import 'package:nexlingo/core/logging/crash_reporting.dart';

final class CrashErrorHandlers {
  CrashErrorHandlers(this._reporter);

  final CrashReporting _reporter;
  bool _installed = false;
  FlutterExceptionHandler? _previousFlutter;
  bool Function(Object, StackTrace)? _previousPlatform;

  void install() {
    if (_installed) return;
    _installed = true;
    _previousFlutter = FlutterError.onError;
    _previousPlatform = PlatformDispatcher.instance.onError;
    FlutterError.onError = flutterError;
    PlatformDispatcher.instance.onError = platformError;
  }

  void flutterError(FlutterErrorDetails details) {
    _reporter.record(
      details.exception,
      details.stack,
      origin: CrashOrigin.flutter,
      fatal: true,
    );
    (_previousFlutter ?? FlutterError.presentError)(details);
  }

  bool platformError(Object error, StackTrace stack) {
    _reporter.record(error, stack, origin: CrashOrigin.platform, fatal: true);
    final previous = _previousPlatform;
    if (previous != null) return previous(error, stack);
    FlutterError.presentError(
      FlutterErrorDetails(exception: error, stack: stack),
    );
    return true;
  }

  void zoneError(Object error, StackTrace stack) {
    _reporter.record(error, stack, origin: CrashOrigin.zone, fatal: true);
    FlutterError.presentError(
      FlutterErrorDetails(exception: error, stack: stack),
    );
  }

  @visibleForTesting
  void restore() {
    if (!_installed) return;
    FlutterError.onError = _previousFlutter;
    PlatformDispatcher.instance.onError = _previousPlatform;
    _installed = false;
  }
}
