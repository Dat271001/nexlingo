import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:nexlingo/core/config/crashlytics_release_config.dart';
import 'package:nexlingo/core/config/environment.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_exception.dart';
import 'package:nexlingo/core/error/app_failure.dart';

enum CrashOrigin {
  flutter,
  platform,
  zone,
  startup,
  cleanup,
  bloc,
  repository,
  storage,
}

final class CrashCollectionPolicy {
  const CrashCollectionPolicy({
    required this.environment,
    this.emergencyDisabled = false,
    this.productionApproved = false,
    this.supported = true,
    this.flavorMatches = true,
  });

  factory CrashCollectionPolicy.fromBuild(Environment environment) =>
      CrashCollectionPolicy(
        environment: environment,
        emergencyDisabled: CrashlyticsReleaseConfig.emergencyDisabled,
        productionApproved: CrashlyticsReleaseConfig.productionApproved,
        supported:
            !kIsWeb &&
            (defaultTargetPlatform == TargetPlatform.android ||
                defaultTargetPlatform == TargetPlatform.iOS),
        // The unflavored iOS Runner is registered as the production bundle.
        flavorMatches:
            appFlavor == environment.name ||
            (defaultTargetPlatform == TargetPlatform.iOS &&
                appFlavor == null &&
                environment == Environment.production),
      );

  final Environment environment;
  final bool emergencyDisabled;
  final bool productionApproved;
  final bool supported;
  final bool flavorMatches;

  bool get enabled =>
      supported &&
      flavorMatches &&
      !emergencyDisabled &&
      switch (environment) {
        Environment.development => false,
        Environment.staging => true,
        Environment.production => productionApproved,
      };
}

/// Only this sanitized value crosses the reporting boundary, never an error,
/// stack, context map or message supplied by a caller.
final class CrashDiagnostic {
  CrashDiagnostic._(this.category, this.origin, this.fatal);

  final String category;
  final CrashOrigin origin;
  bool fatal;

  // Deliberately coarse: raw frames can contain local paths and dynamic values.
  StackTrace get stack => StackTrace.fromString(
    '#0 ${origin.name} (package:nexlingo/core/logging/crash_reporting.dart:1:1)',
  );
}

abstract interface class CrashSink {
  Future<void> configure(CrashCollectionPolicy policy);
  Future<void> record(CrashDiagnostic diagnostic);
}

final class CrashReporting {
  CrashReporting();

  static final instance = CrashReporting();
  CrashCollectionPolicy? _policy;
  CrashSink? _sink;
  Future<void>? _connecting;
  final _pending = <CrashDiagnostic>[];
  final _seen = <String>{};
  final _objects = Expando<CrashDiagnostic>();
  bool _draining = false;
  int _submitted = 0;

  /// Immutable for this process; startup retries cannot change collection policy.
  void configure(CrashCollectionPolicy policy) {
    _policy ??= policy;
    if (!_policy!.enabled) _pending.clear();
  }

  Future<void> attach(CrashSink Function() createSink) {
    if (_policy == null || !_policy!.supported || _sink != null) {
      return Future.value();
    }
    return _connecting ??= _attach(
      createSink,
    ).whenComplete(() => _connecting = null);
  }

  Future<void> _attach(CrashSink Function() createSink) async {
    try {
      final sink = createSink();
      await sink.configure(_policy!);
      _sink = sink;
      await _drain();
    } on Object {
      // Reporting must never report its own failure or affect startup/FCM.
    }
  }

  void record(
    Object error,
    StackTrace? stack, {
    required CrashOrigin origin,
    bool fatal = false,
  }) {
    if (_policy?.enabled == false || _submitted >= 32) return;
    try {
      final category = _category(error);
      if (category == null) return;
      final canTrack = error is! String && error is! num && error is! bool;
      final existing = canTrack ? _objects[error] : null;
      if (existing != null) {
        // A BLoC observer may see the error before the uncaught handler does.
        // Upgrade the queued event instead of emitting it twice.
        existing.fatal = existing.fatal || fatal;
        return;
      }
      final event = CrashDiagnostic._(category, origin, fatal);
      if (canTrack) _objects[error] = event;
      if (_pending.length >= 8) return;
      _pending.add(event);
      unawaited(Future<void>.microtask(_drain));
    } on Object {
      // A hostile exception implementation must not break error presentation.
    }
  }

  Future<void> _drain() async {
    if (_draining || _sink == null || _policy?.enabled != true) return;
    _draining = true;
    try {
      while (_pending.isNotEmpty && _submitted < 32) {
        final event = _pending.removeAt(0);
        final key = '${event.category}:${event.origin.name}:${event.fatal}';
        if (!_seen.add(key)) continue;
        _submitted++;
        try {
          await _sink!.record(event).timeout(const Duration(seconds: 3));
        } on Object {
          // No remote retry loop and no raw exception logging.
        }
      }
      _pending.clear();
    } finally {
      _draining = false;
    }
  }

  static String? _category(Object error) {
    // HTTP failures are handled by the application's Result/banner flow.
    if (error is DioException ||
        error is SocketException ||
        error is TimeoutException ||
        error is Enum) {
      return null;
    }
    if (error is AppException) {
      if (error.cause != null && _category(error.cause!) == null) return null;
      return _appCategory(error.code);
    }
    if (error is AppFailure) {
      if (error.cause != null && _category(error.cause!) == null) return null;
      return _appCategory(error.code);
    }
    if (error is PlatformException) {
      if (const {
        'cancelled',
        'canceled',
        'user_cancelled',
        'user_canceled',
        'sign_in_canceled',
        'network_error',
        'permission_denied',
      }.contains(error.code)) {
        return null;
      }
      return 'platform_failure';
    }
    if (error is FileSystemException) return 'storage_failure';
    if (error is FormatException) return 'parsing_failure';
    if (error is StateError) return 'internal_state';
    if (error is FlutterError) return 'flutter_framework';
    if (error is TypeError) return 'type_failure';
    if (error is ArgumentError) return 'internal_argument';
    return 'unexpected_failure';
  }

  static String? _appCategory(AppErrorCode code) => switch (code) {
    AppErrorCode.unknown => 'unexpected_failure',
    AppErrorCode.parsing => 'parsing_failure',
    _ => null,
  };
}
