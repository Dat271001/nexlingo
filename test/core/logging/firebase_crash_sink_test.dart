import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/core/config/environment.dart';
import 'package:nexlingo/core/logging/crash_reporting.dart';
import 'package:nexlingo/core/logging/firebase_crash_sink.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _Sdk extends Mock implements FirebaseCrashlytics {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const enabled = CrashCollectionPolicy(environment: Environment.staging);
  const disabled = CrashCollectionPolicy(environment: Environment.production);
  late _Sdk sdk;

  setUp(() {
    sdk = _Sdk();
    SharedPreferences.setMockInitialValues({});
    when(
      () => sdk.setCrashlyticsCollectionEnabled(any()),
    ).thenAnswer((_) async {});
    when(() => sdk.deleteUnsentReports()).thenAnswer((_) async {});
    when(() => sdk.sendUnsentReports()).thenAnswer((_) async {});
    when(() => sdk.setCustomKey(any(), any())).thenAnswer((_) async {});
    when(
      () => sdk.recordError(
        any<Object>(),
        any(),
        reason: any<Object>(named: 'reason'),
        fatal: any(named: 'fatal'),
        printDetails: any(named: 'printDetails'),
      ),
    ).thenAnswer((_) async {});
  });

  test(
    'iOS only submits previously approved reports without persistent opt-in',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      SharedPreferences.setMockInitialValues({
        'diagnostics.collectionApproved.v1': true,
      });
      final prefs = await SharedPreferences.getInstance();
      await FirebaseCrashSink(prefs, sdk: sdk).configure(enabled);
      verifyInOrder([
        () => sdk.setCrashlyticsCollectionEnabled(false),
        () => sdk.setCustomKey('environment', 'staging'),
        () => sdk.setCustomKey('platform', 'iOS'),
        () => sdk.sendUnsentReports(),
      ]);
      verifyNever(() => sdk.setCrashlyticsCollectionEnabled(true));
      verifyNever(() => sdk.deleteUnsentReports());
      await FirebaseCrashSink(prefs, sdk: sdk).configure(disabled);
      verify(() => sdk.deleteUnsentReports()).called(1);
      verifyNever(() => sdk.sendUnsentReports());
      expect(prefs.getBool('diagnostics.collectionApproved.v1'), isFalse);
    },
  );

  test('iOS deletes unapproved backlog without sending it', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final prefs = await SharedPreferences.getInstance();
    await FirebaseCrashSink(prefs, sdk: sdk).configure(enabled);
    verify(() => sdk.deleteUnsentReports()).called(1);
    verifyNever(() => sdk.sendUnsentReports());
    verifyNever(() => sdk.setCrashlyticsCollectionEnabled(true));
    expect(prefs.getBool('diagnostics.collectionApproved.v1'), isTrue);
  });

  test(
    'disabled sink clears queued SDK reports and cannot upload app errors',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final sink = FirebaseCrashSink(prefs, sdk: sdk);
      await sink.configure(disabled);
      final reporter = CrashReporting()..configure(enabled);
      // Capture a diagnostic without permitting this SDK sink to enable collection.
      final capture = _Capture();
      await reporter.attach(() => capture);
      reporter.record(
        StateError('secret'),
        StackTrace.current,
        origin: CrashOrigin.storage,
      );
      await Future<void>.delayed(Duration.zero);
      await sink.record(capture.event!);
      verifyInOrder([
        () => sdk.setCrashlyticsCollectionEnabled(false),
        () => sdk.deleteUnsentReports(),
      ]);
      verifyNever(() => sdk.setCrashlyticsCollectionEnabled(true));
      verifyNever(
        () => sdk.recordError(
          any<Object>(),
          any(),
          reason: any<Object>(named: 'reason'),
          fatal: any(named: 'fatal'),
          printDetails: any(named: 'printDetails'),
        ),
      );
      expect(prefs.getBool('diagnostics.collectionApproved.v1'), false);
    },
  );

  test('automatic staging enable deletes unapproved backlog first', () async {
    final prefs = await SharedPreferences.getInstance();
    final sink = FirebaseCrashSink(prefs, sdk: sdk);
    final reporter = CrashReporting()..configure(enabled);
    await reporter.attach(() => sink);
    reporter.record(
      StateError('email@example.test token'),
      StackTrace.fromString('/private/recording.wav'),
      origin: CrashOrigin.zone,
      fatal: true,
    );
    await Future<void>.delayed(Duration.zero);
    verifyInOrder([
      () => sdk.setCrashlyticsCollectionEnabled(false),
      () => sdk.deleteUnsentReports(),
      () => sdk.setCustomKey('environment', 'staging'),
      () => sdk.setCustomKey('platform', 'android'),
      () => sdk.setCrashlyticsCollectionEnabled(true),
      () => sdk.recordError(
        'internal_state',
        any(),
        reason: 'zone',
        fatal: true,
        printDetails: false,
      ),
    ]);
    verifyNever(() => sdk.setUserIdentifier(any()));
    verifyNever(() => sdk.log(any()));
    expect(prefs.getBool('diagnostics.collectionApproved.v1'), true);
  });

  test(
    'approved previous-session reports are preserved, disabling deletes them',
    () async {
      SharedPreferences.setMockInitialValues({
        'diagnostics.collectionApproved.v1': true,
      });
      final prefs = await SharedPreferences.getInstance();
      await FirebaseCrashSink(prefs, sdk: sdk).configure(enabled);
      verifyNever(() => sdk.deleteUnsentReports());
      await FirebaseCrashSink(prefs, sdk: sdk).configure(disabled);
      verify(() => sdk.deleteUnsentReports()).called(1);
      expect(prefs.getBool('diagnostics.collectionApproved.v1'), false);
    },
  );

  test(
    'failed backlog deletion cannot enable collection or break the reporter',
    () async {
      when(
        () => sdk.deleteUnsentReports(),
      ).thenThrow(StateError('sdk failure'));
      final prefs = await SharedPreferences.getInstance();
      final reporter = CrashReporting()..configure(enabled);
      await reporter.attach(() => FirebaseCrashSink(prefs, sdk: sdk));
      verifyNever(() => sdk.setCrashlyticsCollectionEnabled(true));
    },
  );

  test(
    'stricter policy revokes persisted approval even if deletion fails',
    () async {
      SharedPreferences.setMockInitialValues({
        'diagnostics.collectionApproved.v1': true,
        'notifications.permissionRequested': true,
      });
      final prefs = await SharedPreferences.getInstance();
      when(
        () => sdk.deleteUnsentReports(),
      ).thenThrow(StateError('unavailable'));
      await (CrashReporting()..configure(disabled)).attach(
        () => FirebaseCrashSink(prefs, sdk: sdk),
      );
      expect(prefs.getBool('diagnostics.collectionApproved.v1'), false);
      expect(prefs.getBool('notifications.permissionRequested'), true);
      verify(() => sdk.setCrashlyticsCollectionEnabled(false)).called(1);
      verifyNever(() => sdk.setCrashlyticsCollectionEnabled(true));
    },
  );

  test(
    'failed enabling rolls back approval and a retry remains possible',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final reporter = CrashReporting()..configure(enabled);
      when(
        () => sdk.setCrashlyticsCollectionEnabled(true),
      ).thenThrow(StateError('unavailable'));
      await reporter.attach(() => FirebaseCrashSink(prefs, sdk: sdk));
      expect(prefs.getBool('diagnostics.collectionApproved.v1'), false);
      verify(() => sdk.setCrashlyticsCollectionEnabled(false)).called(2);
      when(
        () => sdk.setCrashlyticsCollectionEnabled(true),
      ).thenAnswer((_) async {});
      await reporter.attach(() => FirebaseCrashSink(prefs, sdk: sdk));
      expect(prefs.getBool('diagnostics.collectionApproved.v1'), true);
    },
  );
}

final class _Capture implements CrashSink {
  CrashDiagnostic? event;
  @override
  Future<void> configure(CrashCollectionPolicy policy) async {}
  @override
  Future<void> record(CrashDiagnostic diagnostic) async => event = diagnostic;
}
