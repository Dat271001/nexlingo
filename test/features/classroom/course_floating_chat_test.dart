import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/chat/domain/chat.dart';
import 'package:nexlingo/features/chat/presentation/chat_inbox_cubit.dart';
import 'package:nexlingo/features/chat/presentation/chat_pages.dart';
import 'package:nexlingo/features/classroom/presentation/widgets/course_floating_chat.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../chat/chat_fakes.dart';

class _Chat extends ChatFake {
  int count = 4;
  @override
  Future<Result<int>> unread() async => Result.success(count);
}

Widget _surface(Widget child, {double keyboard = 0}) => MaterialApp(
  theme: AppTheme.light(),
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          padding: const EdgeInsets.only(bottom: 24),
          viewInsets: EdgeInsets.only(bottom: keyboard),
        ),
        child: CourseFloatingChat(child: child),
      ),
    ),
  ),
);

Future<(GoRouter, ChatInboxCubit)> _chat(
  WidgetTester tester,
  _Chat fake,
) async {
  final realtime = ChatRealtimeFake();
  final inbox = ChatInboxCubit(fake, realtime)..bind('56');
  final router = GoRouter(
    initialLocation: '/courses',
    routes: [
      GoRoute(
        path: '/courses',
        builder: (_, _) => const Scaffold(
          body: CourseFloatingChat(child: ChatInboxButton(floating: true)),
        ),
      ),
      GoRoute(
        path: '/messages',
        builder: (_, _) => const ChatConversationsPage(),
      ),
      GoRoute(
        path: '/premium',
        builder: (_, _) => const Scaffold(body: Text('Pro Max introduction')),
      ),
    ],
  );
  addTearDown(() async {
    router.dispose();
    await inbox.close();
    await realtime.dispose();
  });
  await tester.pumpWidget(
    BlocProvider.value(
      value: inbox,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (router, inbox);
}

void main() {
  testWidgets(
    'floating control hides if the available body cannot fit safe bounds',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 60,
              height: 60,
              child: CourseFloatingChat(
                child: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.chat),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('courseChatDragHandle')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'floating chat separates tap from drag, snaps safely and survives rebuild/rotation',
    (tester) async {
      tester.view.physicalSize = const Size(390, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var taps = 0;
      Widget button() => IconButton(
        onPressed: () => taps++,
        icon: const Icon(Icons.chat_bubble_outline),
      );
      await tester.pumpWidget(_surface(button()));
      await tester.pumpAndSettle();
      final handle = find.byKey(const Key('courseChatDragHandle'));
      await tester.tap(handle);
      await tester.pumpAndSettle();
      expect(taps, 1);
      await tester.drag(handle, const Offset(-600, -1000));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(tester.getRect(handle).left, 12);
      expect(tester.getRect(handle).top, 12);
      final before = tester.getRect(handle);
      await tester.pumpWidget(_surface(button()));
      await tester.pumpAndSettle();
      expect(tester.getRect(handle), before);
      tester.view.physicalSize = const Size(720, 360);
      await tester.pumpAndSettle();
      final after = tester.getRect(handle);
      expect(after.left, 12);
      expect(after.bottom, lessThanOrEqualTo(360 - 24 - 12));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'drag right and down snaps to right safe edge and keyboard hides control',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const button = IconButton(
        onPressed: null,
        icon: Icon(Icons.chat_bubble_outline),
      );
      await tester.pumpWidget(_surface(button));
      final handle = find.byKey(const Key('courseChatDragHandle'));
      await tester.drag(handle, const Offset(600, 1000));
      await tester.pumpAndSettle();
      final rect = tester.getRect(handle);
      expect(rect.right, 320 - 12);
      expect(rect.bottom, 568 - 24 - 12);
      await tester.pumpWidget(_surface(button, keyboard: 240));
      await tester.pumpAndSettle();
      expect(handle, findsNothing);
      await tester.pumpWidget(_surface(button));
      await tester.pumpAndSettle();
      expect(tester.getRect(handle), rect);
    },
  );

  testWidgets(
    'floating overlay does not intercept content scrolling away from the button',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                ListView.builder(
                  itemCount: 60,
                  itemBuilder: (_, i) => ListTile(title: Text('Course $i')),
                ),
                const Positioned.fill(
                  child: CourseFloatingChat(
                    child: IconButton(onPressed: null, icon: Icon(Icons.chat)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(
        tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels,
        greaterThan(0),
      );
    },
  );

  testWidgets(
    'floating chat shows authoritative unread updates without opening new connections',
    (tester) async {
      final fake = _Chat();
      final (_, inbox) = await _chat(tester, fake);
      expect(find.text('4'), findsOneWidget);
      fake.count = 7;
      await inbox.refreshUnread();
      await tester.pumpAndSettle();
      expect(find.text('7'), findsOneWidget);
      expect(fake.tickets, 0);
      expect(fake.listCalls, 1);
      expect(fake.contactsCalls, 1);
    },
  );

  testWidgets(
    'read-only backend history remains reachable when new messaging is denied',
    (tester) async {
      final fake = _Chat()
        ..listedConversations = [chatConversation.readOnly()]
        ..contactsResult = const Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Plan required',
            cause: ChatIssue(9451),
          ),
        );
      await _chat(tester, fake);
      await tester.tap(find.byKey(const Key('openChatInbox')));
      await tester.pumpAndSettle();
      expect(find.byType(ChatConversationsPage), findsOneWidget);
      expect(find.byKey(const ValueKey('teacher-15')), findsOneWidget);
      expect(find.text('Pro Max introduction'), findsNothing);
      expect(find.byType(CourseFloatingChat), findsNothing);
      expect(fake.openCalls, 0);
    },
  );

  testWidgets(
    'no authorized history offers identified Pro Max entry instead of error banner',
    (tester) async {
      final fake = _Chat()
        ..listedConversations = []
        ..contactsResult = const Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'Plan required',
            cause: ChatIssue(9451),
          ),
        );
      await _chat(tester, fake);
      expect(find.byTooltip('Explore Pro Max messaging'), findsOneWidget);
      await tester.tap(find.byKey(const Key('openChatInbox')));
      await tester.pumpAndSettle();
      expect(find.text('Pro Max introduction'), findsOneWidget);
      expect(fake.openCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );
}
