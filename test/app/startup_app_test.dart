import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/startup_app.dart';
import 'package:nexlingo/core/config/build_config.dart';
import 'package:nexlingo/core/config/environment.dart';

import 'router/navigation_capture.dart';

void main() {
  setUpAll(() async {
    if (Platform.environment['NEXLINGO_CAPTURE_STARTUP'] == '1') {
      await loadNavigationCaptureFonts(force: true);
    }
  });
  const ready = MaterialApp(home: Scaffold(body: Text('Ready')));

  testWidgets('normal startup hands off once without an error route', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      StartupApp(
        initialize: () async {
          attempts++;
          return ready;
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('Thử lại'), findsNothing);
    await tester.pump();
    expect(attempts, 1);
  });

  for (final stage in ['preferences', 'dependencies']) {
    testWidgets(
      '$stage failure permits explicit retry, never exposes details',
      (tester) async {
        var attempts = 0;
        await tester.pumpWidget(
          StartupApp(
            initialize: () async {
              if (++attempts < 3) {
                throw StateError('$stage secret technical details');
              }
              return ready;
            },
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Chưa thể mở Nexlingo'), findsOneWidget);
        expect(find.textContaining('secret'), findsNothing);
        await tester.pump(const Duration(seconds: 30));
        expect(attempts, 1);
        await tester.tap(find.text('Thử lại'));
        await tester.pumpAndSettle();
        expect(attempts, 2);
        expect(find.text('Thử lại'), findsOneWidget);
        await tester.tap(find.text('Thử lại'));
        await tester.pumpAndSettle();
        expect(attempts, 3);
        expect(find.text('Ready'), findsOneWidget);
      },
    );
  }

  testWidgets(
    'retry remains locked while initialization and cleanup are pending',
    (tester) async {
      var attempts = 0;
      final pending = Completer<Widget>();
      await tester.pumpWidget(
        StartupApp(
          initialize: () async {
            if (++attempts == 1) throw StateError('initialization');
            return pending.future;
          },
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thử lại'));
      await tester.pump();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await tester.tap(find.text('Đang thử lại'));
      expect(attempts, 2);
      pending.complete(ready);
      await tester.pumpAndSettle();
      expect(find.text('Ready'), findsOneWidget);
    },
  );

  testWidgets('invalid configuration is explicit and not retryable', (
    tester,
  ) async {
    await tester.pumpWidget(
      StartupApp(
        initialize: () async {
          throw const StartupConfigurationFailure();
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  });

  for (final scale in [1.0, 1.6, 2.0]) {
    testWidgets('fallback fits compact screen at scale $scale', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: StartupApp(
            initialize: () async {
              throw StateError('not user-facing');
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Thử lại'));
      expect(tester.takeException(), isNull);
      if (Platform.environment['NEXLINGO_CAPTURE_STARTUP'] == '1') {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final file = File('artifacts/ui-review/security-startup-$scale.png');
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
    });
  }

  test(
    'release configuration rejects invalid origins without changing allowed hosts',
    () {
      for (final environment in [Environment.staging, Environment.production]) {
        for (final url in [
          '',
          'http://example.test',
          'https://user:password@example.test',
          'https://example.test?token=x',
          'https://example.test#x',
          'not-a-url',
        ]) {
          expect(
            () =>
                BuildConfig(environment: environment, baseUrl: url).validate(),
            throwsStateError,
          );
        }
        expect(
          () => BuildConfig(
            environment: environment,
            baseUrl: 'https://example.test/api',
          ).validate(),
          returnsNormally,
        );
      }
      expect(
        () => const BuildConfig(
          environment: Environment.development,
          baseUrl: 'http://127.0.0.1:8000',
        ).validate(),
        returnsNormally,
      );
    },
  );
}
