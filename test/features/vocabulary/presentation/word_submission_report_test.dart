import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_audio_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/word_submission_report.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';

import '../../../app/router/navigation_capture.dart';
import '../helpers/vocabulary_fakes.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  for (final (width, scale, dark, language) in [
    (390.0, 1.0, false, 'vi'),
    (320.0, 2.0, false, 'vi'),
    (390.0, 1.0, true, 'en'),
  ]) {
    testWidgets('teacher report is readable $width/$scale/$dark', (
      tester,
    ) async {
      final playback = VocabularyFakeAudio();
      final audio = VocabularyAudioCubit(playbackRepository: playback);
      addTearDown(() async {
        final closing = audio.close();
        await tester.pump();
        await closing;
        await playback.states.close();
      });
      final opened = <int>[];
      final boundary = await _pump(
        tester,
        WordSubmissionReport(
          submission: WordSubmission(
            id: 1,
            assignmentId: 6,
            status: 'GRADED',
            submittedAt: DateTime(2026, 10, 26, 9, 30),
            teacherScore: 90,
            teacherComment: language == 'vi'
                ? 'Em ghi nhớ nghĩa của từ rất tốt. Hãy chú ý thứ tự các chữ trong từ Commute và luyện thêm cách dùng từ trong câu nhé.'
                : 'You remembered the meanings well. Review the letter order in Commute and practise using it in a sentence.',
            teacherAudioUrl: 'https://example.com/feedback.mp3',
            commentedAt: DateTime(2026, 10, 26, 10, 15),
            averageScore: 75,
            wordCount: 1,
            durationSeconds: 410,
            words: [
              SubmittedWord(
                id: 3,
                roundId: 41,
                word: 'Commute',
                score: 75,
                attempts: 2,
                wrongGameTypes: ['WORD_SCRAMBLE', 'FILL_CONTEXT'],
                completedAt: DateTime(2026, 10, 26, 9, 28),
              ),
            ],
          ),
          audio: audio,
          onOpenRound: opened.add,
        ),
        width: width,
        scale: scale,
        dark: dark,
        language: language,
      );
      expect(find.byKey(const Key('submissionTeacherComment')), findsOneWidget);
      expect(find.text('90 / 100', findRichText: true), findsOneWidget);
      final l = AppLocalizations.of(
        tester.element(find.byType(WordSubmissionReport)),
      );
      expect(find.text(l.roundTeacherScore), findsOneWidget);
      expect(find.text(l.roundAverageScore), findsOneWidget);
      expect(
        tester
            .getTopLeft(find.byKey(const Key('submissionTeacherFeedback')))
            .dy,
        lessThan(tester.getTopLeft(find.text(l.roundPracticeResults)).dy),
      );
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'submission-report-$width-$scale-$language-$dark',
      );
      final voice = find.byKey(const Key('teacherAudio'));
      await tester.ensureVisible(voice);
      await tester.tap(voice);
      await tester.pumpAndSettle();
      expect(playback.played, ['https://example.com/feedback.mp3']);
      final word = find.byKey(const ValueKey('submittedWord-3'));
      await tester.ensureVisible(word);
      await tester.tap(word);
      expect(opened, [41]);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final status in ['SUBMITTED', 'LATE', 'GRADED']) {
    testWidgets(
      'missing feedback is neutral and missing scores stay absent $status',
      (tester) async {
        final playback = VocabularyFakeAudio();
        final audio = VocabularyAudioCubit(playbackRepository: playback);
        addTearDown(() async {
          final closing = audio.close();
          await tester.pump();
          await closing;
          await playback.states.close();
        });
        await _pump(
          tester,
          WordSubmissionReport(
            submission: WordSubmission(id: 1, assignmentId: 6, status: status),
            audio: audio,
            onOpenRound: (_) {},
          ),
        );
        final l = AppLocalizations.of(
          tester.element(find.byType(WordSubmissionReport)),
        );
        expect(find.text(l.roundFeedbackPending), findsOneWidget);
        expect(find.text(l.roundTeacherScore), findsNothing);
        expect(find.text(l.roundPracticeResults), findsNothing);
        expect(find.byKey(const Key('teacherAudio')), findsNothing);
        expect(find.text('0 / 100', findRichText: true), findsNothing);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets('audio-only feedback and real zero score are preserved', (
    tester,
  ) async {
    final playback = VocabularyFakeAudio();
    final audio = VocabularyAudioCubit(playbackRepository: playback);
    addTearDown(() async {
      final closing = audio.close();
      await tester.pump();
      await closing;
      await playback.states.close();
    });
    await _pump(
      tester,
      WordSubmissionReport(
        submission: WordSubmission(
          id: 1,
          assignmentId: 6,
          status: 'GRADED',
          teacherScore: 0,
          teacherAudioUrl: 'https://example.com/feedback.mp3',
        ),
        audio: audio,
        onOpenRound: (_) {},
      ),
    );
    final l = AppLocalizations.of(
      tester.element(find.byType(WordSubmissionReport)),
    );
    expect(find.text('0 / 100', findRichText: true), findsOneWidget);
    expect(find.byKey(const Key('teacherAudio')), findsOneWidget);
    expect(find.text(l.roundFeedbackPending), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}

Future<GlobalKey> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 390,
  double scale = 1,
  bool dark = false,
  String language = 'en',
}) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final boundary = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: navigationCaptureTheme(dark ? AppTheme.dark() : AppTheme.light()),
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: true,
        ),
        child: child!,
      ),
      home: Builder(
        builder: (context) => RepaintBoundary(
          key: boundary,
          child: Scaffold(
            appBar: nexLingoAppBar(
              context,
              title: Text(AppLocalizations.of(context).roundSubmission),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return boundary;
}
