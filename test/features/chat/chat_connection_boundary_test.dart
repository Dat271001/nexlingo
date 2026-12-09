import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/chat/presentation/chat_inbox_cubit.dart';
import 'package:nexlingo/features/chat/presentation/chat_scope.dart';

import 'chat_fakes.dart';

void main() {
  testWidgets('only visible course/chat routes enable the shared socket', (
    tester,
  ) async {
    final realtime = ChatRealtimeFake();
    final inbox = ChatInboxCubit(ChatFake(), realtime)..bind('56');
    addTearDown(() async {
      await inbox.close();
      await realtime.dispose();
    });
    final visible = ValueNotifier(false);
    expect(realtime.enabled, isFalse);
    await tester.pumpWidget(
      BlocProvider.value(
        value: inbox,
        child: MaterialApp(
          home: ValueListenableBuilder(
            valueListenable: visible,
            builder: (_, show, _) => TickerMode(
              enabled: show,
              child: const ChatConnectionBoundary(child: SizedBox()),
            ),
          ),
        ),
      ),
    );
    expect(realtime.enabled, isFalse);
    visible.value = true;
    await tester.pump();
    expect(realtime.enabled, isTrue);
    visible.value = false;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(realtime.enabled, isFalse);
    visible.value = true;
    await tester.pump();
    expect(realtime.enabled, isTrue);
    await tester.pumpWidget(const SizedBox());
    inbox.bind(null);
    visible.dispose();
  });

  testWidgets(
    'route hand-off does not disconnect the authenticated chat session',
    (tester) async {
      final realtime = ChatRealtimeFake();
      final inbox = ChatInboxCubit(ChatFake(), realtime)..bind('56');
      addTearDown(() async {
        await inbox.close();
        await realtime.dispose();
      });
      final first = inbox.retainConnection();
      final second = inbox.retainConnection();
      first();
      await tester.pump(const Duration(milliseconds: 200));
      expect(realtime.enabled, isTrue);
      second();
      await tester.pump(const Duration(milliseconds: 100));
      final next = inbox.retainConnection();
      await tester.pump(const Duration(milliseconds: 200));
      expect(realtime.enabled, isTrue);
      next();
      await tester.pump(const Duration(milliseconds: 150));
      expect(realtime.enabled, isFalse);
      inbox.bind(null);
    },
  );
}
