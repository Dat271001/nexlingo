import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:nexlingo/core/logging/crash_reporting.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class FirebaseCrashSink implements CrashSink {
  FirebaseCrashSink(this._preferences, {FirebaseCrashlytics? sdk})
    : _injectedSdk = sdk;

  final SharedPreferences _preferences;
  static const _previousPolicy = 'diagnostics.collectionApproved.v1';
  final FirebaseCrashlytics? _injectedSdk;
  FirebaseCrashlytics get _sdk => _injectedSdk ?? FirebaseCrashlytics.instance;
  bool _enabled = false;

  @override
  Future<void> configure(CrashCollectionPolicy policy) async {
    _enabled = false;
    await _sdk.setCrashlyticsCollectionEnabled(false);
    final previouslyApproved = _preferences.getBool(_previousPolicy) == true;
    // Revoke the marker before async SDK work, including any failed transition.
    if (!await _preferences.setBool(_previousPolicy, false)) return;
    if (!policy.enabled || !previouslyApproved) {
      await _sdk.deleteUnsentReports();
    }
    if (!policy.enabled) return;
    await _sdk.setCustomKey('environment', policy.environment.name);
    await _sdk.setCustomKey('platform', defaultTargetPlatform.name);
    if (!await _preferences.setBool(_previousPolicy, true)) return;
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        // Do not persist an opt-in that bypasses next launch's release policy.
        // Current-session reports are evaluated and sent on a subsequent launch.
        if (previouslyApproved) await _sdk.sendUnsentReports();
      } else {
        await _sdk.setCrashlyticsCollectionEnabled(true);
      }
    } on Object {
      await _preferences.setBool(_previousPolicy, false);
      await _sdk.setCrashlyticsCollectionEnabled(false);
      rethrow;
    }
    _enabled = true;
  }

  @override
  Future<void> record(CrashDiagnostic diagnostic) async {
    if (!_enabled) return;
    await _sdk.recordError(
      diagnostic.category,
      diagnostic.stack,
      reason: diagnostic.origin.name,
      fatal: diagnostic.fatal,
      printDetails: false,
    );
  }
}
