import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_practice_result_panel.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import '../../../../app/router/navigation_capture.dart';

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));
  for (final locale in ['vi', 'en']) {
    for (final dark in [false, true]) {
      testWidgets('IPA result 320px 1.6 $locale dark=$dark', (tester) async {
        tester.view.physicalSize = const Size(320, 820);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final boundary = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            theme: navigationCaptureTheme(
              dark ? AppTheme.dark() : AppTheme.light(),
              force: true,
            ),
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.6)),
              child: RepaintBoundary(key: boundary, child: child!),
            ),
            home: Scaffold(
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: IpaPracticeResultPanel(
                    result: const IpaPracticeResult(
                      overallScore: 82,
                      syllableScores: [
                        IpaSyllableScore(
                          syllable: 'hə',
                          accuracyScore: 82,
                          color: 'GREEN',
                        ),
                        IpaSyllableScore(
                          syllable: 'ləʊ',
                          accuracyScore: 70,
                          color: 'UNKNOWN',
                        ),
                      ],
                      phonemeScores: [
                        IpaPhonemeScore(
                          phoneme: 'ə',
                          accuracyScore: 70,
                          expectedPhoneme: 'ə',
                          recognizedPhoneme: 'ʌ',
                          correctionHint:
                              'Relax your tongue and keep the sound short.',
                        ),
                      ],
                    ),
                    onPracticeAgain: () {},
                    onDone: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final l = AppLocalizations.of(
          tester.element(find.byType(IpaPracticeResultPanel)),
        );
        expect(find.text(l.ipaPracticeStressNeedsWork), findsNothing);
        expect(find.text('hə'), findsOneWidget);
        expect(find.text('ʌ'), findsOneWidget);
        expect(
          find.text('Relax your tongue and keep the sound short.'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await captureNavigation(tester, boundary, 'ipa-result-$locale-$dark');
        await tester.ensureVisible(
          find.byKey(const Key('ipaPracticeDoneButton')),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          boundary,
          'ipa-result-actions-$locale-$dark',
        );
      });
    }
  }
}
