import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_artistic_app_bar_background.dart';

import '../../app/router/navigation_capture.dart';

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));
  for (final (width, top, scale, dark) in [
    (320.0, 24.0, 1.0, false),
    (390.0, 44.0, 1.0, false),
    (430.0, 59.0, 1.6, false),
    (390.0, 24.0, 1.0, true),
    (844.0, 0.0, 1.0, false),
  ]) {
    testWidgets(
      'artistic toolbar bounds and actions $width/$top/$scale/$dark',
      (tester) async {
        tester.view.physicalSize = Size(width, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final boundary = GlobalKey();
        var backs = 0, actions = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: navigationCaptureTheme(
              dark ? AppTheme.dark() : AppTheme.light(),
              force: true,
            ),
            builder: (context, child) => RepaintBoundary(
              key: boundary,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  padding: EdgeInsets.only(top: top),
                  textScaler: TextScaler.linear(scale),
                ),
                child: child!,
              ),
            ),
            home: Builder(
              builder: (context) => Scaffold(
                appBar: nexLingoAppBar(
                  context,
                  title: const Text('Chi tiết lớp', maxLines: 1),
                  leading: BackButton(onPressed: () => backs++),
                  actions: [
                    IconButton(
                      tooltip: 'Class',
                      onPressed: () => actions++,
                      icon: const Icon(Icons.school_outlined),
                    ),
                  ],
                ),
                body: const ColoredBox(
                  key: Key('body'),
                  color: Color(0xFFE7ECEB),
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final bar = tester.widget<AppBar>(find.byType(AppBar));
        final background = find.byType(NexLingoArtisticAppBarBackground);
        final rect = tester.getRect(background);
        expect(rect.height, 56 + top);
        expect(rect.width, width);
        expect(rect.top, 0);
        expect(tester.getRect(find.byKey(const Key('body'))).top, rect.bottom);
        expect(
          bar.systemOverlayStyle?.statusBarIconBrightness,
          Brightness.light,
        );
        expect(bar.systemOverlayStyle?.statusBarBrightness, Brightness.dark);
        expect(bar.foregroundColor, Colors.white);
        expect(bar.titleTextStyle?.color, Colors.white);
        final painter = tester
            .widget<CustomPaint>(
              find.descendant(
                of: background,
                matching: find.byType(CustomPaint),
              ),
            )
            .painter!;
        expect(painter.shouldRepaint(painter), isFalse);
        await tester.tap(find.byType(BackButton));
        await tester.tap(find.byTooltip('Class'));
        expect(backs, 1);
        expect(actions, 1);
        await tester.pumpAndSettle();
        await captureNavigation(
          tester,
          boundary,
          'artistic-header-$width-$top-$scale-$dark',
        );
        await tester.runAsync(() async {
          final render =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await render.toImage();
          final bytes = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          final data = bytes!.buffer.asUint8List();
          // The decorative painter must not paint even one row into the body.
          for (var x = 0; x < image.width; x += 20) {
            final offset = ((rect.bottom.toInt() + 2) * image.width + x) * 4;
            expect(data.sublist(offset, offset + 4), [231, 236, 235, 255]);
          }
          image.dispose();
        });
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final color in [Colors.white, Colors.transparent]) {
    testWidgets('local non-blue AppBar remains unchanged $color', (
      tester,
    ) async {
      final theme = AppTheme.light();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme.copyWith(
            appBarTheme: theme.appBarTheme.copyWith(
              backgroundColor: color,
              foregroundColor: Colors.black,
            ),
          ),
          home: Builder(
            builder: (context) => Scaffold(
              appBar: nexLingoAppBar(context, title: const Text('Neutral')),
            ),
          ),
        ),
      );
      expect(find.byType(NexLingoArtisticAppBarBackground), findsNothing);
      expect(tester.widget<AppBar>(find.byType(AppBar)).flexibleSpace, isNull);
    });
  }

  testWidgets(
    'artwork follows expanded and collapsed SliverAppBar with bottom',
    (tester) async {
      const bottom = PreferredSize(
        preferredSize: Size.fromHeight(32),
        child: SizedBox(height: 32),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  expandedHeight: 180,
                  bottom: bottom,
                  title: Text('Class'),
                  flexibleSpace: NexLingoArtisticAppBarBackground(),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 1500)),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final background = find.byType(NexLingoArtisticAppBarBackground);
      expect(tester.getSize(background).height, 180);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.getSize(background).height, 88);
      expect(
        tester.widget<SliverAppBar>(find.byType(SliverAppBar)).bottom,
        same(bottom),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
