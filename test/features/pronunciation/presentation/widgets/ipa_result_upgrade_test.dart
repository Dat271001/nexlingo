import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_assessment_presentation.dart';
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
                      scoreLevel: 'Needs_practice',
                      fluencyScore: 85,
                      completenessScore: 90,
                      syllableScores: [
                        IpaSyllableScore(
                          syllable: 'hə',
                          accuracyScore: 82,
                          color: 'GREEN',
                          scoreLevel: 'Excellent',
                        ),
                        IpaSyllableScore(
                          syllable: 'ləʊ',
                          accuracyScore: 70,
                          color: 'UNKNOWN',
                          scoreLevel: 'NEW_BACKEND_LEVEL_WITH_LONG_DESCRIPTION',
                        ),
                      ],
                      phonemeScores: [
                        IpaPhonemeScore(
                          phoneme: 'ə',
                          accuracyScore: 70,
                          scoreLevel: 'needs-practice',
                          color: 'ORANGE',
                          errorType: 'MISPRONUNCIATION',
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
        expect(find.text(l.ipaMasteryNeedsPractice), findsNWidgets(2));
        expect(find.text('Needs_practice'), findsNothing);
        expect(find.text(l.ipaErrorMispronunciation), findsOneWidget);
        expect(
          find.text(l.ipaScoreOther('new backend level with long description')),
          findsOneWidget,
        );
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
  testWidgets(
    'codes tolerate null, mixed separators and future values without guessing scores',
    (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (value) {
              context = value;
              return const SizedBox();
            },
          ),
        ),
      );
      final l = AppLocalizations.of(context);
      final colors = Theme.of(context).extension<AppColorScheme>()!;
      for (final code in [
        'Needs_practice',
        'needs-practice',
        ' needs practice ',
        'needsPractice',
      ]) {
        expect(ipaScoreLevelLabel(context, code), 'Cần luyện tập');
      }
      expect(ipaScoreLevelLabel(context, null), isNull);
      expect(ipaScoreLevelLabel(context, 'none'), l.ipaScoreNotRated);
      expect(ipaErrorTypeLabel(context, 'none'), l.ipaErrorNone);
      expect(ipaScoreLevelLabel(context, '  '), isNull);
      expect(ipaErrorTypeLabel(context, null), isNull);
      expect(
        ipaErrorTypeLabel(context, 'new_error'),
        l.ipaErrorOther('new error'),
      );
      expect(ipaErrorTypeLabel(context, 'Omission'), l.ipaErrorOmission);
      expect(
        ipaAssessmentColor(context, color: 'RED', level: 'EXCELLENT'),
        Theme.of(context).colorScheme.error,
      );
      expect(
        ipaAssessmentColor(context, color: 'GRAY', level: 'EXCELLENT'),
        colors.muted,
      );
      expect(
        ipaAssessmentColor(context, color: 'GREY', level: 'GOOD'),
        colors.muted,
      );
      expect(ipaAssessmentColor(context, level: 'EXCELLENT'), colors.success);
      expect(
        ipaAssessmentColor(context, level: 'NEEDS_PRACTICE'),
        colors.warning,
      );
      expect(
        ipaAssessmentColor(context, color: 'new_color', level: 'new_level'),
        colors.muted,
      );
      expect(ipaAssessmentColor(context), colors.muted);

      // Verify Vietnamese localized copy for all 8 backend IPA error codes.
      AppFailure failureWithCode(int code, {int? retryAfter}) => AppFailure(
        code: AppErrorCode.validation,
        message: 'raw',
        cause: retryAfter != null
            ? IpaRateLimit(code: code, retryAfterSeconds: retryAfter)
            : IpaApiError(code: code),
      );
      expect(
        ipaLocalizedApiFailureMessage(context, failureWithCode(8112)),
        'Không phát hiện tiếng nói, bạn hãy nói to và rõ hơn nhé.',
      );
      expect(
        ipaLocalizedApiFailureMessage(context, failureWithCode(5010)),
        l.ipaErrorUnsupportedAudioFormat,
      );
      expect(
        ipaLocalizedApiFailureMessage(context, failureWithCode(5012)),
        l.ipaErrorEmptyOrCorruptedAudio,
      );
      expect(
        ipaLocalizedApiFailureMessage(
          context,
          failureWithCode(4029, retryAfter: 15),
        ),
        '${l.ipaRateLimited} ${l.ipaRetryAfter(15)}',
      );
      expect(
        ipaLocalizedApiFailureMessage(context, failureWithCode(6001)),
        l.ipaErrorQuotaExceeded,
      );
      expect(
        ipaLocalizedApiFailureMessage(context, failureWithCode(5013)),
        l.ipaErrorServiceUnavailable,
      );
      expect(
        ipaLocalizedApiFailureMessage(context, failureWithCode(9101)),
        l.ipaErrorPhonemeNotFound,
      );
      expect(
        ipaLocalizedApiFailureMessage(context, failureWithCode(9105)),
        l.ipaErrorPracticeLogNotFound,
      );
    },
  );

  testWidgets('missing result data stays unassessed and both exits work', (
    tester,
  ) async {
    var again = 0;
    var done = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: IpaPracticeResultPanel(
            result: const IpaPracticeResult(phonemeScores: []),
            onPracticeAgain: () => again++,
            onDone: () => done++,
          ),
        ),
      ),
    );
    expect(find.text('--'), findsOneWidget);
    expect(find.text('0'), findsNothing);
    expect(find.text('Stress needs work'), findsNothing);
    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byKey(const Key('ipaOverallScoreRing')),
          )
          .value,
      0,
    );
    await tester.tap(find.byKey(const Key('ipaPracticeAgainButton')));
    await tester.tap(find.byKey(const Key('ipaPracticeDoneButton')));
    expect(again, 1);
    expect(done, 1);
  });
  testWidgets(
    'reference meters preserve zero and clamp drawing without changing returned scores',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: IpaPracticeResultPanel(
                result: const IpaPracticeResult(
                  overallScore: 0,
                  fluencyScore: -2,
                  completenessScore: 105,
                  scoreLevel: 'NONE',
                  phonemeScores: [],
                ),
                onPracticeAgain: () {},
                onDone: () {},
              ),
            ),
          ),
        ),
      );
      expect(find.text('0'), findsNWidgets(2));
      expect(find.text('-2'), findsOneWidget);
      expect(find.text('105'), findsOneWidget);
      expect(find.text('Not classified'), findsOneWidget);
      expect(
        tester
            .widgetList<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .map((widget) => widget.value),
        [0, 0, 1],
      );
      expect(find.byType(Switch), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
