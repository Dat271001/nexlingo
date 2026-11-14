import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/chat/domain/chat.dart';
import 'package:nexlingo/features/chat/presentation/chat_pages.dart';
import 'package:nexlingo/features/chat/presentation/chat_widgets.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/app_network_image.dart';

import '../../app/router/navigation_capture.dart';
import 'chat_fakes.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  testWidgets(
    'failed initial history shows retry, not a false empty conversation',
    (tester) async {
      final repository = ChatFake()
        ..historyResult = const Result.failure(
          AppFailure(code: AppErrorCode.networkUnavailable, message: 'Offline'),
        );
      final realtime = ChatRealtimeFake();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ChatDetailPage(
            repository: repository,
            realtime: realtime,
            conversationId: 1,
            userId: 56,
            onChanged: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Start your conversation'), findsNothing);
      expect(find.widgetWithIcon(TextButton, Icons.refresh), findsOneWidget);
      repository.historyResult = null;
      repository.history = [chatMessage(5)];
      await tester.tap(find.widgetWithIcon(TextButton, Icons.refresh));
      await tester.pumpAndSettle();
      expect(find.text('Message 5'), findsOneWidget);
      AppNotification.removeCurrent();
      await tester.pumpWidget(const SizedBox());
      await realtime.dispose();
    },
  );
  for (final (width, scale, language, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 1.6, 'vi', false),
    (320.0, 2.0, 'en', true),
  ]) {
    testWidgets('chat fits text and composer $width/$scale/$language/$dark', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 820);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = ChatFake()
        ..history = [
          chatMessage(
            1,
            content: 'Chào em! Thầy có thể hỗ trợ bài học nào cho em hôm nay?',
          ),
          chatMessage(
            2,
            mine: true,
            content:
                'Em muốn hỏi thêm về cách dùng thì hiện tại hoàn thành trong đoạn hội thoại ạ.',
          ),
        ]
        ..pendingSend = Completer();
      final realtime = ChatRealtimeFake(), key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: navigationCaptureTheme(
            dark ? AppTheme.dark() : AppTheme.light(),
          ),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => RepaintBoundary(
            key: key,
            child: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
          ),
          home: ChatDetailPage(
            repository: repository,
            realtime: realtime,
            conversationId: 1,
            userId: 56,
            onChanged: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('John Smith'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        key,
        'chat-detail-$width-$scale-$language-$dark',
      );
      await tester.enterText(
        find.byKey(const Key('chatComposer')),
        'Xin chào teacher',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('chatSend')));
      await tester.pump();
      expect(find.text('Xin chào teacher'), findsOneWidget);
      expect(repository.sentIds.length, 1);
      repository.pendingSend!.complete(
        Result.success(
          chatMessage(
            3,
            mine: true,
            clientId: repository.sentIds.single,
            content: 'Xin chào teacher',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Xin chào teacher'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await realtime.dispose();
    });
  }
  testWidgets(
    'incoming preserves older visible anchor and offers new message indicator',
    (tester) async {
      final repository = ChatFake()
        ..history = List.generate(
          30,
          (i) => chatMessage(
            i + 1,
            content:
                'Message ${i + 1}. A longer teacher reply for reading history.',
          ),
        );
      final realtime = ChatRealtimeFake();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ChatDetailPage(
            repository: repository,
            realtime: realtime,
            conversationId: 1,
            userId: 56,
            onChanged: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final list = tester.widget<ListView>(
        find.byKey(const Key('chatMessageList')),
      );
      list.controller!.jumpTo(450);
      await tester.pumpAndSettle();
      final anchor =
          find
                  .byType(ChatMessageBubble)
                  .evaluate()
                  .firstWhere(
                    (e) =>
                        tester.getTopLeft(find.byWidget(e.widget)).dy > 100 &&
                        tester.getTopLeft(find.byWidget(e.widget)).dy < 400,
                  )
                  .widget
              as ChatMessageBubble;
      final finder = find.byWidget(anchor),
          oldY = tester.getTopLeft(find.byWidget(anchor)).dy;
      realtime.controller.add(
        ChatMessageEvent(
          chatMessage(31, content: 'A newly arrived teacher message.'),
        ),
      );
      await tester.pumpAndSettle();
      final current = find.byWidgetPredicate(
        (w) => w is ChatMessageBubble && w.message.id == anchor.message.id,
      );
      expect(tester.getTopLeft(current).dy, closeTo(oldY, 2));
      expect(find.text('New messages'), findsOneWidget);
      expect(repository.readIds, isNot(contains(31)));
      expect(finder, findsNothing);
      await tester.tap(find.text('New messages'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));
      expect(list.controller!.offset, 0);
      expect(repository.readIds, contains(31));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await realtime.dispose();
    },
  );
  testWidgets(
    'read-only history remains visible, composer disabled, broken image preview graceful',
    (tester) async {
      final repository = ChatFake()
        ..detail = chatConversation.readOnly()
        ..history = [
          const ChatMessage(
            id: 1,
            conversationId: 1,
            senderId: 15,
            mine: false,
            content: 'Historical message',
            attachmentUrl: '/unavailable',
          ),
        ];
      final realtime = ChatRealtimeFake();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ChatDetailPage(
            repository: repository,
            realtime: realtime,
            conversationId: 1,
            userId: 56,
            onChanged: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Historical message'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byKey(const Key('chatComposer'))).enabled,
        isFalse,
      );
      expect(
        tester.widget<IconButton>(find.byKey(const Key('chatSend'))).onPressed,
        isNull,
      );
      expect(find.byIcon(Icons.image_outlined), findsWidgets);
      await tester.tap(
        find.descendant(
          of: find.byType(ChatMessageBubble),
          matching: find.byType(AppNetworkImage),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ChatImagePreview), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await realtime.dispose();
    },
  );
}
