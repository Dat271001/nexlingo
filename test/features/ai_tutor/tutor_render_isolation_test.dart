import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';
import 'package:nexlingo/features/ai_tutor/presentation/pages/tutor_chat_page.dart';
import 'package:nexlingo/features/ai_tutor/presentation/pages/tutor_list_page.dart';
import 'package:nexlingo/features/ai_tutor/presentation/pages/tutor_workspace.dart';
import 'package:nexlingo/features/ai_tutor/presentation/widgets/tutor_composer.dart';
import 'package:nexlingo/features/ai_tutor/presentation/widgets/tutor_message.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../../app/router/navigation_capture.dart';
import 'tutor_fakes.dart';
import 'tutor_widgets_test.dart' show mount;

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));
  tearDown(AppNotification.removeCurrent);

  for (final reducedMotion in [false, true]) {
    testWidgets(
      'received chunks reveal without delaying final Markdown, reduced motion=$reducedMotion',
      (tester) async {
        final message = ValueNotifier(tutorMessage(9));
        addTearDown(message.dispose);
        await mount(
          tester,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(disableAnimations: reducedMotion),
              child: Scaffold(
                body: ValueListenableBuilder(
                  valueListenable: message,
                  builder: (_, value, _) => TutorMessageView(message: value),
                ),
              ),
            ),
          ),
        );
        const chunk =
            'A real answer arriving from the server in one large chunk, with more details.';
        message.value = tutorMessage(9, content: chunk);
        await tester.pump();
        String displayed() =>
            tester.widget<MarkdownBody>(find.byType(MarkdownBody)).data;
        expect(find.text(chunk), findsOneWidget);
        expect(find.byType(MarkdownBody), findsNothing);
        await tester.pump(const Duration(milliseconds: 32));
        expect(find.text(chunk), findsOneWidget);
        const finalText =
            '## Example\n\n**Present perfect**\n\n> I have finished [1] [42].';
        message.value = tutorMessage(
          9,
          content: finalText,
          status: TutorMessageStatus.completed,
          citations: const [
            TutorCitation(
              number: 1,
              sourceType: 'DOCUMENT',
              sourceId: 3,
              title: 'Lesson',
            ),
          ],
        );
        await tester.pump();
        expect(displayed(), finalText);
        expect(find.byIcon(Icons.copy_outlined), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets('deltas rebuild only the active message and preserve old rows', (
    tester,
  ) async {
    final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
    addTearDown(realtime.close);
    repo.history = [
      tutorMessage(
        1,
        content: 'Earlier answer',
        status: TutorMessageStatus.completed,
      ),
    ];
    await mount(
      tester,
      TutorChatPage(repository: repo, realtime: realtime, conversationId: 1),
    );
    final l = AppLocalizations.of(tester.element(find.byType(TutorChatPage)));
    final oldRow = find.byWidgetPredicate(
      (w) => w is TutorMessageView && w.message.id == 1,
    );
    final oldState = tester.state(oldRow);
    await tester.enterText(
      find.byKey(const Key('tutorComposer')),
      'Explain this',
    );
    await tester.pump();
    await tester.tap(find.byTooltip(l.tutorSend));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.state(oldRow), same(oldState));
    final composer = tester.widget<TutorComposer>(find.byType(TutorComposer));
    final oldWidget = tester.widget<TutorMessageView>(oldRow);
    final toolbar = tester.widget<AppBar>(find.byType(AppBar));
    final list = tester.widget<ListView>(find.byType(ListView));
    for (var sequence = 1; sequence <= 3; sequence++) {
      realtime.add(TutorDelta(11, sequence, 'Word$sequence '));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pump();
      expect(
        tester.widget<TutorComposer>(find.byType(TutorComposer)),
        same(composer),
      );
      expect(tester.widget<TutorMessageView>(oldRow), same(oldWidget));
      expect(tester.widget<AppBar>(find.byType(AppBar)), same(toolbar));
      expect(tester.widget<ListView>(find.byType(ListView)), same(list));
    }
    expect(
      find.textContaining('Word1 Word2 Word3', findRichText: true),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('drawer retains controller and rows during reopen refresh', (
    tester,
  ) async {
    final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
    addTearDown(realtime.close);
    repo.page = TutorConversationPage(
      [TutorConversation(id: 2, title: 'Saved lesson')],
      0,
      1,
    );
    await mount(tester, TutorWorkspace(repository: repo, realtime: realtime));
    final l = AppLocalizations.of(tester.element(find.byType(TutorWorkspace)));
    await tester.tap(find.byTooltip(l.tutorHistory));
    await tester.pumpAndSettle();
    final controller = tester
        .widget<TutorListPage>(find.byType(TutorListPage))
        .controller;
    tester
        .state<TutorWorkspaceState>(find.byType(TutorWorkspace))
        .dismissDrawer();
    await tester.pumpAndSettle();
    final refresh = Completer<Result<TutorConversationPage>>();
    repo.onConversations = () => refresh.future;
    await tester.tap(find.byTooltip(l.tutorHistory));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Saved lesson'), findsOneWidget);
    expect(find.byType(NexLingoSkeleton), findsNothing);
    expect(
      tester.widget<TutorListPage>(find.byType(TutorListPage)).controller,
      same(controller),
    );
    refresh.complete(Result.success(repo.page));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  for (final config in [
    (const Size(390, 844), 1.0, false),
    (const Size(320, 640), 1.6, false),
    (const Size(800, 1024), 2.0, true),
  ]) {
    testWidgets('conversation render ${config.$1.width}/${config.$2}', (
      tester,
    ) async {
      final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
      addTearDown(realtime.close);
      repo.history = [
        tutorMessage(
          1,
          content: 'How do I introduce myself?',
          role: TutorRole.user,
          status: TutorMessageStatus.completed,
        ),
        tutorMessage(
          2,
          content:
              '**Try this:**\n\nHi, I am Alex. I am learning English.\n\n- Keep your introduction short.\n- Ask a question to continue the conversation.',
          status: TutorMessageStatus.completed,
        ),
      ];
      final boundary = GlobalKey();
      await mount(
        tester,
        TutorWorkspace(repository: repo, realtime: realtime, conversationId: 1),
        size: config.$1,
        scale: config.$2,
        dark: config.$3,
        boundary: boundary,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'tutor-clean-${config.$1.width}',
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
