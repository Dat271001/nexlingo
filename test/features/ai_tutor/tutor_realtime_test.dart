import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';
import 'package:nexlingo/features/chat/data/chat_realtime_service.dart';
import 'package:nexlingo/features/chat/domain/chat.dart';
import '../chat/chat_fakes.dart';

void main() {
  test(
    'one socket dispatches tutor separately and isolates target accounts',
    () async {
      final socket = _Socket(), repo = ChatFake();
      var connects = 0;
      final service = ChatRealtimeService(
        repo,
        'https://example.test',
        connect: (_) async {
          connects++;
          return socket;
        },
      );
      final tutor = <TutorEvent>[], chat = <ChatEvent>[];
      final a = service.tutorEvents.listen(tutor.add),
          b = service.events.listen(chat.add);
      service.bind('56');
      service.setEnabled(true);
      await chatTick();
      void frame(String type, Map<String, Object?> data, {int target = 56}) =>
          socket.controller.add(
            jsonEncode({'type': type, 'targetUserId': target, 'data': data}),
          );
      frame('tutor.delta', {'messageId': 11, 'seq': 2, 'text': 'B'});
      frame('tutor.delta', {'messageId': 11, 'seq': 1, 'text': 'A'});
      frame('tutor.done', {
        'messageId': 11,
        'status': 'COMPLETED',
        'content': 'AB',
      });
      frame('tutor.delta', {
        'messageId': 11,
        'seq': 3,
        'text': 'private',
      }, target: 99);
      frame('chat.read', {
        'conversationId': 1,
        'userId': 56,
        'lastReadMessageId': 5,
      });
      expect(connects, 1);
      expect(tutor.whereType<TutorDelta>().map((e) => e.seq), [2, 1]);
      expect(tutor.whereType<TutorDone>().single.content, 'AB');
      expect(chat.whereType<ChatReadEvent>().length, 1);
      service.bind(null);
      expect(tutor.last, isA<TutorSessionEnded>());
      await a.cancel();
      await b.cancel();
      await service.dispose();
    },
  );
}

class _Socket implements ChatSocket {
  final controller = StreamController<Object?>.broadcast(sync: true);
  @override
  Stream<Object?> get frames => controller.stream;
  @override
  void pong() {}
  @override
  Future<void> close() => controller.close();
}
