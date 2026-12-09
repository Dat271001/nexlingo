import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';
import 'package:nexlingo/features/ai_tutor/presentation/navigation/tutor_presentation.dart';
import 'package:nexlingo/features/ai_tutor/presentation/pages/tutor_chat_page.dart';
import 'package:nexlingo/features/ai_tutor/presentation/pages/tutor_list_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_host.dart';
import '../../app/router/navigation_capture.dart';
import 'tutor_fakes.dart';

Future<void> mount(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(390, 844),
  double scale = 1,
  bool dark = false,
  GlobalKey? boundary,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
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
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: AppNotificationHost(
          child: RepaintBoundary(key: boundary, child: child!),
        ),
      ),
      home: page,
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));
  tearDown(AppNotification.removeCurrent);
  testWidgets(
    'empty prompts fill draft and processing documents cannot summarize',
    (tester) async {
      final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
      addTearDown(realtime.close);
      final doc = TutorDocument(
        id: 70,
        title: 'Lesson notes.pdf',
        status: TutorDocumentStatus.processing,
        fileType: 'PDF',
        truncated: true,
        expiresAt: DateTime(2027, 1, 1),
      );
      repo.current = TutorConversation(
        id: 1,
        title: 'English practice',
        attachments: [doc],
      );
      repo.doc = doc;
      final boundary = GlobalKey();
      await mount(
        tester,
        TutorChatPage(repository: repo, realtime: realtime, conversationId: 1),
        boundary: boundary,
      );
      expect(find.text('Giúp tôi sửa một câu tiếng Anh.'), findsOneWidget);
      expect(find.text('Giúp tôi học từ vựng theo ngữ cảnh.'), findsOneWidget);
      await tester.tap(
        find.text('Giải thích cách dùng thì hiện tại hoàn thành.'),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('tutorComposer')))
            .controller!
            .text,
        contains('hiện tại hoàn thành'),
      );
      await captureNavigation(tester, boundary, 'tutor-prompts');
      await tester.tap(find.text('Tài liệu'));
      await tester.pumpAndSettle();
      expect(find.text('Lesson notes.pdf'), findsOneWidget);
      final summary = find.widgetWithText(TextButton, 'Tóm tắt');
      expect(tester.widget<TextButton>(summary).onPressed, isNull);
      expect(
        find.text('AI chỉ đọc được một phần tài liệu trong giới hạn xử lý.'),
        findsOneWidget,
      );
      await captureNavigation(tester, boundary, 'tutor-documents-processing');
      repo.doc = const TutorDocument(
        id: 70,
        title: 'Lesson notes.pdf',
        status: TutorDocumentStatus.ready,
      );
      realtime.add(const TutorDocumentChanged(70));
      await tester.pump(const Duration(milliseconds: 80));
      expect(tester.widget<TextButton>(summary).onPressed, isNotNull);
      await tester.tap(summary);
      await tester.pump();
      expect(repo.sent.single.mode, TutorMessageMode.summary);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'keyboard keeps composer visible and reading history does not jump',
    (tester) async {
      final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
      addTearDown(realtime.close);
      repo.history = [
        for (var id = 1; id <= 20; id++)
          tutorMessage(
            id,
            content: 'Message $id: present perfect and past simple examples.',
            status: id == 20
                ? TutorMessageStatus.streaming
                : TutorMessageStatus.completed,
          ),
      ];
      await mount(
        tester,
        TutorChatPage(repository: repo, realtime: realtime, conversationId: 1),
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      addTearDown(tester.view.resetViewInsets);
      await tester.pump();
      expect(
        tester.getBottomLeft(find.byKey(const Key('tutorComposer'))).dy,
        lessThan(844 - 260),
      );
      final list = find.byType(ListView).first;
      await tester.drag(list, const Offset(0, 400));
      await tester.pump(const Duration(milliseconds: 400));
      final scroll = tester.widget<ListView>(list).controller!;
      final offset = scroll.offset;
      expect(offset, greaterThan(90));
      realtime.add(
        const TutorDone(
          20,
          TutorMessageStatus.completed,
          'Completed while reading earlier messages.',
        ),
      );
      await tester.pump(const Duration(milliseconds: 80));
      expect(scroll.offset, offset);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('conversation empty state has a real create action', (
    tester,
  ) async {
    final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
    addTearDown(realtime.close);
    await mount(tester, TutorListPage(repository: repo, realtime: realtime));
    expect(
      find.text('Các cuộc trò chuyện sẽ xuất hiện tại đây'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'composer rejects empty and whitespace, prompt fills draft, send/stop works',
    (tester) async {
      final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
      addTearDown(realtime.close);
      await mount(
        tester,
        TutorChatPage(repository: repo, realtime: realtime, conversationId: 1),
      );
      final send = find.byWidgetPredicate(
        (widget) => widget is IconButton && widget.tooltip == 'Gửi',
      );
      expect(tester.widget<IconButton>(send).onPressed, isNull);
      await tester.enterText(find.byKey(const Key('tutorComposer')), '   ');
      await tester.pump();
      expect(tester.widget<IconButton>(send).onPressed, isNull);
      await tester.enterText(
        find.byKey(const Key('tutorComposer')),
        'Explain present perfect',
      );
      await tester.pump();
      await tester.tap(send);
      await tester.pump();
      expect(repo.sent.single.content, 'Explain present perfect');
      expect(find.byTooltip('Dừng trả lời'), findsOneWidget);
      realtime.add(const TutorDelta(11, 2, ' perfect'));
      realtime.add(const TutorDelta(11, 1, 'Present'));
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.textContaining('Present', findRichText: true), findsWidgets);
      repo.history = [
        tutorMessage(
          11,
          content: 'Present perfect',
          status: TutorMessageStatus.cancelled,
        ),
      ];
      await tester.tap(find.byTooltip('Dừng trả lời'));
      await tester.pump();
      expect(repo.cancels, 1);
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    '9512 uses shared banner and disables composer with a check action',
    (tester) async {
      final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
      addTearDown(realtime.close);
      repo.onConversation = () async => const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'private',
          cause: TutorIssue(9512),
        ),
      );
      await mount(
        tester,
        TutorChatPage(repository: repo, realtime: realtime, conversationId: 1),
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('tutorComposer')))
            .enabled,
        isFalse,
      );
      expect(find.text('private'), findsNothing);
      expect(find.byType(FilledButton), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
  for (final status in <String?>[
    null,
    'UNSUPPORTED',
    'FAILED',
    'PENDING',
    'PROCESSING',
    'NO_TEXT',
    'READY',
  ]) {
    testWidgets(
      'material aiStatus $status is additive and does not infer access',
      (tester) async {
        await mount(
          tester,
          Scaffold(body: TutorMaterialAction(materialId: 41, aiStatus: status)),
        );
        expect(
          find.text('Hỏi AI về tài liệu này'),
          status == 'READY' ? findsOneWidget : findsNothing,
        );
        expect(
          find.text('Đang xử lý tài liệu'),
          ['PENDING', 'PROCESSING'].contains(status)
              ? findsOneWidget
              : findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final config in [
    (320.0, 1.6, false),
    (390.0, 1.0, false),
    (800.0, 2.0, true),
  ]) {
    testWidgets('render tutor Markdown sources ${config.$1} ${config.$2}', (
      tester,
    ) async {
      final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
      addTearDown(realtime.close);
      repo.history = [
        tutorMessage(
          10,
          role: TutorRole.user,
          status: TutorMessageStatus.completed,
          content: 'Khi nào dùng thì hiện tại hoàn thành?',
        ),
        tutorMessage(
          11,
          status: TutorMessageStatus.completed,
          content:
              '**Present perfect**\n\nDùng cho sự việc đã xảy ra và còn liên quan đến hiện tại [1].\n\n- I have finished my homework.\n- She has lived here since 2020.',
          citations: [
            const TutorCitation(
              number: 1,
              sourceType: 'GRAMMAR_POINT',
              sourceId: 16,
              title: 'Thì hiện tại hoàn thành',
            ),
          ],
          actions: [
            const TutorAction(
              type: 'OPEN_EXERCISE',
              id: 345,
              label: 'Luyện tập thì hiện tại hoàn thành',
            ),
          ],
        ),
      ];
      final boundary = GlobalKey();
      await mount(
        tester,
        TutorChatPage(repository: repo, realtime: realtime, conversationId: 1),
        size: Size(config.$1, 900),
        scale: config.$2,
        dark: config.$3,
        boundary: boundary,
      );
      await tester.pumpAndSettle();
      expect(find.text('[1] Thì hiện tại hoàn thành'), findsOneWidget);
      expect(find.text('Luyện tập thì hiện tại hoàn thành'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'tutor-${config.$1}-${config.$2}',
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
  test('source dispatcher follows V2 exercise navigation IDs', () {
    expect(
      tutorTarget('EXERCISE_ITEM', 4, citation: true),
      '/practice/exercises/start/4',
    );
    expect(tutorTarget('OPEN_EXERCISE', 4), '/practice/exercises/start/4');
    expect(tutorTarget('MATERIAL', 4), isNull);
    expect(
      tutorTarget('MATERIAL', 4, courseId: 7),
      '/classrooms/7?materialId=4',
    );
    expect(tutorTarget('ATTACHMENT', 4), isNull);
    expect(tutorTarget('OPEN_VOCABULARY', -4), isNull);
    expect(
      tutorTarget('OPEN_GRAMMAR', 16),
      '/practice/exercises/grammar?grammarPointId=16',
    );
  });
}
