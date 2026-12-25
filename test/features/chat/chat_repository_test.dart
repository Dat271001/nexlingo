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
    'group without counterpart does not invalidate the rest of the inbox',
    () {
      final page = ChatMapper.page({
        'currentPage': 0,
        'totalPages': 1,
        'pageSize': 20,
        'totalElements': 3,
        'content': [
          conversationJson(1),
          for (final id in [15, 16])
            {
              'id': id,
              'type': 'GROUP',
              'name': 'Class $id',
              'avatarUrl': 'image',
              'canSend': true,
              'members': [
                {'userId': 15, 'fullName': 'John', 'memberRole': 'ADMIN'},
              ],
            },
        ],
      });
      expect(page.items.first.isGroup, isFalse);
      expect(page.items.last.counterpartName, 'Class 16');
      expect(page.items.last.members.single.admin, isTrue);
      expect(page.items.last.readOnly().isGroup, isTrue);
      expect(page.items.last.readOnly().canSend, isFalse);
      expect(
        () => ChatMapper.conversation({'id': 1, 'type': 'DIRECT'}),
        throwsFormatException,
      );
    },
  );

  test(
    'authorized group, reply, attachment and search requests use chat contracts',
    () async {
      final group = {'type': 'GROUP', 'id': 1, 'name': 'English'};
      final reply = {
        ...messageJson(9),
        'replyTo': {'id': 7, 'senderName': 'A', 'content': 'original'},
      };
      final adapter = FakeDioAdapter(
        responseData: (r) => {
          'success': true,
          'data': r.path.endsWith('/access')
              ? {'canAccess': true, 'canSend': false}
              : r.path.endsWith('/search')
              ? [reply]
              : r.path.endsWith('/around')
              ? {
                  'messages': [reply],
                }
              : r.path.endsWith('/messages')
              ? reply
              : group,
        },
      );
      final repo = ChatRepositoryImpl(
        Dio()..httpClientAdapter = adapter,
        TokenManager(FakeTokenStorage()),
      );
      expect((await repo.canAccess()).dataOrNull, isTrue);
      expect(
        (await repo.createGroup(' Class ', [2, 3])).dataOrNull!.isGroup,
        isTrue,
      );
      expect(adapter.requests.last.data, {
        'name': 'Class',
        'memberIds': [2, 3],
      });
      await repo.addMembers(1, [4]);
      expect(adapter.requests.last.path, '/api/v1/chat/groups/1/members');
      await repo.renameGroup(1, 'English');
      expect(adapter.requests.last.method, 'PATCH');
      await repo.groupAvatar(1, null);
      expect(adapter.requests.last.data, {'avatarUrl': null});
      await repo.removeMember(1, 56);
      expect(adapter.requests.last.path, '/api/v1/chat/groups/1/members/56');
      expect(adapter.requests.last.method, 'DELETE');
      final sent = await repo.send(
        1,
        clientMessageId: reply['clientMessageId'] as String,
        replyToId: 7,
        attachment: const ChatAttachment(
          'https://example.org/book.pdf',
          'book.pdf',
          'FILE',
          123,
        ),
      );
      expect(sent.dataOrNull!.replyTo?.text, 'original');
      final body = adapter.requests.last.data as Map<String, dynamic>;
      expect(body['attachmentType'], 'FILE');
      expect(body['replyToId'], 7);
      expect((await repo.search(1, ' book ')).dataOrNull!.single.id, 9);
      expect(adapter.requests.last.queryParameters, {'q': 'book'});
      expect((await repo.around(1, 9)).dataOrNull!.single.id, 9);
      expect((await repo.around(1, 8)).isFailure, isTrue);
      expect((await repo.search(2, 'book')).isFailure, isTrue);
      expect(
        adapter.requests.every(
          (request) => request.extra['privatePayload'] == true,
        ),
        isTrue,
      );
    },
  );
  test(
    'clearing a conversation uses DELETE without a body and accepts null data',
    () async {
      final adapter = FakeDioAdapter(
        responseData: (_) => {'success': true, 'data': null},
      );
      final repo = ChatRepositoryImpl(
        Dio()..httpClientAdapter = adapter,
        TokenManager(FakeTokenStorage()),
      );
      expect((await repo.clearConversation(12)).isSuccess, isTrue);
      final request = adapter.requests.single;
      expect(request.method, 'DELETE');
      expect(request.path, '/api/v1/chat/conversations/12');
      expect(request.data, isNull);
      expect(request.extra['privatePayload'], isTrue);
      expect(
        ChatMapper.conversation({
          ...conversationJson(12),
          'myClearedBeforeId': 36,
        }).clearedBeforeId,
        36,
      );
    },
  );
  test('edit and recall send private PATCH and DELETE by message ID', () async {
    final adapter = FakeDioAdapter(
      responseData: (r) => {
        'success': true,
        'data': {
          ...messageJson(9),
          'editedAt': '2026-12-16T10:00:00',
          'attachmentUrl': 'private',
          'deleted': r.method == 'DELETE',
        },
      },
    );
    final repo = ChatRepositoryImpl(
      Dio()..httpClientAdapter = adapter,
      TokenManager(FakeTokenStorage()),
    );
    expect((await repo.editMessage(9, ' ')).isSuccess, isFalse);
    final edit = (await repo.editMessage(9, '  updated  ')).dataOrNull!;
    expect(edit.editedAt, DateTime(2026, 12, 16, 10));
    expect(edit.attachmentUrl, 'private');
    final recall = (await repo.recallMessage(9)).dataOrNull!;
    expect(recall.deleted, isTrue);
    expect(recall.content, isNull);
    expect(recall.attachmentUrl, isNull);
    expect(adapter.requests.map((r) => r.method), ['PATCH', 'DELETE']);
    for (final request in adapter.requests) {
      expect(request.path, '/api/v1/chat/messages/9');
      expect(request.extra['privatePayload'], isTrue);
    }
    expect(adapter.requests.first.data, {'content': 'updated'});
    expect(adapter.requests.last.data, isNull);
  });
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
    'contacts cached, list uses page/size and a cleared conversation opens by ID',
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
              : request.path.endsWith('/12')
              ? {...conversationJson(12), 'myClearedBeforeId': 9}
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
      expect((await repo.conversations()).dataOrNull!.items.single.id, 2);
      expect(
        (await repo.conversations(page: 1)).dataOrNull!.items.single.id,
        1,
      );
      expect(adapter.requests.skip(1).map((r) => r.queryParameters), [
        {'page': 0, 'size': 20},
        {'page': 1, 'size': 20},
      ]);
      final result = await repo.conversation(12);
      expect(result.dataOrNull!.id, 12);
      expect(result.dataOrNull!.clearedBeforeId, 9);
      expect(adapter.requests.last.method, 'GET');
      expect(adapter.requests.last.path, '/api/v1/chat/conversations/12');
      expect(adapter.requests.length, 4);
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
