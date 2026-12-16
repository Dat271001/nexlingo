import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/chat_routes.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/chat/domain/chat.dart';
import 'package:nexlingo/features/chat/presentation/chat_inbox_cubit.dart';
import 'package:nexlingo/features/chat/presentation/chat_pages.dart';
import 'package:nexlingo/features/notifications/data/push_notice_mapper.dart';
import 'package:nexlingo/features/notifications/presentation/notification_navigation.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../../app/router/navigation_capture.dart';
import 'chat_fakes.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  testWidgets(
    'iOS omits peer chat routes and ignores chat links',
    (tester) async {
      expect(chatRoutes(), isEmpty);
      final notice = parsePushNotice({
        'route': 'CHAT',
        'conversationId': '41',
        'senderId': '15',
      }, fallbackId: 'chat');
      expect(notificationLocation(null, target: notice.target), isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );
  testWidgets(
    'conversation list local loading, unread and authorized GoRouter detail',
    (tester) async {
      final repository = ChatFake()
        ..pendingList = Completer()
        ..history = [chatMessage(5)];
      final realtime = ChatRealtimeFake();
      final inbox = ChatInboxCubit(repository, realtime)..bind('56');
      addTearDown(() async {
        await inbox.close();
        await realtime.dispose();
      });
      final router = GoRouter(
        initialLocation: chatListPath,
        routes: chatRoutes(),
      );
      final key = GlobalKey();
      tester.view.physicalSize = const Size(390, 820);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        BlocProvider.value(
          value: inbox,
          child: MaterialApp.router(
            routerConfig: router,
            theme: navigationCaptureTheme(AppTheme.light()),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (_, child) => RepaintBoundary(key: key, child: child!),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(NexLingoSkeleton), findsOneWidget);
      repository.pendingList!.complete(
        const Result.success(ChatPage([chatConversation], 0, 1)),
      );
      await tester.pumpAndSettle();
      expect(find.text('John Smith'), findsOneWidget);
      expect(repository.cursors, isEmpty);
      await captureNavigation(tester, key, 'chat-conversations-390');
      await tester.tap(find.byKey(const ValueKey('teacher-15')));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, chatDetailPath(1));
      expect(find.text('Message 5'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(ChatConversationsPage), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      router.dispose();
      inbox.bind(null);
    },
  );
  testWidgets(
    'messages entry deduplicates repeated taps and opens shared teacher inbox',
    (tester) async {
      final repository = ChatFake(), realtime = ChatRealtimeFake();
      final inbox = ChatInboxCubit(repository, realtime)..bind('56');
      addTearDown(() async {
        await inbox.close();
        await realtime.dispose();
      });
      final router = GoRouter(
        initialLocation: '/course',
        routes: [
          GoRoute(
            path: '/course',
            builder: (_, _) =>
                const Scaffold(body: ChatInboxButton(showLabel: true)),
          ),
          ...chatRoutes(),
        ],
      );
      await tester.pumpWidget(
        BlocProvider.value(
          value: inbox,
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('openChatInbox')));
      await tester.tap(find.byKey(const Key('openChatInbox')));
      await tester.pumpAndSettle();
      expect(repository.openCalls, 0);
      expect(router.state.uri.path, '/messages');
      expect(find.byKey(const ValueKey('teacher-15')), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      await tester.pumpWidget(const SizedBox());
      router.dispose();
      inbox.bind(null);
    },
  );
  test(
    'CHAT push maps validated conversation IDs, never guessed sender routes',
    () {
      final notice = parsePushNotice({
        'route': 'CHAT',
        'conversationId': '41',
        'senderId': '15',
      }, fallbackId: 'chat');
      expect(notificationLocation(null, target: notice.target), '/messages/41');
      expect(notice.target!.senderId, 15);
      for (final id in ['0', '-1', '../../admin', '1.5', '']) {
        final invalid = parsePushNotice({
          'route': 'CHAT',
          'conversationId': id,
          'senderId': '15',
        }, fallbackId: 'chat');
        expect(notificationLocation(null, target: invalid.target), isNull);
      }
    },
  );
}
