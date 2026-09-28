import 'package:flutter/foundation.dart';

enum BootMarker {
  appStart,
  localSessionReady,
  bootSnapshotReady,
  loginStart,
  loginSuccess,
  routeResolved,
  destinationMounted,
  backgroundReconcileStart,
  backgroundReconcileDone;

  String get label => switch (this) {
    appStart => 'app_start',
    localSessionReady => 'local_session_ready',
    bootSnapshotReady => 'boot_snapshot_ready',
    loginStart => 'login_start',
    loginSuccess => 'login_success',
    routeResolved => 'route_resolved',
    destinationMounted => 'destination_mounted',
    backgroundReconcileStart => 'background_reconcile_start',
    backgroundReconcileDone => 'background_reconcile_done',
  };
}

/// Fixed labels only: never pass backend/user/token values to boot diagnostics.
abstract final class BootTrace {
  static final _clock = Stopwatch();
  static void mark(BootMarker marker) {
    if (!kDebugMode) return;
    if (marker == BootMarker.appStart || marker == BootMarker.loginStart) {
      _clock.reset();
    }
    _clock.start();
    debugPrint('[BOOT] ${marker.label}: ${_clock.elapsedMilliseconds}ms');
  }
}
