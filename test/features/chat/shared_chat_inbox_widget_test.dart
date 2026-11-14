import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/chat_routes.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/chat/domain/chat.dart';
import 'package:nexlingo/features/chat/presentation/chat_inbox_cubit.dart';
import 'package:nexlingo/features/chat/presentation/chat_pages.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/domain/use_cases/classroom_use_cases.dart';
import 'package:nexlingo/features/classroom/presentation/pages/classroom_pages.dart';
import 'package:nexlingo/features/premium/domain/billing_models.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';

import '../../app/router/navigation_capture.dart';
import '../classroom/classroom_fixtures.dart';
import '../premium/billing_fakes.dart';
import 'chat_fakes.dart';

const _newTeacher = ChatContact(
  counterpartId: 77,
  fullName: 'Michael Brown',
  canChat: true,
);
const _newConversation = ChatConversation(
  id: 7,
  counterpartId: 77,
  counterpartName: 'Michael Brown',
  canSend: true,
);

void main() {
  setUpAll(loadNavigationCaptureFonts);
  testWidgets(
    'known thread opens immediately with its header and no duplicate metadata lookup',
    (tester) async {
      final chat = ChatFake()..pendingHistory = Completer();
      final billing = FakeBillingRepository([])..plan = BillingPlan.proMax;
      final harness = await _mount(tester, chat, billing, initial: '/messages');
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.refresh_rounded),
        ),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey('teacher-15')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(harness.router.state.uri.path, '/messages/1');
      expect(
        find.descendant(
          of: find.byType(ChatDetailPage),
          matching: find.text('John Smith'),
        ),
        findsOneWidget,
      );
      expect(chat.conversationCalls, 0);
      expect(
        tester.widget<TextField>(find.byKey(const Key('chatComposer'))).enabled,
        isFalse,
      );
      chat.pendingHistory!.complete(Result.success([chatMessage(5)]));
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(
        find.byKey(const Key('chatComposer')),
      );
      expect(field.enabled, isTrue);
      expect(
        (field.decoration!.enabledBorder! as OutlineInputBorder).borderRadius,
        BorderRadius.circular(24),
      );
      expect(find.byIcon(Icons.attach_file_rounded), findsOneWidget);
      await harness.dispose(tester);
    },
  );

  testWidgets(
    'a conversation snapshot from another account is never displayed',
    (tester) async {
      final chat = ChatFake()..pendingConversation = Completer();
      final billing = FakeBillingRepository([])..plan = BillingPlan.proMax;
      final harness = await _mount(tester, chat, billing);
      await tester.pumpAndSettle();
      unawaited(
        harness.router.push(
          '/messages/1',
          extra: const ChatConversationEntry(
            'another-account',
            chatConversation,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('John Smith'), findsNothing);
      expect(chat.conversationCalls, 1);
      chat.pendingConversation!.complete(
        const Result.success(chatConversation),
      );
      await tester.pumpAndSettle();
      expect(find.text('John Smith'), findsOneWidget);
      await harness.dispose(tester);
    },
  );
  for (final plan in BillingPlan.values) {
    for (final location in ['/classrooms', '/classrooms/10']) {
      testWidgets(
        'all plans see shared messages entry: ${plan.value} $location',
        (tester) async {
          final chat = ChatFake();
          final billing = FakeBillingRepository([])..plan = plan;
          final harness = await _mount(
            tester,
            chat,
            billing,
            initial: location,
          );
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('openChatInbox')), findsOneWidget);
          expect(chat.contactsCalls, 0);
          await tester.tap(find.byKey(const Key('openChatInbox')));
          await tester.pumpAndSettle();
          expect(
            harness.router.state.uri.path,
            plan == BillingPlan.proMax ? '/messages' : '/premium',
          );
          expect(chat.openCalls, 0);
          expect(AppNotification.listenable.value, isNull);
          if (plan != BillingPlan.proMax) expect(chat.contactsCalls, 0);
          await harness.dispose(tester);
        },
      );
    }
  }

  for (final (width, scale, language, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 1.6, 'vi', false),
    (320.0, 2.0, 'en', true),
  ]) {
    testWidgets(
      'teacher inbox deduplicates pairs and renders compact rows $width/$scale/$language',
      (tester) async {
        tester.view.physicalSize = Size(width, 820);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final chat = ChatFake()
          ..listedConversations = [
            ChatConversation(
              id: 1,
              counterpartId: 15,
              counterpartName: 'John Smith',
              lastMessageId: 11,
              lastMessageContent: 'Your speaking feedback is ready.',
              lastMessageAt: DateTime(2026, 11, 13, 10, 30),
              unreadCount: 3,
              canSend: true,
            ),
            ChatConversation(
              id: 2,
              counterpartId: 42,
              counterpartName: 'Emma Wilson',
              lastMessageContent: 'See you in our next class!',
              lastMessageAt: DateTime(2026, 11, 12, 9),
              canSend: true,
            ),
          ]
          ..contactsResult = const Result.success([
            ChatContact(
              counterpartId: 15,
              fullName: 'John Smith',
              courseNames: ['Course A', 'Course B'],
              canChat: true,
            ),
            ChatContact(
              counterpartId: 42,
              fullName: 'Emma Wilson',
              canChat: true,
            ),
            _newTeacher,
          ]);
        final billing = FakeBillingRepository([])..plan = BillingPlan.proMax;
        final harness = await _mount(
          tester,
          chat,
          billing,
          scale: scale,
          language: language,
          dark: dark,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('openChatInbox')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('teacher-15')), findsOneWidget);
        expect(find.byKey(const ValueKey('teacher-42')), findsOneWidget);
        expect(find.byKey(const ValueKey('teacher-77')), findsOneWidget);
        expect(find.byType(BottomSheet), findsNothing);
        expect(chat.openCalls, 0);
        expect(chat.cursors, isEmpty);
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          harness.capture,
          'shared-inbox-$width-$scale-$language-$dark',
        );
        chat.pendingOpen = Completer();
        await tester.tap(find.byKey(const ValueKey('teacher-77')));
        await tester.tap(find.byKey(const ValueKey('teacher-77')));
        expect(chat.openCalls, 1);
        chat.detail = _newConversation;
        chat.pendingOpen!.complete(const Result.success(_newConversation));
        await tester.pumpAndSettle();
        expect(harness.router.state.uri.path, '/messages/7');
        expect(chat.openedCounterpartIds, [77]);
        expect(find.byType(ChatDetailPage), findsOneWidget);
        expect(AppNotification.listenable.value, isNull);
        expect(tester.takeException(), isNull);
        await harness.dispose(tester);
      },
    );
  }

  testWidgets(
    'stale contact permission 9451 opens upgrade without red banner',
    (tester) async {
      final chat = ChatFake()
        ..listedConversations = []
        ..contactsResult = const Result.success([_newTeacher])
        ..openResult = const Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Upgrade',
            cause: ChatIssue(9451),
          ),
        );
      final billing = FakeBillingRepository([])..plan = BillingPlan.proMax;
      final harness = await _mount(tester, chat, billing, initial: '/messages');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('teacher-77')));
      await tester.pumpAndSettle();
      expect(harness.router.state.uri.path, '/premium');
      expect(AppNotification.listenable.value, isNull);
      await harness.dispose(tester);
    },
  );

  testWidgets(
    'contacts API plan denial navigates once without an error banner',
    (tester) async {
      final chat = ChatFake()
        ..contactsResult = const Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Upgrade',
            cause: ChatIssue(9451),
          ),
        );
      final billing = FakeBillingRepository([])..plan = BillingPlan.proMax;
      final harness = await _mount(tester, chat, billing, initial: '/messages');
      await tester.pumpAndSettle();
      expect(harness.router.state.uri.path, '/premium');
      expect(AppNotification.listenable.value, isNull);
      expect(chat.openCalls, 0);
      await harness.dispose(tester);
    },
  );

  testWidgets('detail plan denial opens upgrade without an error banner', (
    tester,
  ) async {
    final chat = ChatFake()
      ..conversationResult = const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Upgrade',
          cause: ChatIssue(9451),
        ),
      );
    final billing = FakeBillingRepository([])..plan = BillingPlan.proMax;
    final harness = await _mount(tester, chat, billing, initial: '/messages/1');
    await tester.pumpAndSettle();
    expect(harness.router.state.uri.path, '/premium');
    expect(AppNotification.listenable.value, isNull);
    await harness.dispose(tester);
  });

  testWidgets('a late plan check does not navigate after leaving the course', (
    tester,
  ) async {
    final chat = ChatFake(), billing = _DeferredBilling();
    final harness = await _mount(tester, chat, billing);
    unawaited(harness.router.push('/classrooms/10'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openChatInbox')));
    harness.router.pop();
    await tester.pumpAndSettle();
    billing.gate.complete(const Result.success(BillingPlan.proMax));
    await tester.pumpAndSettle();
    expect(harness.router.state.uri.path, '/classrooms');
    expect(chat.openCalls, 0);
    await harness.dispose(tester);
  });

  testWidgets('network failure does not incorrectly upsell the learner', (
    tester,
  ) async {
    final chat = ChatFake();
    final billing = FakeBillingRepository([])
      ..planResult = const Result.failure(
        AppFailure(code: AppErrorCode.networkUnavailable, message: 'Offline'),
      );
    final harness = await _mount(tester, chat, billing);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openChatInbox')));
    await tester.pumpAndSettle();
    expect(harness.router.state.uri.path, '/classrooms');
    expect(AppNotification.listenable.value, isNotNull);
    expect(chat.openCalls, 0);
    await harness.dispose(tester);
  });
}

Future<_Harness> _mount(
  WidgetTester tester,
  ChatFake chat,
  FakeBillingRepository billing, {
  String initial = '/classrooms',
  double scale = 1,
  String language = 'vi',
  bool dark = false,
}) async {
  final realtime = ChatRealtimeFake();
  final inbox = ChatInboxCubit(chat, realtime, billing: billing)..bind('56');
  final classes = ClassroomFake()
    ..courseResult = Result.success(
      StudentCourse(
        id: 10,
        name: 'English course',
        active: true,
        requiredPlan: billing.plan.value,
      ),
    );
  final capture = GlobalKey();
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: '/classrooms',
        builder: (_, _) => ClassroomsPage(
          useCases: ClassroomUseCases(classes),
          messagesAction: const ChatInboxButton(),
        ),
      ),
      GoRoute(
        path: '/classrooms/:courseId',
        builder: (_, _) => ClassroomDetailPage(
          courseId: 10,
          useCases: ClassroomUseCases(classes),
          chatActionBuilder: (_, _) => const ChatInboxButton(showLabel: true),
          assignmentsBuilder: (_, _) => const SizedBox(),
          onTopic: (_, _) {},
          onUpgrade: () {},
        ),
      ),
      GoRoute(
        path: '/premium',
        builder: (_, _) => const Scaffold(body: Text('Upgrade plan')),
      ),
      ...chatRoutes(),
    ],
  );
  addTearDown(() async {
    await inbox.close();
    await realtime.dispose();
  });
  await tester.pumpWidget(
    BlocProvider.value(
      value: inbox,
      child: MaterialApp.router(
        routerConfig: router,
        theme: navigationCaptureTheme(
          dark ? AppTheme.dark() : AppTheme.light(),
        ),
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => RepaintBoundary(
          key: capture,
          child: MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
        ),
      ),
    ),
  );
  return _Harness(inbox, router, capture);
}

class _Harness {
  _Harness(this.inbox, this.router, this.capture);
  final ChatInboxCubit inbox;
  final GoRouter router;
  final GlobalKey capture;
  Future<void> dispose(WidgetTester tester) async {
    AppNotification.removeCurrent();
    await tester.pumpWidget(const SizedBox());
    router.dispose();
    inbox.bind(null);
  }
}

class _DeferredBilling extends FakeBillingRepository {
  _DeferredBilling() : super([]);
  final gate = Completer<Result<BillingPlan>>();
  @override
  Future<Result<BillingPlan>> currentPlan() => gate.future;
}
