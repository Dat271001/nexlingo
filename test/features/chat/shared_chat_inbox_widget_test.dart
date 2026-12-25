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
  testWidgets(
    'new contact replacement, send, Back, then open a group and another teacher',
    (tester) async {
      const group = ChatConversation(
        id: 15,
        counterpartId: null,
        counterpartName: 'Study group',
        canSend: true,
        members: [
          ChatMember(56, 'Me', null, false, 0),
          ChatMember(15, 'Teacher', null, true, 0),
        ],
      );
      final chat = ChatFake()
        ..listedConversations = [chatConversation]
        ..contactsResult = const Result.success([_newTeacher])
        ..openResult = const Result.success(_newConversation);
      final billing = FakeBillingRepository([])..plan = BillingPlan.proMax;
      final harness = await _mount(tester, chat, billing, initial: '/messages');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('teacher-77')));
      await tester.pumpAndSettle();
      expect(harness.router.state.uri.path, '/messages/7');
      await tester.enterText(find.byKey(const Key('chatComposer')), 'Hello');
      await tester.pump();
      await tester.tap(find.byKey(const Key('chatSend')));
      await tester.pumpAndSettle();
      expect(chat.sentIds, hasLength(1));
      harness.router.pop();
      await tester.pumpAndSettle();
      chat.listedConversations = [group, chatConversation, _newConversation];
      (harness.inbox.realtime as ChatRealtimeFake).controller.add(
        const ChatRefreshEvent(15),
      );
      await tester.pump(const Duration(milliseconds: 220));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('teacher-15')), findsOneWidget);
      await captureNavigation(tester, harness.capture, 'group-inbox');
      chat.history = [chatMessage(10, conversationId: 15)];
      await tester.tap(find.byKey(const ValueKey('group-15')));
      await tester.pumpAndSettle();
      expect(harness.router.state.uri.path, '/messages/15');
      expect(find.text('Message 10'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.group_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Teacher'), findsOneWidget);
      expect(find.byIcon(Icons.person_remove_outlined), findsNothing);
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pumpAndSettle();
      await tester.longPress(find.text('Message 10'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.reply));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('chatComposer')), 'Reply');
      await tester.pump();
      await tester.tap(find.byKey(const Key('chatSend')));
      await tester.pumpAndSettle();
      expect(chat.repliedTo, 10);
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Message');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Message 10').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('chatContextTarget')), findsOneWidget);
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pumpAndSettle();
      harness.router.pop();
      await tester.pumpAndSettle();
      chat.history = [];
      await tester.tap(find.byKey(const ValueKey('teacher-15')));
      await tester.pumpAndSettle();
      expect(harness.router.state.uri.path, '/messages/1');
      expect(chat.openCalls, 1);
      await harness.dispose(tester);
    },
  );
  setUpAll(loadNavigationCaptureFonts);
  testWidgets(
    'messages checks once before direct navigation without an intermediate route',
    (tester) async {
      final chat = ChatFake(), billing = _DeferredBilling();
      final harness = await _mount(tester, chat, billing);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('openChatInbox')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(harness.router.state.uri.path, '/classrooms');
      expect(find.byType(ChatConversationsPage), findsNothing);
      expect(chat.listCalls, 0);
      billing.gate.complete(const Result.success(BillingPlan.proMax));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('teacher-15')), findsOneWidget);
      expect(billing.events.where((event) => event == 'plan'), hasLength(1));
      await harness.dispose(tester);
    },
  );

  testWidgets(
    'leaving a pending new conversation never navigates on late success',
    (tester) async {
      final chat = ChatFake()
        ..contactsResult = const Result.success([_newTeacher])
        ..pendingOpen = Completer();
      final billing = FakeBillingRepository([])..plan = BillingPlan.proMax;
      final harness = await _mount(tester, chat, billing, initial: '/messages');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('teacher-77')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(harness.router.state.uri.path, '/messages/teacher/77');
      expect(chat.openCalls, 1);
      harness.router.pop();
      await tester.pumpAndSettle();
      chat.pendingOpen!.complete(const Result.success(_newConversation));
      await tester.pumpAndSettle();
      expect(harness.router.state.uri.path, '/messages');
      expect(find.byType(ChatDetailPage), findsNothing);
      await harness.dispose(tester);
    },
  );

  testWidgets(
    'only a confirmed long press clears history and keeps the teacher reachable',
    (tester) async {
      final chat = ChatFake()
        ..contactsResult = const Result.success([
          ChatContact(
            counterpartId: 15,
            fullName: 'John Smith',
            canChat: true,
            conversationId: 1,
          ),
        ]);
      final billing = FakeBillingRepository([])..plan = BillingPlan.proMax;
      final harness = await _mount(tester, chat, billing, initial: '/messages');
      await tester.pumpAndSettle();
      final row = find.byKey(const ValueKey('teacher-15'));
      final confirm = find.byKey(const Key('chatClearConfirm'));
      await tester.longPress(row);
      await tester.pumpAndSettle();
      expect(confirm, findsOneWidget);
      await tester.tap(find.byKey(const Key('chatClearCancel')));
      await tester.pumpAndSettle();
      expect(chat.clearedIds, isEmpty);
      await tester.longPress(row);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(chat.clearedIds, [1]);
      expect(harness.inbox.state.conversations, isEmpty);
      expect(row, findsOneWidget);
      final contact = find.descendant(of: row, matching: find.byType(InkWell));
      expect(tester.widget<InkWell>(contact).onLongPress, isNull);
      expect(confirm, findsNothing);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(ChatDetailPage), findsOneWidget);
      expect(chat.openCalls, 0);
      await harness.dispose(tester);
    },
  );

  testWidgets(
    'return refresh preserves rows and only pagination shows a footer spinner',
    (tester) async {
      final chat = ChatFake()
        ..listResult = const Result.success(ChatPage([chatConversation], 0, 2));
      final billing = FakeBillingRepository([])..plan = BillingPlan.proMax;
      final harness = await _mount(tester, chat, billing, initial: '/messages');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('teacher-15')));
      await tester.pumpAndSettle();
      chat.pendingList = Completer();
      harness.router.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(harness.inbox.state.loading, isTrue);
      expect(harness.inbox.state.loadingMore, isFalse);
      expect(find.byKey(const ValueKey('teacher-15')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      chat.pendingList!.complete(
        const Result.success(ChatPage([chatConversation], 0, 2)),
      );
      await tester.pumpAndSettle();
      chat.pendingList = Completer();
      final more = harness.inbox.load(more: true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(harness.inbox.state.loadingMore, isTrue);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      chat.pendingList!.complete(const Result.success(ChatPage([], 1, 2)));
      await more;
      await tester.pumpAndSettle();
      await harness.dispose(tester);
    },
  );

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
        'all plans see the appropriate messages entry: ${plan.value} $location',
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
          final courseEntry = location == '/classrooms/10';
          final button = find.byKey(
            Key(courseEntry ? 'openCourseTeacherChat' : 'openChatInbox'),
          );
          expect(button, findsOneWidget);
          expect(chat.contactsCalls, 0);
          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(
            harness.router.state.uri.path,
            plan == BillingPlan.proMax
                ? courseEntry
                      ? chatCourseTeacherPath(10)
                      : '/messages'
                : '/premium',
          );
          expect(
            chat.openCalls,
            courseEntry && plan == BillingPlan.proMax ? 1 : 0,
          );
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
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
        expect(harness.router.state.uri.path, '/messages/teacher/77');
        expect(find.byType(ChatContactPage), findsOneWidget);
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
        ..listedConversations = []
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
    await tester.tap(find.byKey(const Key('openCourseTeacherChat')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(harness.router.state.uri.path, '/classrooms/10');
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

  testWidgets(
    'course opens teacher directly after one entitlement check and deduplicates taps',
    (tester) async {
      final chat = ChatFake(), billing = _DeferredBilling();
      final harness = await _mount(
        tester,
        chat,
        billing,
        initial: '/classrooms/10',
      );
      await tester.pumpAndSettle();
      final button = find.byKey(const Key('openCourseTeacherChat'));
      await tester.tap(button);
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(harness.router.state.uri.path, '/classrooms/10');
      expect(find.byType(ChatConversationsPage), findsNothing);
      expect(chat.contactsCalls, 0);
      expect(chat.openCalls, 0);
      billing.gate.complete(const Result.success(BillingPlan.proMax));
      await tester.pumpAndSettle();
      expect(harness.router.state.uri.path, chatCourseTeacherPath(10));
      expect(find.byType(ChatDetailPage), findsOneWidget);
      expect(chat.openedCounterpartIds, [15]);
      expect(chat.listCalls, 0);
      expect(billing.events.where((event) => event == 'plan'), hasLength(1));
      await harness.dispose(tester);
    },
  );

  testWidgets(
    'leaving the course teacher destination during contacts does not open a pair',
    (tester) async {
      final chat = ChatFake()..pendingContacts = Completer();
      final billing = FakeBillingRepository([])..plan = BillingPlan.proMax;
      final harness = await _mount(
        tester,
        chat,
        billing,
        initial: '/classrooms/10',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('openCourseTeacherChat')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(chat.contactsCalls, 1);
      harness.router.pop();
      await tester.pumpAndSettle();
      chat.pendingContacts!.complete(
        const Result.success([
          ChatContact(counterpartId: 15, fullName: 'John Smith', canChat: true),
        ]),
      );
      await tester.pumpAndSettle();
      expect(harness.router.state.uri.path, '/classrooms/10');
      expect(chat.openCalls, 0);
      await harness.dispose(tester);
    },
  );

  testWidgets(
    'course teacher stale backend plan denial opens Premium without a banner',
    (tester) async {
      final chat = ChatFake()
        ..openResult = const Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Plan required',
            cause: ChatIssue(9451),
          ),
        );
      final billing = FakeBillingRepository([])..plan = BillingPlan.proMax;
      final harness = await _mount(
        tester,
        chat,
        billing,
        initial: '/classrooms/10',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('openCourseTeacherChat')));
      await tester.pumpAndSettle();
      expect(harness.router.state.uri.path, '/premium');
      expect(AppNotification.listenable.value, isNull);
      harness.router.pop();
      await tester.pumpAndSettle();
      expect(harness.router.state.uri.path, '/classrooms/10');
      await harness.dispose(tester);
    },
  );

  testWidgets(
    'course teacher plan network failure stays in course and retries from entry',
    (tester) async {
      final chat = ChatFake();
      final billing = FakeBillingRepository([])
        ..planResult = const Result.failure(
          AppFailure(code: AppErrorCode.networkUnavailable, message: 'Offline'),
        );
      final harness = await _mount(
        tester,
        chat,
        billing,
        initial: '/classrooms/10',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('openCourseTeacherChat')));
      await tester.pumpAndSettle();
      expect(harness.router.state.uri.path, '/classrooms/10');
      expect(AppNotification.listenable.value, isNotNull);
      expect(chat.contactsCalls, 0);
      expect(chat.openCalls, 0);
      billing.planResult = const Result.success(BillingPlan.proMax);
      AppNotification.removeCurrent();
      await tester.tap(find.byKey(const Key('openCourseTeacherChat')));
      await tester.pumpAndSettle();
      expect(harness.router.state.uri.path, chatCourseTeacherPath(10));
      expect(find.byType(ChatDetailPage), findsOneWidget);
      expect(chat.openedCounterpartIds, [15]);
      await harness.dispose(tester);
    },
  );

  testWidgets(
    'course teacher contact from a previous account never opens a conversation',
    (tester) async {
      final chat = ChatFake()..pendingContacts = Completer();
      final billing = FakeBillingRepository([])..plan = BillingPlan.proMax;
      final harness = await _mount(
        tester,
        chat,
        billing,
        initial: '/classrooms/10',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('openCourseTeacherChat')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      harness.inbox.bind('57');
      chat.pendingContacts!.complete(
        const Result.success([
          ChatContact(counterpartId: 15, fullName: 'John Smith', canChat: true),
        ]),
      );
      await tester.pumpAndSettle();
      expect(chat.openCalls, 0);
      expect(find.byType(ChatDetailPage), findsNothing);
      expect(find.text('John Smith'), findsNothing);
      expect(AppNotification.listenable.value, isNull);
      await harness.dispose(tester);
    },
  );

  testWidgets('course teacher resolves in one route with a stable chat shell', (
    tester,
  ) async {
    final observer = _NavigationObserver();
    final chat = ChatFake()
      ..pendingContacts = Completer()
      ..pendingOpen = Completer()
      ..pendingHistory = Completer();
    final harness = await _mount(
      tester,
      chat,
      FakeBillingRepository([])..plan = BillingPlan.proMax,
      initial: '/classrooms/10',
      observer: observer,
    );
    await tester.pumpAndSettle();
    final pushes = observer.pushes;
    final replacements = observer.replacements;
    await tester.tap(find.byKey(const Key('openCourseTeacherChat')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final route = ModalRoute.of(tester.element(find.byType(ChatContactPage)));
    final composer = find.byKey(const Key('chatComposer'));
    final composerRect = tester.getRect(composer);
    final header = find.descendant(
      of: find.byType(ChatContactPage),
      matching: find.byType(AppBar),
    );
    final headerRect = tester.getRect(header);
    expect(tester.widget<TextField>(composer).enabled, isFalse);
    expect(
      tester.widget<IconButton>(find.byKey(const Key('chatSend'))).onPressed,
      isNull,
    );
    chat.pendingContacts!.complete(
      const Result.success([
        ChatContact(counterpartId: 15, fullName: 'John Smith', canChat: true),
      ]),
    );
    await tester.pump();
    expect(chat.openCalls, 1);
    chat.pendingOpen!.complete(const Result.success(chatConversation));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byType(ChatDetailPage), findsOneWidget);
    expect(tester.widget<TextField>(composer).enabled, isFalse);
    expect(tester.getRect(composer), composerRect);
    expect(tester.getRect(header), headerRect);
    expect(chat.conversationCalls, 0);
    chat.pendingHistory!.complete(Result.success([chatMessage(5)]));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(composer).enabled, isTrue);
    expect(find.text('Message 5'), findsOneWidget);
    expect(harness.router.state.uri.path, chatCourseTeacherPath(10));
    expect(
      ModalRoute.of(tester.element(find.byType(ChatDetailPage))),
      same(route),
    );
    expect(observer.pushes, pushes + 1);
    expect(observer.replacements, replacements);
    expect(tester.getRect(composer), composerRect);
    expect(tester.getRect(header), headerRect);
    expect(find.byType(ChatConversationsPage), findsNothing);
    harness.router.pop();
    await tester.pumpAndSettle();
    expect(harness.router.state.uri.path, '/classrooms/10');
    expect(tester.takeException(), isNull);
    await harness.dispose(tester);
  });

  testWidgets('Back during course pair resolution ignores a late pair', (
    tester,
  ) async {
    final chat = ChatFake()..pendingOpen = Completer();
    final harness = await _mount(
      tester,
      chat,
      FakeBillingRepository([])..plan = BillingPlan.proMax,
      initial: '/classrooms/10',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openCourseTeacherChat')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(chat.openCalls, 1);
    harness.router.pop();
    await tester.pumpAndSettle();
    chat.pendingOpen!.complete(const Result.success(chatConversation));
    await tester.pumpAndSettle();
    expect(harness.router.state.uri.path, '/classrooms/10');
    expect(find.byType(ChatDetailPage), findsNothing);
    expect(chat.cursors, isEmpty);
    await harness.dispose(tester);
  });

  testWidgets(
    'account change redacts resolved course chat during history load',
    (tester) async {
      final chat = ChatFake()..pendingHistory = Completer();
      final harness = await _mount(
        tester,
        chat,
        FakeBillingRepository([])..plan = BillingPlan.proMax,
        initial: '/classrooms/10',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('openCourseTeacherChat')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ChatDetailPage), findsOneWidget);
      expect(find.text('John Smith'), findsOneWidget);
      harness.inbox.bind('57');
      await tester.pumpAndSettle();
      expect(find.byType(ChatDetailPage), findsNothing);
      expect(find.byKey(const Key('chatComposer')), findsNothing);
      expect(find.text('John Smith'), findsNothing);
      chat.pendingHistory!.complete(Result.success([chatMessage(5)]));
      await tester.pumpAndSettle();
      expect(find.text('Message 5'), findsNothing);
      expect(AppNotification.listenable.value, isNull);
      await harness.dispose(tester);
    },
  );

  for (final (width, scale, language, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 2.0, 'vi', false),
    (768.0, 1.0, 'en', true),
  ]) {
    testWidgets(
      'course message action replaces decoration at the right $width/$scale/$language',
      (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final chat = ChatFake()
          ..pendingContacts = Completer()
          ..pendingHistory = Completer();
        final harness = await _mount(
          tester,
          chat,
          FakeBillingRepository([])..plan = BillingPlan.proMax,
          initial: '/classrooms/10',
          scale: scale,
          language: language,
          dark: dark,
        );
        await tester.pumpAndSettle();
        final button = find.byKey(const Key('openCourseTeacherChat'));
        expect(
          find.descendant(
            of: find.byKey(const Key('classroomOverview')),
            matching: button,
          ),
          findsOneWidget,
        );
        expect(tester.getSize(button), const Size.square(48));
        final context = tester.element(button);
        final style = tester.widget<IconButton>(button).style!;
        expect(
          style.backgroundColor?.resolve({}),
          Theme.of(context).colorScheme.primary,
        );
        expect(find.byIcon(Icons.sms_rounded), findsOneWidget);
        expect(
          tester.getTopLeft(button).dx,
          greaterThan(tester.getTopLeft(find.text('English course')).dx),
        );
        expect(find.byIcon(Icons.school_outlined), findsNothing);
        expect(find.byKey(const Key('openChatInbox')), findsNothing);
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          harness.capture,
          'course-teacher-entry-$width-$scale-$language-$dark',
        );
        await tester.tap(button);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          harness.capture,
          'course-teacher-pending-$width-$scale-$language-$dark',
        );
        chat.pendingContacts!.complete(
          const Result.success([
            ChatContact(
              counterpartId: 15,
              fullName: 'John Smith',
              canChat: true,
            ),
          ]),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
        chat.pendingHistory!.complete(Result.success([chatMessage(5)]));
        await tester.pumpAndSettle();
        expect(find.byType(ChatDetailPage), findsOneWidget);
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          harness.capture,
          'course-teacher-ready-$width-$scale-$language-$dark',
        );
        await harness.dispose(tester);
      },
    );
  }
}

Future<_Harness> _mount(
  WidgetTester tester,
  ChatFake chat,
  FakeBillingRepository billing, {
  String initial = '/classrooms',
  double scale = 1,
  String language = 'vi',
  bool dark = false,
  NavigatorObserver? observer,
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
        teacherId: 15,
        teacherName: 'John Smith',
      ),
    );
  final capture = GlobalKey();
  final router = GoRouter(
    initialLocation: initial,
    observers: [?observer],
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
          chatActionBuilder: (_, course) => ChatCourseTeacherButton(
            courseId: course.id,
            teacherId: course.teacherId,
            teacherName: course.teacherName,
          ),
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
  Future<Result<BillingPlan>> currentPlan() {
    events.add('plan');
    return gate.future;
  }
}

class _NavigationObserver extends NavigatorObserver {
  int pushes = 0, replacements = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushes++;
    super.didPush(route, previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    replacements++;
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }
}
