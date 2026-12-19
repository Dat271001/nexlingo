import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_cubit.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_entry.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_pages.dart';
import 'package:nexlingo/features/placement_test/domain/entities/assessment_skill_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_host.dart';
import '../../app/router/navigation_capture.dart';
import '../../helpers/fakes/fake_onboarding_repository.dart';
import 'final_assessment_fixtures.dart';

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));
  tearDown(AppNotification.removeCurrent);
  testWidgets(
    'legacy report keeps CEFR but explains suppressed score comparison',
    (tester) async {
      final repo = FakeFinalRepository()
        ..currentReport = const FinalReport(
          id: 8,
          status: 'READY',
          cefrBefore: 'A2',
          cefrAfter: 'B1',
          skills: {
            'reading': {'cefr': 'B1', 'score': 62.25, 'delta': 12},
            'speaking': {'inTest': false, 'score': 90},
          },
        );
      final cubit = FinalAssessmentCubit(repo, FakeOnboardingRepository());
      addTearDown(cubit.close);
      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (_, child) => AppNotificationHost(child: child!),
            home: const FinalAssessmentReportPage(id: 8),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(FinalAssessmentReportPage)),
      );
      expect(find.text('A2'), findsOneWidget);
      expect(find.text('B1'), findsOneWidget);
      expect(find.text('reading: 62.25/100'), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('finalSkillDetails')));
      await tester.tap(find.text(l.finalReportDetails));
      await tester.pumpAndSettle();
      expect(find.text('reading: 62.25/100'), findsOneWidget);
      final chart = find.byKey(const Key('finalAssessmentSkillChart'));
      final bars = find.descendant(
        of: chart,
        matching: find.byType(LinearProgressIndicator),
      );
      expect(bars, findsOneWidget);
      expect(tester.widget<LinearProgressIndicator>(bars).value, .6225);
      expect(
        find.descendant(of: chart, matching: find.text('62.25/100')),
        findsOneWidget,
      );
      expect(find.text('90.0/100'), findsNothing);
      expect(find.textContaining('delta'), findsNothing);
      expect(find.text(l.assessmentComparisonNote), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'roadmap metrics and feedback use learner labels and only tested scores',
    (tester) async {
      final repo = FakeFinalRepository()
        ..currentReport = const FinalReport(
          id: 8,
          roadmapVersion: 3,
          status: 'READY',
          cefrBefore: 'A2',
          cefrAfter: 'B1',
          overview: {
            'weeks': 4,
            'studyMinutes': 325,
            'activeDays': 17,
            'activities': 48,
          },
          skills: [
            {
              'skill': 'GRAMMAR',
              'inTest': true,
              'scoreAfter': 84,
              'cefrAfter': 'B1',
            },
            {'skill': 'SPEAKING', 'inTest': false, 'scoreAfter': 99},
          ],
          strengths: ['GRAMMAR'],
          feedback: {
            'summary': 'Bạn đã sử dụng câu điều kiện chính xác hơn.',
            'strengths': [
              {'skill': 'GRAMMAR', 'text': 'Chia động từ đúng.'},
            ],
          },
          recommendation: {
            'targetCefr': 'B2',
            'focusSkills': ['LISTENING'],
            'dailyStudyMinutes': 30,
          },
        );
      final cubit = FinalAssessmentCubit(repo, FakeOnboardingRepository());
      addTearDown(cubit.close);
      final boundary = GlobalKey();
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            theme: navigationCaptureTheme(AppTheme.light(), force: true),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RepaintBoundary(
              key: boundary,
              child: const FinalAssessmentReportPage(id: 8),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('325'), findsOneWidget);
      expect(find.textContaining('Chia động từ đúng.'), findsOneWidget);
      expect(find.textContaining('scoreAfter'), findsNothing);
      expect(find.textContaining('GRAMMAR'), findsNothing);
      expect(find.textContaining('99/100'), findsNothing);
      expect(find.text('84/100'), findsOneWidget);
      final bars = find.byType(LinearProgressIndicator);
      expect(tester.widget<LinearProgressIndicator>(bars).value, .84);
      await captureNavigation(tester, boundary, 'final-report-metrics');
      final action = find.byKey(const Key('finalRoadmapAction'));
      await tester.tap(action);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(repo.generationCalls, 1);
      expect(tester.widget<FilledButton>(action).enabled, isFalse);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('completion metadata is never borrowed by another report', (
    tester,
  ) async {
    final repo = FakeFinalRepository()
      ..access = const Result.success(finalActive)
      ..completion = const Result.success(
        FinalAssessmentCompletion(
          assessmentId: 8,
          overallCefr: 'C2',
          assessmentModel: 'BAYES_1PL_V1',
          skills: [AssessmentSkillResult(cefr: 'C2', score: 99)],
        ),
      );
    final cubit = FinalAssessmentCubit(repo, FakeOnboardingRepository());
    addTearDown(cubit.close);
    await cubit.complete(91);
    repo.currentReport = const FinalReport(
      id: 9,
      status: 'READY',
      cefrAfter: 'A2',
    );
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => AppNotificationHost(child: child!),
          home: const FinalAssessmentReportPage(id: 9),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('A2'), findsOneWidget);
    expect(find.text('C2'), findsNothing);
    expect(find.text('99/100'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  for (final language in ['en', 'vi']) {
    for (final width in [320.0, 800.0]) {
      testWidgets('Bayesian final completion $language/$width', (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = FakeFinalRepository()
          ..access = const Result.success(finalActive)
          ..completion = const Result.success(
            FinalAssessmentCompletion(
              assessmentId: 8,
              overallCefr: 'B1',
              assessmentModel: 'BAYES_1PL_V1',
              skills: [
                AssessmentSkillResult(
                  cefr: 'B1',
                  score: 62,
                  ability: 1100,
                  posteriorSd: 42,
                ),
              ],
            ),
          );
        final cubit = FinalAssessmentCubit(repo, FakeOnboardingRepository());
        addTearDown(cubit.close);
        expect(await cubit.complete(91), 8);
        final completion = cubit.state.completion;
        final capture = GlobalKey();
        await tester.pumpWidget(
          BlocProvider.value(
            value: cubit,
            child: MaterialApp(
              theme: navigationCaptureTheme(AppTheme.light()),
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.6)),
                child: RepaintBoundary(
                  key: capture,
                  child: AppNotificationHost(child: child!),
                ),
              ),
              home: const FinalAssessmentReportPage(id: 8),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(cubit.state.completion, same(completion));
        expect(find.text('62/100'), findsOneWidget);
        expect(find.textContaining('62%'), findsNothing);
        expect(find.textContaining('1100'), findsNothing);
        expect(find.textContaining('posteriorSd'), findsNothing);
        await tester.ensureVisible(find.text('62/100'));
        await tester.pumpAndSettle();
        await captureNavigation(
          tester,
          capture,
          'bayesian-final-$language-$width',
        );
        expect(tester.takeException(), isNull);
        expect(repo.completeCalls, 1);
      });
    }
  }
  test('dynamic report hides technical data and incomparable score deltas', () {
    expect(
      finalReportLines({
        'reading': {
          'cefr': 'B1',
          'score': 62,
          'ability': 1100,
          'posteriorSd': 40,
          'cefrProbabilities': {'B1': .62},
          'answeredCount': 5,
          'scoreDelta': 12,
          'assessmentModel': 'BAYES_1PL_V1',
        },
        'cefrBefore': 'A2',
        'cefrAfter': 'B1',
      }),
      [
        'reading: cefr: B1',
        'reading: 62/100',
        'cefrBefore: A2',
        'cefrAfter: B1',
      ],
    );
  });
  for (final skipped in [true, false]) {
    testWidgets('skipped report never fabricates CEFR comparison: $skipped', (
      tester,
    ) async {
      final repo = FakeFinalRepository()
        ..currentReport = FinalReport(
          id: 8,
          status: 'READY',
          cefrBefore: 'A1',
          cefrAfter: 'B1',
          skipped: skipped,
          placementSkipped: true,
        );
      final cubit = FinalAssessmentCubit(repo, FakeOnboardingRepository());
      addTearDown(cubit.close);
      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (_, child) => AppNotificationHost(child: child!),
            home: const FinalAssessmentReportPage(id: 8),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(FinalAssessmentReportPage)),
      );
      expect(find.text(l.finalAssessmentPlacementSkipped), findsOneWidget);
      expect(find.text('A1'), findsNothing);
      expect(find.text('B1'), skipped ? findsNothing : findsOneWidget);
      expect(
        find.text(l.finalAssessmentSkipped),
        skipped ? findsOneWidget : findsNothing,
      );
      expect(repo.generationCalls, 0);
      expect(tester.takeException(), isNull);
    });
  }
  for (final width in [320.0, 390.0]) {
    for (final locale in ['vi', 'en']) {
      for (final pending in [true, false]) {
        testWidgets('report $width $locale pending=$pending', (tester) async {
          tester.view.physicalSize = Size(width, 820);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final repo = FakeFinalRepository()
            ..currentReport = finalReport(
              status: pending ? 'PENDING' : 'READY',
            );
          final cubit = FinalAssessmentCubit(repo, FakeOnboardingRepository());
          addTearDown(cubit.close);
          final boundary = GlobalKey();
          await tester.pumpWidget(
            BlocProvider.value(
              value: cubit,
              child: MaterialApp(
                locale: Locale(locale),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: navigationCaptureTheme(
                  width == 320 ? AppTheme.dark() : AppTheme.light(),
                  force: true,
                ),
                builder: (context, child) => AppNotificationHost(
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(width == 320 ? 1.6 : 1),
                    ),
                    child: RepaintBoundary(key: boundary, child: child!),
                  ),
                ),
                home: const FinalAssessmentReportPage(id: 8),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull);
          expect(repo.generationCalls, 0);
          final l = AppLocalizations.of(
            tester.element(find.byType(FinalAssessmentReportPage)),
          );
          final action = find.byKey(const Key('finalRoadmapAction'));
          expect(find.text(l.finalAssessmentGenerate), findsOneWidget);
          expect(tester.widget<FilledButton>(action).enabled, !pending);
          final position = tester.getTopLeft(action);
          if (pending) {
            expect(find.text('A2'), findsNothing);
            expect(find.text('Reading comprehension'), findsNothing);
            expect(find.byKey(const Key('nextRoadmapAdjust')), findsNothing);
            expect(find.text(l.finalAssessmentRefresh), findsNothing);
            expect(find.text(l.finalAssessmentPending), findsOneWidget);
            final reads = repo.reportCalls;
            await tester
                .widget<RefreshIndicator>(
                  find.byKey(const Key('finalAssessmentReportRefresh')),
                )
                .onRefresh();
            await tester.pump();
            expect(repo.reportCalls, reads + 1);
            expect(find.text(l.finalAssessmentPending), findsOneWidget);
            expect(repo.generationCalls, 0);
          }
          await captureNavigation(
            tester,
            boundary,
            'final-report-$width-$locale-$pending',
          );
          if (pending) {
            repo.currentReport = finalReport();
            await tester.pump(const Duration(seconds: 2));
            await tester.pumpAndSettle();
            expect(find.text(l.finalAssessmentPending), findsNothing);
            expect(find.text('A2'), findsOneWidget);
            expect(tester.widget<FilledButton>(action).enabled, isTrue);
            final reads = repo.reportCalls;
            await tester.pump(const Duration(seconds: 15));
            expect(repo.reportCalls, reads);
          }
          await tester.ensureVisible(
            find.byKey(const Key('nextRoadmapAdjust')),
          );
          await tester.pumpAndSettle();
          expect(tester.getTopLeft(action), position);
          expect(repo.generationCalls, 0);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        });
      }
    }
  }
  testWidgets('Home later hides announcement but Roadmap remains available', (
    tester,
  ) async {
    final repo = FakeFinalRepository();
    final cubit = FinalAssessmentCubit(repo, FakeOnboardingRepository());
    addTearDown(cubit.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  FinalAssessmentEntry(home: true),
                  FinalAssessmentEntry(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repo.eligibilityCalls, 1);
    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('homeFinalAssessment')), findsNothing);
    expect(find.byKey(const Key('roadmapFinalAssessment')), findsOneWidget);
  });
  testWidgets(
    'intro requires explicit action, session reuses UI and completes to report',
    (tester) async {
      final repo = FakeFinalRepository();
      final onboarding = FakeOnboardingRepository();
      final cubit = FinalAssessmentCubit(repo, onboarding);
      addTearDown(cubit.close);
      final boundary = GlobalKey();
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final router = GoRouter(
        initialLocation: finalAssessmentPath,
        routes: [
          GoRoute(
            path: finalAssessmentPath,
            builder: (_, _) => const FinalAssessmentPage(),
          ),
          GoRoute(
            path: '$finalAssessmentPath/session',
            builder: (_, state) => FinalAssessmentSessionPage(
              allowStart: state.extra == true,
              playback: _Playback(),
              recording: _Recording(),
            ),
          ),
          GoRoute(
            path: '$finalAssessmentPath/report/:id',
            builder: (_, _) => const FinalAssessmentReportPage(id: 8),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp.router(
            routerConfig: router,
            theme: navigationCaptureTheme(AppTheme.light(), force: true),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => AppNotificationHost(
              child: RepaintBoundary(key: boundary, child: child!),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.startCalls, 0);
      await captureNavigation(tester, boundary, 'final-intro');
      await tester.tap(find.text('Start assessment'));
      await tester.pumpAndSettle();
      expect(repo.startCalls, 1);
      expect(find.text('Choose the correct answer.'), findsOneWidget);
      await captureNavigation(tester, boundary, 'final-session');
      repo.access = const Result.success(finalActive);
      repo.answerResult = Result.success(finalQuestion(complete: true));
      await tester.tap(find.text('Hello'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('placementSubmitAnswerButton')));
      await tester.pumpAndSettle();
      expect(repo.completeCalls, 1);
      expect(find.byType(FinalAssessmentReportPage), findsOneWidget);
      expect(onboarding.completeCallCount, 0);
      expect(repo.generationCalls, 0);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('restored terminal session waits for explicit completion', (
    tester,
  ) async {
    final repo = FakeFinalRepository()
      ..access = const Result.success(finalActive)
      ..currentQuestion = finalQuestion(complete: true);
    final cubit = FinalAssessmentCubit(repo, FakeOnboardingRepository());
    addTearDown(cubit.close);
    final router = GoRouter(
      initialLocation: '$finalAssessmentPath/session',
      routes: [
        GoRoute(
          path: '$finalAssessmentPath/session',
          builder: (_, _) => FinalAssessmentSessionPage(
            playback: _Playback(),
            recording: _Recording(),
          ),
        ),
        GoRoute(
          path: '$finalAssessmentPath/report/:id',
          builder: (_, _) => const FinalAssessmentReportPage(id: 8),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => AppNotificationHost(child: child!),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repo.startCalls, 0);
    expect(repo.nextCalls, 1);
    expect(repo.completeCalls, 0);
    final l = AppLocalizations.of(
      tester.element(find.byType(FinalAssessmentSessionPage)),
    );
    await tester.tap(
      find.widgetWithText(FilledButton, l.finalAssessmentComplete),
    );
    await tester.pumpAndSettle();
    expect(repo.completeCalls, 1);
    expect(find.byType(FinalAssessmentReportPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  test('dynamic report display tolerates unsupported nested values', () {
    expect(finalReportLines(null), isEmpty);
    expect(
      finalReportLines({
        'reading': {'cefr': 'A2'},
        'future': true,
      }),
      ['reading: cefr: A2'],
    );
  });
}

class _Playback implements AudioPlaybackRepository {
  @override
  Stream<PlaybackState> get playbackState => const Stream.empty();
  @override
  Stream<Duration> get position => const Stream.empty();
  @override
  Future<Result<void>> pause() async => const Result.success(null);
  @override
  Future<Result<void>> playFromFile(String path) async =>
      const Result.success(null);
  @override
  Future<Result<void>> playFromUrl(String url) async =>
      const Result.success(null);
  @override
  Future<Result<void>> stop() async => const Result.success(null);
}

class _Recording implements AudioRecordingRepository {
  @override
  Stream<Duration> get recordingDuration => const Stream.empty();
  @override
  Stream<double> get amplitude => const Stream.empty();
  @override
  Future<Result<void>> cancelRecording() async => const Result.success(null);
  @override
  Future<Result<void>> deleteRecording(String path) async =>
      const Result.success(null);
  @override
  Future<Result<void>> startRecording() async => const Result.success(null);
  @override
  Future<Result<RecordedAudio>> stopRecording() async =>
      const Result.failure(finalTimeout);
}
