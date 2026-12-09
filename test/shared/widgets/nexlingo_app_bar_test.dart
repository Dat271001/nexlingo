import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_artistic_app_bar_background.dart';

void main() {
  for (final theme in [AppTheme.light(), AppTheme.dark()]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('tab header ${theme.brightness}/$scale stays neutral', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: Builder(
              builder: (context) => Scaffold(
                appBar: nexLingoTabAppBar(
                  context,
                  title: const Text('Progress'),
                ),
                body: ListView(children: const [SizedBox(height: 1200)]),
              ),
            ),
          ),
        );
        final appBar = tester.widget<AppBar>(find.byType(AppBar));
        expect(appBar.automaticallyImplyLeading, isFalse);
        expect(find.byType(NexLingoArtisticAppBarBackground), findsNothing);
        expect(appBar.titleTextStyle?.color, theme.colorScheme.onSurface);
        expect(appBar.titleTextStyle?.fontSize, 18);
        expect(find.byType(BackButton), findsNothing);
        expect(
          tester.getRect(find.text('Progress')).left,
          closeTo(AppSpacing.space4, 0.1),
        );
        expect(
          appBar.systemOverlayStyle?.statusBarIconBrightness,
          theme.brightness == Brightness.light
              ? Brightness.dark
              : Brightness.light,
        );
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();
        final material = tester.widget<Material>(
          find
              .descendant(
                of: find.byType(AppBar),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(material.color, theme.colorScheme.surface);
        expect(material.elevation, 0);
        expect(material.surfaceTintColor, Colors.transparent);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('detail header keeps primary theme and Back', (tester) async {
    final theme = AppTheme.light();
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) => Scaffold(
            appBar: nexLingoAppBar(
              context,
              leading: BackButton(onPressed: () {}),
              title: const Text('Detail'),
            ),
          ),
        ),
      ),
    );
    final material = tester.widget<Material>(
      find
          .descendant(of: find.byType(AppBar), matching: find.byType(Material))
          .first,
    );
    expect(material.color, theme.colorScheme.primary);
    expect(find.byType(NexLingoArtisticAppBarBackground), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    expect(
      DefaultTextStyle.of(tester.element(find.text('Detail'))).style.color,
      theme.colorScheme.onPrimary,
    );
  });
}
