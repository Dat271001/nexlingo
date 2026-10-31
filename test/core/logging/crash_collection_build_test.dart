import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/config/crashlytics_release_config.dart';
import 'package:nexlingo/core/config/environment.dart';
import 'package:nexlingo/core/logging/crash_reporting.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('compiled flavor and reviewed configuration are the policy source', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    for (final environment in Environment.values) {
      final policy = CrashCollectionPolicy.fromBuild(environment);
      final expected =
          appFlavor == environment.name &&
          !CrashlyticsReleaseConfig.emergencyDisabled &&
          switch (environment) {
            Environment.development => false,
            Environment.staging => true,
            Environment.production =>
              CrashlyticsReleaseConfig.productionApproved,
          };
      expect(policy.enabled, expected, reason: environment.name);
      expect(policy.flavorMatches, appFlavor == environment.name);
    }
  });

  test('development cannot be enabled by production approval', () {
    expect(
      const CrashCollectionPolicy(
        environment: Environment.development,
        productionApproved: true,
      ).enabled,
      isFalse,
    );
  });

  test('unsupported platform cannot activate a matching flavor', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final environment in Environment.values) {
      expect(CrashCollectionPolicy.fromBuild(environment).enabled, isFalse);
    }
  });
}
