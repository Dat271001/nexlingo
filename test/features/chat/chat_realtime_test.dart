import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/features/chat/data/chat_realtime_service.dart';
import 'package:nexlingo/features/chat/domain/chat.dart';
import 'chat_fakes.dart';

class _Socket implements ChatSocket {
  final controller = StreamController<Object?>.broadcast(sync: true);
  int closes = 0, pongs = 0;
  @override
  Stream<Object?> get frames => controller.stream;
  @override
  void pong() {
    pongs++;
  }

  @override
  Future<void> close() async {
    closes++;
    if (!controller.isClosed) await controller.close();
  }
}

void main() {
  test(
    'session binding does not connect until a course/chat area enables it',
    () async {
      final repository = ChatFake(), sockets = <_Socket>[];
      final service = ChatRealtimeService(
        repository,
        'https://backend.example.com',
        connect: (_) async {
          final socket = _Socket();
          sockets.add(socket);
          return socket;
        },
      );
      final events = <ChatEvent>[];
      final sub = service.events.listen(events.add);
      service.bind('56');
      await chatTick();
      expect(repository.tickets, 0);
      service.setForeground(false);
      service.setForeground(true);
      await chatTick();
      expect(repository.tickets, 0);
      service.setEnabled(true);
      await chatTick();
      expect(repository.tickets, 1);
      final ended = events.whereType<ChatSessionEnded>().length;
      service.setEnabled(false);
      await chatTick();
      expect(sockets.single.closes, 1);
      expect(events.whereType<ChatSessionEnded>().length, ended);
      service.setEnabled(true);
      await chatTick();
      expect(repository.tickets, 2);
      await sub.cancel();
      await service.dispose();
    },
  );

  test(
    'numeric wire IDs and binary UTF-8 frames reach the student receiver',
    () async {
      final socket = _Socket(), logger = _Log();
      final service = ChatRealtimeService(
        ChatFake(),
        'https://private-host.example.com',
        logger: logger,
        connect: (_) async => socket,
      );
      final events = <ChatEvent>[];
      final sub = service.events.listen(events.add);
      service.bind('56');
      service.setEnabled(true);
      await chatTick();
      socket.controller.add(
        utf8.encode(
          jsonEncode({
            'type': 'chat.message',
            'eventId': 'wire-1',
            'targetUserId': '56',
            'data': {
              'conversationId': '1',
              'message': {
                'id': '90',
                'conversationId': '1',
                'senderId': '15',
                'content': 'private-text',
                'createdAt': '2026-11-13T10:00:00',
              },
            },
          }),
        ),
      );
      expect(events.whereType<ChatMessageEvent>().single.message.id, 90);
      expect(events.whereType<ChatMessageEvent>().single.message.mine, isFalse);
      socket.controller.add(
        jsonEncode({
          'type': 'chat.message.updated',
          'eventId': 'wire-2',
          'targetUserId': '56',
          'data': {
            'conversationId': 1,
            'id': 90,
            'senderId': 15,
            'mine': true,
            'deleted': true,
          },
        }),
      );
      final update = events.whereType<ChatMessageEvent>().last;
      expect(update.updated, isTrue);
      expect(update.message.mine, isFalse);
      expect(update.message.deleted, isTrue);
      socket.controller.add(
        jsonEncode({
          'type': 'chat.conversation.updated',
          'eventId': 'wire-3',
          'targetUserId': '56',
          'data': {'conversationId': 1},
        }),
      );
      expect(events.whereType<ChatRefreshEvent>().single.conversationId, 1);
      expect(logger.lines.join(), isNot(contains('private-text')));
      expect(logger.lines.join(), isNot(contains('private-host')));
      expect(logger.lines.join(), isNot(contains('ticket-1')));
      await sub.cancel();
      await service.dispose();
    },
  );

  test(
    'recognized incomplete events recover authorized REST views instead of disappearing',
    () async {
      final socket = _Socket();
      final service = ChatRealtimeService(
        ChatFake(),
        'https://backend.example.com',
        connect: (_) async => socket,
      );
      final events = <ChatEvent>[];
      final sub = service.events.listen(events.add);
      service.bind('56');
      service.setEnabled(true);
      await chatTick();
      final partial = jsonEncode({
        'type': 'chat.message',
        'eventId': 'partial',
        'targetUserId': 56,
        'data': {
          'conversationId': 1,
          'message': {'id': 91},
        },
      });
      socket.controller.add(partial);
      socket.controller.add(partial);
      socket.controller.add(
        jsonEncode({
          'type': 'chat.message',
          'eventId': 'unknown-data',
          'targetUserId': '56',
          'data': null,
        }),
      );
      socket.controller.add(
        jsonEncode({
          'type': 'chat.message',
          'eventId': 'foreign',
          'targetUserId': '57',
          'data': null,
        }),
      );
      expect(events.whereType<ChatMessageEvent>(), isEmpty);
      expect(
        events.whereType<ChatRefreshEvent>().map((e) => e.conversationId),
        [1, null],
      );
      await sub.cancel();
      await service.dispose();
    },
  );
  test(
    'network restoration reconnects immediately with a new ticket and stops observing on logout',
    () async {
      final network = StreamController<bool>.broadcast(sync: true),
          repository = ChatFake();
      final sockets = <_Socket>[];
      final service = ChatRealtimeService(
        repository,
        'https://backend.example.com',
        onlineEvents: network.stream,
        connect: (_) async {
          final socket = _Socket();
          sockets.add(socket);
          return socket;
        },
      );
      service.setEnabled(true);
      service.bind('56');
      await chatTick();
      expect(repository.tickets, 1);
      network.add(false);
      await chatTick();
      expect(sockets.first.closes, 1);
      network.add(true);
      await chatTick();
      expect(repository.tickets, 2);
      service.bind(null);
      await chatTick();
      expect(network.hasListener, isFalse);
      await service.dispose();
      await network.close();
    },
  );
  testWidgets(
    'one socket, fresh ticket on reconnect, backoff pauses and logout cancels',
    (tester) async {
      final repository = ChatFake(), sockets = <_Socket>[], uris = <Uri>[];
      final service = ChatRealtimeService(
        repository,
        'https://backend.example.com',
        random: () => .5,
        connect: (uri) async {
          uris.add(uri);
          final socket = _Socket();
          sockets.add(socket);
          return socket;
        },
      );
      service.setEnabled(true);
      service.bind('56');
      service.reconnect();
      service.reconnect();
      await tester.pump();
      expect(repository.tickets, 1);
      expect(sockets.length, 1);
      expect(uris.single.scheme, 'wss');
      expect(uris.single.path, '/api/v1/ws');
      expect(uris.single.queryParameters, {'ticket': 'ticket-1'});
      await sockets.first.controller.close();
      await tester.pump(const Duration(milliseconds: 999));
      expect(repository.tickets, 1);
      await tester.pump(const Duration(milliseconds: 1));
      expect(repository.tickets, 2);
      expect(uris.last.queryParameters['ticket'], 'ticket-2');
      service.setForeground(false);
      await tester.pump(const Duration(minutes: 1));
      expect(repository.tickets, 2);
      service.setForeground(true);
      await tester.pump();
      expect(repository.tickets, 3);
      service.bind(null);
      await tester.pump(const Duration(minutes: 1));
      expect(repository.tickets, 3);
      expect(sockets.every((s) => s.closes > 0), isTrue);
      await service.dispose();
    },
  );
  test(
    'validates envelopes, ignores malformed/foreign/duplicate events, standard ping',
    () async {
      final socket = _Socket();
      final service = ChatRealtimeService(
        ChatFake(),
        'http://localhost:8080',
        connect: (_) async => socket,
      );
      final events = <ChatEvent>[];
      final sub = service.events.listen(events.add);
      service.setEnabled(true);
      service.bind('56');
      await chatTick();
      Map<String, dynamic> frame({
        int target = 56,
        int conversation = 1,
        String eventId = 'a',
      }) => {
        'type': 'chat.message',
        'eventId': eventId,
        'targetUserId': target,
        'data': {
          'conversationId': conversation,
          'message': {
            'id': 90,
            'conversationId': 1,
            'senderId': 15,
            'senderName': 'John',
            'senderAvatarUrl': 'https://images.example.com/avatar.png',
            'isMine': true,
            'clientMessageId': 'id',
            'content': 'Hello',
            'createdAt': '2026-11-12T10:00:00',
          },
        },
      };
      socket.controller.add('not json');
      socket.controller.add('ping');
      socket.controller.add(jsonEncode(frame(target: 57)));
      socket.controller.add(jsonEncode(frame(conversation: 2)));
      socket.controller.add(jsonEncode(frame()));
      socket.controller.add(jsonEncode(frame()));
      socket.controller.add(
        jsonEncode({
          'type': 'chat.read',
          'data': {
            'conversationId': 1,
            'readerId': 15,
            'lastReadMessageId': 90,
          },
        }),
      );
      expect(events.whereType<ChatMessageEvent>().length, 1);
      expect(events.whereType<ChatMessageEvent>().single.message.mine, isFalse);
      expect(
        events.whereType<ChatMessageEvent>().single.message.senderAvatar,
        isNotNull,
      );
      expect(events.whereType<ChatReadEvent>().single.lastReadMessageId, 90);
      expect(socket.pongs, 1);
      await sub.cancel();
      await service.dispose();
    },
  );
  test(
    'late handshake is closed after logout, no account data escapes',
    () async {
      final connection = Completer<ChatSocket>(), socket = _Socket();
      final repository = ChatFake();
      final service = ChatRealtimeService(
        repository,
        'https://backend.example.com',
        connect: (_) => connection.future,
      );
      final events = <ChatEvent>[];
      final sub = service.events.listen(events.add);
      service.setEnabled(true);
      service.bind('56');
      await chatTick();
      service.bind(null);
      connection.complete(socket);
      await chatTick();
      expect(socket.closes, 1);
      expect(events.whereType<ChatConnectionEvent>(), isEmpty);
      await sub.cancel();
      await service.dispose();
    },
  );
}

class _Log implements AppLogger {
  final lines = <String>[];
  @override
  void debug(String message) => lines.add(message);
  @override
  void info(String message) => lines.add(message);
  @override
  void warning(String message) => lines.add(message);
  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      lines.add(message);
}
