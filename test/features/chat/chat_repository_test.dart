import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/features/chat/data/chat_mapper.dart';
import 'package:nexlingo/features/chat/data/chat_repository_impl.dart';
import 'package:nexlingo/features/chat/domain/chat.dart';
import '../../helpers/fakes/fake_token_storage.dart';
import '../../helpers/network/fake_dio_adapter.dart';

Map<String, dynamic> conversationJson(int id) => {
  'id': id,
  'counterpartId': 15,
  'counterpartName': 'John',
  'counterpartEmail': 'teacher@example.com',
  'counterpartAvatar': null,
  'counterpartRole': 'TEACHER',
  'lastMessageId': null,
  'lastMessageContent': null,
  'lastMessageAt': null,
  'unreadCount': 3,
  'canSend': true,
};
Map<String, dynamic> messageJson(int id) => {
  'id': id,
  'conversationId': 1,
  'senderId': 56,
  'senderName': 'Student',
  'senderAvatar': null,
  'clientMessageId': 'f6d3f2d3-fd89-4400-90bd-3be9b7c3c032',
  'content': 'Xin chào',
  'attachmentUrl': null,
  'createdAt': '2026-11-12T10:00:00',
  'mine': true,
};
void main() {
  test(
    'OpenAPI 12 flat and nullable fields; guide-only names do not override REST',
    () {
      final contact = ChatMapper.contact({
        'counterpartId': 15,
        'fullName': 'John',
        'email': null,
        'courseNames': ['English'],
        'canChat': true,
        'conversationId': 1,
      });
      expect(contact.counterpartId, 15);
      expect(contact.courseNames, ['English']);
      expect(contact.conversationId, 1);
      final c = ChatMapper.conversation(conversationJson(1));
      expect(c.canSend, isTrue);
      expect(c.counterpartAvatar, isNull);
      expect(c.unreadCount, 3);
      final message = ChatMapper.message({
        ...messageJson(1),
        'isMine': false,
        'isReadByCounterpart': true,
        'senderAvatarUrl': 'wrong-field',
      });
      expect(message.mine, isTrue);
      expect(message.senderAvatar, isNull);
      expect(
        ChatMapper.ticket({'ticket': 'one-use', 'expiresIn': 30}).expiresIn,
        30,
      );
      expect(
        () => ChatMapper.ticket({'ticket': 'one-use', 'expiresInSeconds': 30}),
        throwsFormatException,
      );
    },
  );
  test(
    'contacts cached, list uses page/size, by-ID resolves authorized pages in server order',
    () async {
      final adapter = FakeDioAdapter(
        responseData: (request) => {
          'success': true,
          'data': request.path.endsWith('contacts')
              ? [
                  {
                    'counterpartId': 15,
                    'fullName': 'John',
                    'courseNames': <String>[],
                    'canChat': true,
                  },
                ]
              : {
                  'currentPage': request.queryParameters['page'],
                  'pageSize': 20,
                  'totalPages': 2,
                  'totalElements': 2,
                  'content': [
                    conversationJson(
                      request.queryParameters['page'] == 0 ? 2 : 1,
                    ),
                  ],
                },
        },
      );
      final repo = ChatRepositoryImpl(
        Dio()..httpClientAdapter = adapter,
        TokenManager(FakeTokenStorage()),
      );
      await repo.contacts();
      await repo.contacts();
      expect(adapter.requests.length, 1);
      final result = await repo.conversation(1);
      expect(result.dataOrNull!.id, 1);
      expect(adapter.requests.skip(1).map((r) => r.queryParameters), [
        {'page': 0, 'size': 20},
        {'page': 1, 'size': 20},
      ]);
      expect(
        adapter.requests.every((r) => r.extra['privatePayload'] == true),
        isTrue,
      );
    },
  );
  test(
    'send/read/unread/ticket use actual REST paths, bodies and cursor nesting',
    () async {
      final adapter = FakeDioAdapter(
        responseData: (r) => {
          'success': true,
          'data': r.path.endsWith('ticket')
              ? {'ticket': 'secret', 'expiresIn': 30}
              : r.path.endsWith('unread-count')
              ? {'unreadCount': 7}
              : r.path.endsWith('read')
              ? null
              : r.method == 'POST'
              ? messageJson(9)
              : [messageJson(9)],
        },
      );
      final repo = ChatRepositoryImpl(
        Dio()..httpClientAdapter = adapter,
        TokenManager(FakeTokenStorage()),
      );
      final message = await repo.send(
        1,
        clientMessageId: messageJson(9)['clientMessageId'] as String,
        content: 'Xin chào',
      );
      expect(message.dataOrNull!.mine, isTrue);
      expect(adapter.requests.last.data, {
        'clientMessageId': messageJson(9)['clientMessageId'],
        'content': 'Xin chào',
        'attachmentUrl': null,
      });
      await repo.messages(1, after: 8);
      expect(adapter.requests.last.queryParameters, {'size': 30, 'after': 8});
      await repo.read(1, 9);
      expect(adapter.requests.last.data, {'lastReadMessageId': 9});
      expect((await repo.unread()).dataOrNull, 7);
      expect((await repo.ticket()).dataOrNull!.expiresIn, 30);
      expect(adapter.requests.last.uri.queryParameters, isEmpty);
    },
  );
  for (final code in [9451, 9452, 9453, 9454, 9455, 9456, 9457]) {
    test(
      'business error $code preserved without exposing server text or payload',
      () async {
        final dio = Dio()
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (r, h) => h.reject(
                DioException(
                  requestOptions: r,
                  type: DioExceptionType.badResponse,
                  response: Response(
                    requestOptions: r,
                    statusCode: 403,
                    data: {
                      'success': false,
                      'code': code,
                      'message': 'PRIVATE',
                    },
                  ),
                ),
              ),
            ),
          );
        final repo = ChatRepositoryImpl(dio, TokenManager(FakeTokenStorage()));
        final result = await repo.ticket();
        expect((result.failureOrNull!.cause as ChatIssue).code, code);
        expect(result.failureOrNull.toString(), isNot(contains('PRIVATE')));
      },
    );
  }
  test(
    'account cleanup cancels pending reads and rejects late response',
    () async {
      final pending = Completer<void>();
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (r, h) async {
              await pending.future;
              h.resolve(
                Response(
                  requestOptions: r,
                  data: {
                    'success': true,
                    'data': {'unreadCount': 99},
                  },
                ),
              );
            },
          ),
        );
      final repo = ChatRepositoryImpl(dio, TokenManager(FakeTokenStorage()));
      final result = repo.unread();
      await Future<void>.delayed(Duration.zero);
      repo.clearSession();
      pending.complete();
      expect((await result).isFailure, isTrue);
    },
  );
}
