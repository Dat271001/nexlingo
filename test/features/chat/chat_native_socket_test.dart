import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/chat/data/chat_realtime_service.dart';
import 'package:nexlingo/features/chat/domain/chat.dart';
import 'package:nexlingo/features/chat/presentation/chat_detail_cubit.dart';

import 'chat_fakes.dart';

void main() {
  test(
    'native teacher socket updates an open student conversation without re-entry',
    () async {
      final overrides = HttpOverrides.current;
      HttpOverrides.global = null;
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final accepted = Completer<WebSocket>();
      final requests = server.listen((request) async {
        try {
          accepted.complete(await WebSocketTransformer.upgrade(request));
        } on Object catch (error, stack) {
          accepted.completeError(error, stack);
        }
      });
      final repository = ChatFake()..history = [chatMessage(5)];
      final service = ChatRealtimeService(
        repository,
        'http://127.0.0.1:${server.port}',
      );
      service.bind('56');
      final cubit = ChatDetailCubit(
        repository,
        service,
        1,
        56,
        onChanged: () {},
      );
      WebSocket? teacher;
      try {
        await cubit.load();
        expect(repository.tickets, 0);
        final connected = service.events.firstWhere(
          (e) => e is ChatConnectionEvent && e.connected,
        );
        service.setEnabled(true);
        await connected.timeout(const Duration(seconds: 5));
        teacher = await accepted.future.timeout(const Duration(seconds: 5));
        await chatTick();
        final incoming = cubit.stream.firstWhere(
          (s) => s.messages.any((m) => m.id == 6),
        );
        teacher.add(
          jsonEncode({
            'type': 'chat.message',
            'eventId': 'from-teacher',
            'targetUserId': 56,
            'data': {
              'conversationId': 1,
              'message': {
                'id': 6,
                'conversationId': 1,
                'senderId': 15,
                'content': 'Teacher web reply',
                'createdAt': '2026-11-13T12:00:00',
              },
            },
          }),
        );
        await incoming.timeout(const Duration(seconds: 5));
        expect(cubit.state.messages.last.content, 'Teacher web reply');
        expect(cubit.state.messages.last.mine, isFalse);
        repository.newer = [chatMessage(7, content: 'Recovered teacher reply')];
        final recovered = cubit.stream.firstWhere(
          (s) => s.messages.any((m) => m.id == 7),
        );
        teacher.add(
          jsonEncode({
            'type': 'chat.message',
            'eventId': 'partial-teacher',
            'targetUserId': '56',
            'data': {'conversationId': '1'},
          }),
        );
        await recovered.timeout(const Duration(seconds: 5));
        expect(cubit.state.messages.map((m) => m.id), [5, 6, 7]);
      } finally {
        await cubit.close();
        await service.dispose();
        await teacher?.close();
        await requests.cancel();
        await server.close(force: true);
        HttpOverrides.global = overrides;
      }
    },
  );
}
