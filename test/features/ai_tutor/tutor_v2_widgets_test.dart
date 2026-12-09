import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';
import 'package:nexlingo/features/ai_tutor/presentation/navigation/tutor_presentation.dart';
import 'package:nexlingo/features/ai_tutor/presentation/pages/tutor_chat_page.dart';
import 'package:nexlingo/features/ai_tutor/presentation/pages/tutor_workspace.dart';
import 'package:nexlingo/features/ai_tutor/presentation/widgets/tutor_limit_dialog.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_result_view.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import '../../app/router/navigation_capture.dart';
import '../skill_practice/fixtures.dart';
import 'tutor_fakes.dart';
import 'tutor_route_fixture.dart';
import 'tutor_widgets_test.dart' show mount;

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));
  tearDown(AppNotification.removeCurrent);
  testWidgets(
    'tutor source pushes a lesson and Back returns to the same chat',
    (tester) async {
      final repo = FakeTutorRepository();
      final realtime = FakeTutorRealtime();
      addTearDown(realtime.close);
      repo.history = [
        tutorMessage(
          11,
          status: TutorMessageStatus.completed,
          content: 'Review this grammar point [1].',
          citations: const [
            TutorCitation(
              number: 1,
              sourceType: 'GRAMMAR_POINT',
              sourceId: 16,
              title: 'Present perfect',
            ),
          ],
        ),
      ];
      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (_, _, shell) => Scaffold(body: shell),
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/home',
                    builder: (_, _) => const Scaffold(body: Text('Home')),
                  ),
                  GoRoute(
                    path: '${TutorLocations.root}/:id',
                    builder: (_, _) => TutorChatPage(
                      repository: repo,
                      realtime: realtime,
                      conversationId: 1,
                    ),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/practice',
                    builder: (_, _) => const Scaffold(body: Text('Practice')),
                    routes: [
                      GoRoute(
                        path: 'exercises/grammar',
                        builder: (_, _) =>
                            const Scaffold(body: Text('Grammar lesson')),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          theme: navigationCaptureTheme(AppTheme.light(), force: true),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();
      unawaited(router.push<void>(TutorLocations.conversation(1)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('[1] Present perfect'));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/practice/exercises/grammar');
      expect(find.text('Grammar lesson'), findsOneWidget);
      expect(tester.takeException(), isNull);
      router.pop();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, TutorLocations.conversation(1));
      expect(find.text('[1] Present perfect'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/home');
      expect(find.text('Home'), findsOneWidget);
    },
  );
  testWidgets(
    'submitted question launches Tutor with actual attempt and selected item only',
    (tester) async {
      final result = ExerciseFake().completed;
      Uri? destination;
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(
              body: SingleChildScrollView(
                child: ExerciseResultView(result: result),
              ),
            ),
          ),
          GoRoute(
            path: '/ai-tutor/new',
            builder: (_, state) {
              destination = state.uri;
              return const Scaffold(body: Text('Tutor'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          theme: navigationCaptureTheme(AppTheme.light(), force: true),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();
      final selected = result.items.last.item.id;
      await tester.ensureVisible(
        find.byKey(ValueKey('result-question-$selected')),
      );
      await tester.tap(find.byKey(ValueKey('result-question-$selected')));
      await tester.pumpAndSettle();
      final action = find.byKey(const Key('askTutorAboutQuestion'));
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(destination!.queryParameters, {
        'attemptId': '${result.attemptId}',
        'itemId': '$selected',
      });
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('context is editable, handles 9515, sends again without IDs', (
    tester,
  ) async {
    final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
    addTearDown(realtime.close);
    repo.onSend = (_) async => const Result.failure(
      AppFailure(
        code: AppErrorCode.validation,
        message: 'private',
        cause: TutorIssue(9515),
      ),
    );
    repo.onUsage = () async =>
        const Result.success(TutorUsage(limit: 10, used: 3, remaining: 7));
    final boundary = GlobalKey();
    await mount(
      tester,
      TutorWorkspace(
        repository: repo,
        realtime: realtime,
        questionContext: const TutorQuestionContext(
          attemptId: 812,
          itemId: 4410,
        ),
      ),
      boundary: boundary,
    );
    final l = AppLocalizations.of(tester.element(find.byType(TutorWorkspace)));
    final composer = find.byKey(const Key('tutorComposer'));
    expect(
      tester.widget<TextField>(composer).controller!.text,
      l.tutorQuestionPrompt,
    );
    expect(repo.sent, isEmpty);
    expect(find.text(l.tutorRemaining(7)), findsNothing);
    expect(find.text(l.tutorDisclaimer), findsOneWidget);
    await captureNavigation(tester, boundary, 'tutor-v2-context');
    await tester.enterText(composer, 'Explain my answer');
    await tester.pump();
    await tester.tap(find.byTooltip(l.tutorSend));
    await tester.pump();
    expect(repo.sent.single.context!.itemId, 4410);
    expect(find.text(l.tutorWithoutContext), findsOneWidget);
    expect(
      tester.widget<TextField>(composer).controller!.text,
      'Explain my answer',
    );
    await tester.tap(find.text(l.tutorWithoutContext));
    await tester.pump();
    repo.onSend = null;
    await tester.tap(find.byTooltip(l.tutorSend));
    await tester.pump();
    expect(repo.sent.last.context, isNull);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  for (final dark in [false, true]) {
    testWidgets('removed document keeps history and new chat works dark=$dark', (
      tester,
    ) async {
      final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
      addTearDown(realtime.close);
      repo.current = TutorConversation(id: 1, documentRemoved: true);
      repo.history = [
        tutorMessage(
          11,
          content: 'Your previous answer',
          status: TutorMessageStatus.completed,
        ),
      ];
      final boundary = GlobalKey();
      await mountTutorRoutes(
        tester,
        repo,
        realtime,
        initialLocation: '/ai-tutor/1',
        size: const Size(320, 740),
        scale: 1.6,
        dark: dark,
        boundary: boundary,
      );
      final l = AppLocalizations.of(
        tester.element(find.byType(TutorWorkspace)),
      );
      expect(
        find.textContaining('Your previous answer', findRichText: true),
        findsWidgets,
      );
      expect(find.text(l.tutorRemoved), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('tutorComposer')))
            .enabled,
        isFalse,
      );
      await captureNavigation(tester, boundary, 'tutor-v2-removed-$dark');
      repo.current = TutorConversation(id: 2);
      repo.history = [];
      await tester.tap(find.widgetWithText(TextButton, l.tutorNew));
      await tester.pumpAndSettle();
      expect(repo.creates, 0);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('tutorComposer')))
            .enabled,
        isTrue,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      // The shared socket releases its last visible route after a grace period.
      await tester.pump(const Duration(milliseconds: 200));
    });
  }
  for (final upgrade in <String?>[null, 'PREMIUM']) {
    testWidgets('limit dialog upgrade only for explicit target $upgrade', (
      tester,
    ) async {
      final boundary = GlobalKey();
      await mount(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showTutorLimit(
                context,
                TutorIssue(
                  9513,
                  resetAt: DateTime(2026, 11, 28),
                  upgradeTo: upgrade,
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
        size: const Size(320, 740),
        scale: 1.6,
        boundary: boundary,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.byType(FilledButton),
        upgrade == null ? findsNothing : findsOneWidget,
      );
      await captureNavigation(
        tester,
        boundary,
        'tutor-v2-limit-${upgrade ?? 'none'}',
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
