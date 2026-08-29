import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/onboarding/presentation/app_intro_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

void main() {
  testWidgets(
    'renders localized public App Intro and completes only on explicit action',
    (tester) async {
      var completeCalls = 0;
      await tester.pumpIntro(onCompleted: () => completeCalls += 1);

      expect(find.text('Learn English Your Way'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
      expect(completeCalls, 0);

      await tester.tap(find.text('Get Started'));
      await tester.pump();

      expect(completeCalls, 1);
    },
  );

  testWidgets('supports narrow large-text layout without Flutter errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpIntro(
      textScaler: const TextScaler.linear(1.6),
      onCompleted: () {},
    );

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Get Started'));
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('disables duplicate completion while completion is in flight', (
    tester,
  ) async {
    var completeCalls = 0;
    await tester.pumpIntro(onCompleted: () => completeCalls += 1);

    await tester.tap(find.byKey(const Key('appIntroGetStartedButton')));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.byKey(const Key('appIntroGetStartedButton')),
    );
    expect(button.onPressed, isNull);

    await tester.tap(find.byKey(const Key('appIntroGetStartedButton')));
    expect(completeCalls, 1);
  });
}

extension on WidgetTester {
  Future<void> pumpIntro({
    required VoidCallback onCompleted,
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    return pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: textScaler),
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppIntroPage(onCompleted: onCompleted),
        ),
      ),
    );
  }
}
