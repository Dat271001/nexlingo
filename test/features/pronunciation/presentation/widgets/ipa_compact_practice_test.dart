import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_practice_screen.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../../../app/router/navigation_capture.dart';
import 'ipa_practice_screen_test.dart' as fixture;

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));
  for (final size in [
    const Size(390, 844),
    const Size(320, 568),
    const Size(1024, 768),
  ]) {
    for (final dark in [false, true]) {
      testWidgets('compact practice lifecycle $size dark=$dark', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final boundary = GlobalKey();
        final recording = fixture.FakeAudioRecordingRepository();
        await tester.pumpWidget(
          MaterialApp(
            theme: navigationCaptureTheme(
              dark ? AppTheme.dark() : AppTheme.light(),
              force: true,
            ),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(size.width == 320 ? 1.6 : 1),
              ),
              child: RepaintBoundary(key: boundary, child: child!),
            ),
            home: IpaPracticeScreen(
              phonemeId: 1,
              exampleWordId: 10,
              repository: fixture.FakePronunciationLearningRepository(
                submitResult: const IpaPracticeResult(
                  overallScore: 68,
                  fluencyScore: 72,
                  completenessScore: 90,
                  scoreLevel: 'NEEDS_PRACTICE',
                  stressCorrect: false,
                  syllableScores: [
                    IpaSyllableScore(
                      syllable: 'siː',
                      accuracyScore: 68,
                      color: 'ORANGE',
                      scoreLevel: 'NEEDS_PRACTICE',
                    ),
                  ],
                  phonemeScores: [
                    IpaPhonemeScore(
                      phoneme: 's',
                      errorType: 'NONE',
                      accuracyScore: 92,
                      color: 'GREEN',
                      scoreLevel: 'GOOD',
                    ),
                    IpaPhonemeScore(
                      phoneme: 'iː',
                      accuracyScore: 56,
                      color: 'RED',
                      scoreLevel: 'NEEDS_PRACTICE',
                      expectedPhoneme: 'iː',
                      recognizedPhoneme: 'ɪ',
                      errorType: 'SUBSTITUTION',
                      correctionHint:
                          'Kéo dài nguyên âm và giữ lưỡi ở phía trước.',
                    ),
                  ],
                ),
              ),
              recordingRepository: recording,
              playbackRepository: fixture.FakeAudioPlaybackRepository(),
              permissionRepository: fixture.FakePermissionRepository.granted(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find
              .byKey(const Key('ipaPracticeStartRecordingButton'))
              .hitTestable(),
          findsOneWidget,
        );
        await captureNavigation(tester, boundary, 'ready-${size.width}-$dark');
        await fixture.startActiveRecording(tester);
        final targetBeforeTick = tester.widget(find.text('sheep'));
        recording.emitDuration(const Duration(seconds: 3));
        recording.emitAmplitude(.65);
        await tester.pumpAndSettle();
        expect(find.text('00:03'), findsOneWidget);
        expect(
          identical(tester.widget(find.text('sheep')), targetBeforeTick),
          isTrue,
        );
        await captureNavigation(
          tester,
          boundary,
          'recording-${size.width}-$dark',
        );
        await fixture.stopActiveRecording(tester);
        await captureNavigation(
          tester,
          boundary,
          'recorded-${size.width}-$dark',
        );
        final submit = find.byKey(const Key('ipaPracticeSubmitButton'));
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await fixture.pumpUntilFound(
          tester,
          find.byKey(const Key('ipaPracticeResultPanel')),
        );
        await tester.pumpAndSettle();
        await captureNavigation(tester, boundary, 'result-${size.width}-$dark');
        await tester.ensureVisible(
          find.byKey(const Key('ipaPracticeAgainButton')),
        );
        await tester.pumpAndSettle();
        await captureNavigation(
          tester,
          boundary,
          'result-details-${size.width}-$dark',
        );
        await tester.tap(find.byKey(const Key('ipaPracticeAgainButton')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('ipaPracticeReady')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
