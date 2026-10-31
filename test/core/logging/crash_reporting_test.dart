import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/startup_app.dart';
import 'package:nexlingo/core/config/environment.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_exception.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/logging/crash_error_handlers.dart';
import 'package:nexlingo/core/logging/crash_reporting.dart';

const _enabled = CrashCollectionPolicy(environment: Environment.staging);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('staging is automatic and production needs reviewed approval', () {
    expect(
      const CrashCollectionPolicy(
        environment: Environment.development,
        productionApproved: true,
      ).enabled,
      isFalse,
    );
    expect(_enabled.enabled, isTrue);
    expect(
      const CrashCollectionPolicy(environment: Environment.production).enabled,
      isFalse,
    );
    expect(
      const CrashCollectionPolicy(
        environment: Environment.production,
        productionApproved: true,
      ).enabled,
      isTrue,
    );
    expect(
      const CrashCollectionPolicy(
        environment: Environment.staging,
        supported: false,
      ).enabled,
      isFalse,
    );
  });

  test('emergency disable wins over staging and production approval', () {
    for (final environment in Environment.values) {
      expect(
        CrashCollectionPolicy(
          environment: environment,
          emergencyDisabled: true,
          productionApproved: true,
        ).enabled,
        isFalse,
      );
    }
  });

  test('missing or mismatched native flavor cannot enable reporting', () {
    for (final environment in Environment.values) {
      expect(
        CrashCollectionPolicy(
          environment: environment,
          productionApproved: true,
          flavorMatches: false,
        ).enabled,
        isFalse,
      );
    }
  });

  test(
    'unexpected nonfatal failures use only fixed diagnostic categories',
    () async {
      final reporter = CrashReporting()..configure(_enabled);
      final sink = _Sink();
      await reporter.attach(() => sink);
      reporter.record(
        StateError('token secret@example.test 123456'),
        StackTrace.fromString('/users/private/secret.wav'),
        origin: CrashOrigin.repository,
      );
      reporter.record(
        const FileSystemException('private speech', '/accounts/42/voice.wav'),
        StackTrace.current,
        origin: CrashOrigin.storage,
      );
      await _flush();
      expect(sink.events.map((e) => e.category), [
        'internal_state',
        'storage_failure',
      ]);
      expect(sink.events.every((e) => !e.fatal), isTrue);
      final payload = sink.events
          .map((e) => '${e.category} ${e.origin.name} ${e.stack}')
          .join();
      for (final secret in [
        'secret',
        '123456',
        'private',
        '/accounts',
        'speech',
        'voice.wav',
      ]) {
        expect(payload, isNot(contains(secret)));
      }
      reporter.record(
        _HostileException(),
        _HostileStack(),
        origin: CrashOrigin.repository,
      );
      await _flush();
      expect(sink.events.last.category, 'unexpected_failure');
    },
  );

  test(
    'HTTP, offline, validation, stale sessions and cancellation are excluded',
    () async {
      final reporter = CrashReporting()..configure(_enabled);
      final sink = _Sink();
      await reporter.attach(() => sink);
      final request = RequestOptions(
        path: '/secret?refreshToken=secret',
        data: {'otp': '123456'},
      );
      final errors = <Object>[
        for (final type in DioExceptionType.values)
          DioException(requestOptions: request, type: type),
        DioException(
          requestOptions: request,
          response: Response(requestOptions: request, statusCode: 401),
        ),
        DioException(
          requestOptions: request,
          type: DioExceptionType.cancel,
          error: const AppException(
            code: AppErrorCode.unauthorized,
            message: 'stale',
          ),
        ),
        const SocketException('offline'),
        TimeoutException('timeout'),
        PlatformException(code: 'user_cancelled', message: 'secret'),
        for (final code in AppErrorCode.values.where(
          (c) => c != AppErrorCode.unknown && c != AppErrorCode.parsing,
        ))
          AppException(code: code, message: 'secret'),
        AppFailure(
          code: AppErrorCode.unknown,
          message: 'secret',
          cause: DioException(requestOptions: request),
        ),
      ];
      for (final error in errors) {
        reporter.record(
          error,
          StackTrace.current,
          origin: CrashOrigin.zone,
          fatal: true,
        );
      }
      await _flush();
      expect(sink.events, isEmpty);
    },
  );

  test('disabled collection clears early queue and never records', () async {
    final reporter = CrashReporting();
    reporter.record(
      StateError('early'),
      StackTrace.current,
      origin: CrashOrigin.startup,
    );
    reporter.configure(
      const CrashCollectionPolicy(environment: Environment.production),
    );
    final sink = _Sink();
    await reporter.attach(() => sink);
    reporter.record(
      StateError('later'),
      StackTrace.current,
      origin: CrashOrigin.zone,
      fatal: true,
    );
    await _flush();
    expect(sink.policies.single.enabled, isFalse);
    expect(sink.events, isEmpty);
    reporter.configure(_enabled);
    reporter.record(
      StateError('retry cannot opt in'),
      null,
      origin: CrashOrigin.startup,
    );
    await _flush();
    expect(sink.events, isEmpty);
  });

  test('unsupported environment never constructs a Firebase sink', () async {
    final reporter = CrashReporting()
      ..configure(
        const CrashCollectionPolicy(
          environment: Environment.staging,
          supported: false,
        ),
      );
    await reporter.attach(() => throw StateError('must not construct'));
  });

  test(
    'early queue, repeated failures and duplicate attachments are bounded',
    () async {
      final reporter = CrashReporting()..configure(_enabled);
      final sink = _Sink();
      for (var i = 0; i < 100; i++) {
        reporter.record(
          StateError('early $i'),
          null,
          origin: CrashOrigin.startup,
        );
      }
      await Future.wait([
        reporter.attach(() => sink),
        reporter.attach(() => sink),
      ]);
      await reporter.attach(() => sink);
      expect(sink.policies, hasLength(1));
      expect(sink.events, hasLength(1));
      for (var i = 0; i < 100; i++) {
        reporter.record(
          StateError('repeated $i'),
          null,
          origin: CrashOrigin.startup,
        );
      }
      await _flush();
      expect(sink.events, hasLength(1));
    },
  );

  test(
    'sink construction/configuration/report failures never escape',
    () async {
      final reporter = CrashReporting()..configure(_enabled);
      await reporter.attach(() => throw StateError('unavailable'));
      await reporter.attach(() => _Sink(failConfigure: true));
      final sink = _Sink(failRecord: true);
      await reporter.attach(() => sink);
      reporter.record(StateError('unexpected'), null, origin: CrashOrigin.bloc);
      await _flush();
      expect(sink.events, hasLength(1));
    },
  );

  test(
    'global handlers install once, preserve presentation and forward fatal errors',
    () async {
      final reporter = CrashReporting()..configure(_enabled);
      final sink = _Sink();
      await reporter.attach(() => sink);
      final flutter = FlutterError.onError;
      final platform = PlatformDispatcher.instance.onError;
      final presented = <Object>[];
      FlutterError.onError = (details) => presented.add(details.exception);
      PlatformDispatcher.instance.onError = (error, stack) {
        presented.add(error);
        return false;
      };
      final handlers = CrashErrorHandlers(reporter)..install();
      addTearDown(() {
        handlers.restore();
        FlutterError.onError = flutter;
        PlatformDispatcher.instance.onError = platform;
      });
      final installed = FlutterError.onError;
      handlers.install();
      expect(FlutterError.onError, same(installed));
      final error = StateError('sensitive');
      FlutterError.onError!(
        FlutterErrorDetails(exception: error, stack: StackTrace.current),
      );
      expect(
        PlatformDispatcher.instance.onError!(error, StackTrace.current),
        isFalse,
      );
      await _flush();
      expect(presented, hasLength(2));
      expect(sink.events, hasLength(1));
      expect(sink.events.single.fatal, isTrue);
    },
  );

  test('zone handler forwards unhandled async errors as fatal', () async {
    final reporter = CrashReporting()..configure(_enabled);
    final sink = _Sink();
    await reporter.attach(() => sink);
    final handlers = CrashErrorHandlers(reporter);
    final present = FlutterError.presentError;
    FlutterError.presentError = (_) {};
    addTearDown(() => FlutterError.presentError = present);
    final done = Completer<void>();
    runZonedGuarded(
      () {
        scheduleMicrotask(() => throw StateError('secret'));
      },
      (error, stack) {
        handlers.zoneError(error, stack);
        done.complete();
      },
    );
    await done.future;
    await _flush();
    expect(sink.events.single.origin, CrashOrigin.zone);
    expect(sink.events.single.fatal, isTrue);
  });

  test('observer and fatal boundary coalesce before sending', () async {
    final reporter = CrashReporting()..configure(_enabled);
    final sink = _Sink();
    await reporter.attach(() => sink);
    final error = StateError('secret');
    reporter.record(error, null, origin: CrashOrigin.bloc);
    reporter.record(error, null, origin: CrashOrigin.zone, fatal: true);
    await _flush();
    expect(sink.events, hasLength(1));
    expect(sink.events.single.fatal, isTrue);
  });

  testWidgets('startup retry remains usable when reporting fails', (
    tester,
  ) async {
    final reporter = CrashReporting()..configure(_enabled);
    final sink = _Sink(failRecord: true);
    await reporter.attach(() => sink);
    var attempts = 0;
    final handler = FlutterError.onError;
    await tester.pumpWidget(
      StartupApp(
        crashReporting: reporter,
        initialize: () async {
          attempts++;
          if (attempts == 1) throw StateError('preferences unavailable');
          return const MaterialApp(home: Text('ready'));
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('ready'), findsOneWidget);
    expect(attempts, 2);
    expect(FlutterError.onError, same(handler));
    expect(sink.events.single.origin, CrashOrigin.startup);
    expect(sink.events.single.fatal, isFalse);
  });
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

final class _Sink implements CrashSink {
  _Sink({this.failConfigure = false, this.failRecord = false});
  final bool failConfigure;
  final bool failRecord;
  final events = <CrashDiagnostic>[];
  final policies = <CrashCollectionPolicy>[];
  @override
  Future<void> configure(CrashCollectionPolicy policy) async {
    policies.add(policy);
    if (failConfigure) throw StateError('unavailable');
  }

  @override
  Future<void> record(CrashDiagnostic diagnostic) async {
    events.add(diagnostic);
    if (failRecord) throw StateError('unavailable');
  }
}

final class _HostileException implements Exception {
  @override
  String toString() => throw StateError('must not stringify');
}

final class _HostileStack implements StackTrace {
  @override
  String toString() => throw StateError('must not stringify');
}
