import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_pages.dart';
import 'package:nexlingo/features/final_assessment/presentation/next_roadmap_options_dialog.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import '../../app/router/navigation_capture.dart';

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));
  test(
    'report evidence flags never present untested numeric scores as evidence',
    () {
      expect(
        finalReportLines({
          'speaking': {'inTest': false, 'score': 98},
        }),
        ['speaking: Not assessed in this test'],
      );
      expect(
        finalReportLines({
          'reading': {'score': 80, 'lowEvidence': true},
        }),
        ['reading: score: 80', 'reading: Limited evidence'],
      );
      expect(finalReportLines(null), isEmpty);
    },
  );
  for (final locale in ['en', 'vi']) {
    testWidgets(
      'options at 320px large text $locale validate before returning',
      (tester) async {
        tester.view.physicalSize = const Size(320, 720);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        NextRoadmapOptions? result;
        final boundary = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: navigationCaptureTheme(AppTheme.light(), force: true),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.6)),
              child: RepaintBoundary(key: boundary, child: child!),
            ),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () async {
                    result = await showDialog<NextRoadmapOptions>(
                      context: context,
                      builder: (_) =>
                          const NextRoadmapOptionsDialog(achievedCefr: 'B1'),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        await captureNavigation(
          tester,
          boundary,
          'next-roadmap-options-$locale',
        );
        expect(tester.takeException(), isNull);
        final target = tester.widget<DropdownButtonFormField<String>>(
          find.byKey(const Key('nextRoadmapTarget')),
        );
        expect(target.initialValue, isNull);
        await tester.enterText(
          find.byKey(const Key('nextRoadmapMinutes')),
          '121',
        );
        await tester.tap(find.byKey(const Key('nextRoadmapConfirm')));
        await tester.pumpAndSettle();
        expect(result, isNull);
        expect(find.byType(NextRoadmapOptionsDialog), findsOneWidget);
        final l = AppLocalizations.of(
          tester.element(find.byType(NextRoadmapOptionsDialog)),
        );
        expect(find.text(l.finalAssessmentMinutesRange), findsOneWidget);
        await tester.ensureVisible(find.text(l.finalAssessmentMinutesRange));
        await tester.pumpAndSettle();
        await captureNavigation(
          tester,
          boundary,
          'next-roadmap-validation-$locale',
        );
        await tester.enterText(
          find.byKey(const Key('nextRoadmapMinutes')),
          '25',
        );
        await tester.ensureVisible(find.byType(FilterChip).last);
        await tester.pumpAndSettle();
        expect(find.text(l.finalAssessmentMinutesRange), findsNothing);
        await tester.tap(find.byType(FilterChip).last);
        await tester.pump();
        await captureNavigation(
          tester,
          boundary,
          'next-roadmap-skills-$locale',
        );
        await tester.tap(find.byKey(const Key('nextRoadmapConfirm')));
        await tester.pumpAndSettle();
        expect(result!.dailyStudyMinutes, 25);
        expect(result!.targetCefr, isNull);
        expect(result!.focusSkills, ['GRAMMAR']);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
