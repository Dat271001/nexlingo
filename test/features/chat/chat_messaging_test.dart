import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/chat/domain/chat.dart';
import 'package:nexlingo/features/chat/presentation/chat_detail_cubit.dart';
import 'package:nexlingo/features/chat/presentation/chat_inbox_cubit.dart';
import 'chat_fakes.dart';

void main() {
  test(
    'clearing on another device removes only earlier messages and ignores late events',
    () async {
      final repository = ChatFake()..history = [chatMessage(5), chatMessage(6)];
      final realtime = ChatRealtimeFake();
      final cubit = ChatDetailCubit(
        repository,
        realtime,
        1,
        56,
        onChanged: () {},
      );
      await cubit.load();
      repository.detail = const ChatConversation(
        id: 1,
        counterpartId: 15,
        counterpartName: 'Teacher',
        clearedBeforeId: 5,
      );
      realtime.controller.add(const ChatRefreshEvent(1));
      await chatTick();
      realtime.controller.add(ChatMessageEvent(chatMessage(5)));
      realtime.controller.add(ChatMessageEvent(chatMessage(7)));
      await chatTick();
      expect(cubit.state.messages.map((m) => m.id), [6, 7]);
      await cubit.close();
      await realtime.dispose();
    },
  );
  test(
    'message changes respect ownership, order and terminal recall',
    () async {
      final own = chatMessage(2, mine: true, clientId: 'local');
      final other = chatMessage(1);
      final repository = ChatFake()..history = [other, own];
      final realtime = ChatRealtimeFake();
      final cubit = ChatDetailCubit(
        repository,
        realtime,
        1,
        56,
        onChanged: () {},
      );
      await cubit.load();
      expect(await cubit.editMessage(other, 'no'), isFalse);
      expect(await cubit.recallMessage(other), isFalse);
      expect(await cubit.editMessage(own, '   '), isFalse);
      expect(repository.changes, isEmpty);
      final first = cubit.editMessage(own, 'new');
      expect(await cubit.editMessage(own, 'duplicate'), isFalse);
      expect(await first, isTrue);
      expect(cubit.state.messages.last.key, 'local');
      realtime.controller.add(ChatMessageEvent(own));
      await chatTick();
      expect(cubit.state.messages.last.content, 'new');
      final edited = cubit.state.messages.last;
      expect(await cubit.recallMessage(edited), isTrue);
      realtime.controller.add(ChatMessageEvent(edited, updated: true));
      realtime.controller.add(
        const ChatMessageEvent(
          ChatMessage(
            id: 1,
            conversationId: 1,
            senderId: 15,
            mine: false,
            deleted: true,
          ),
          updated: true,
        ),
      );
      await chatTick();
      expect(cubit.state.messages.map((m) => m.id), [1, 2]);
      expect(cubit.state.messages.every((m) => m.deleted), isTrue);
      expect(await cubit.editMessage(edited, 'late'), isFalse);
      expect(repository.changes, [(2, 'new'), (2, null)]);
      await cubit.close();
      await realtime.dispose();
    },
  );
  test(
    'known conversation header is immediate without another paginated metadata lookup',
    () async {
      final repository = ChatFake()..pendingHistory = Completer();
      final realtime = ChatRealtimeFake();
      final cubit = ChatDetailCubit(
        repository,
        realtime,
        1,
        56,
        initialConversation: chatConversation,
        onChanged: () {},
      );
      expect(cubit.state.conversation?.counterpartName, 'John Smith');
      final loading = cubit.load();
      expect(repository.conversationCalls, 0);
      expect(cubit.state.loading, isTrue);
      repository.pendingHistory!.complete(Result.success([chatMessage(5)]));
      await loading;
      expect(cubit.state.messages.single.id, 5);
      await cubit.close();
      await realtime.dispose();
    },
  );

  test(
    'overlapping REST invalidations queue a second recovery instead of missing a message',
    () async {
      final repository = ChatFake()..history = [chatMessage(5)];
      final realtime = ChatRealtimeFake();
      final cubit = ChatDetailCubit(
        repository,
        realtime,
        1,
        56,
        onChanged: () {},
      );
      await cubit.load();
      repository.pendingBackfill = Completer();
      realtime.controller.add(const ChatRefreshEvent(1));
      await chatTick();
      realtime.controller.add(const ChatRefreshEvent());
      final pending = repository.pendingBackfill!;
      repository.pendingBackfill = null;
      repository.newer = [chatMessage(7)];
      pending.complete(Result.success([chatMessage(6)]));
      await chatTick();
      await chatTick();
      expect(cubit.state.messages.map((m) => m.id), [5, 6, 7]);
      await cubit.close();
      await realtime.dispose();
    },
  );
  late ChatFake repository;
  late ChatRealtimeFake realtime;
  late ChatDetailCubit cubit;
  setUp(() async {
    repository = ChatFake()..history = [chatMessage(5)];
    realtime = ChatRealtimeFake();
    cubit = ChatDetailCubit(
      repository,
      realtime,
      1,
      56,
      onChanged: () {},
      uuid: () => 'b41b4df2-7cc1-45a5-8c29-cb7baa0c2222',
    );
    await cubit.load();
  });
  tearDown(() async {
    await cubit.close();
    await realtime.dispose();
  });
  test(
    'optimistic immediate, REST and WS reconcile once by UUID and server ID',
    () async {
      repository.pendingSend = Completer();
      expect(cubit.send('Xin chao teacher'), isTrue);
      expect(cubit.state.messages.last.delivery, ChatDelivery.sending);
      final id = repository.sentIds.single;
      realtime.controller.add(
        ChatMessageEvent(chatMessage(6, mine: true, clientId: id)),
      );
      repository.pendingSend!.complete(
        Result.success(chatMessage(6, mine: true, clientId: id)),
      );
      await chatTick();
      expect(cubit.state.messages.length, 2);
      expect(cubit.state.messages.last.delivery, ChatDelivery.sent);
      realtime.controller.add(
        ChatMessageEvent(chatMessage(6, mine: true, clientId: id)),
      );
      expect(cubit.state.messages.length, 2);
    },
  );
  test(
    'failed retry keeps UUID; rate limit does not automatically retry',
    () async {
      repository.sendResult = const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Rate limited',
          cause: ChatIssue(9455),
        ),
      );
      cubit.send('Hello');
      await chatTick();
      expect(cubit.state.messages.last.delivery, ChatDelivery.failed);
      final id = repository.sentIds.single;
      await chatTick();
      expect(repository.sentIds, [id]);
      repository.sendResult = Result.success(
        chatMessage(8, mine: true, clientId: id),
      );
      await cubit.retry(id);
      expect(repository.sentIds, [id, id]);
      expect(cubit.state.messages.last.id, 8);
    },
  );
  test(
    'REST bridges optimistic UUID and a WS message without a client ID',
    () async {
      repository.pendingSend = Completer();
      cubit.send('Hello');
      final id = repository.sentIds.single;
      realtime.controller.add(ChatMessageEvent(chatMessage(6, mine: true)));
      repository.pendingSend!.complete(
        Result.success(chatMessage(6, mine: true, clientId: id)),
      );
      await chatTick();
      expect(cubit.state.messages.where((m) => m.id == 6).length, 1);
      expect(
        cubit.state.messages.where((m) => m.clientMessageId == id).single.id,
        6,
      );
      expect(cubit.state.messages.length, 2);
    },
  );
  test(
    'authoritative WS success wins over an uncertain REST timeout',
    () async {
      repository.pendingSend = Completer();
      cubit.send('Hello');
      final id = repository.sentIds.single;
      realtime.controller.add(
        ChatMessageEvent(chatMessage(6, mine: true, clientId: id)),
      );
      repository.pendingSend!.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.timeout, message: 'Timeout'),
        ),
      );
      await chatTick();
      expect(cubit.state.failure, isNull);
      expect(cubit.state.messages.last.delivery, ChatDelivery.sent);
    },
  );
  test(
    'timeout unknown outcome backfills instead of duplicating stored message',
    () async {
      repository.pendingSend = Completer();
      cubit.send('Hello');
      final id = repository.sentIds.single;
      repository.newer = [chatMessage(6, mine: true, clientId: id)];
      repository.pendingSend!.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.timeout, message: 'Timeout'),
        ),
      );
      await chatTick();
      expect(repository.cursors, contains((null, 5)));
      expect(cubit.state.messages.last.id, 6);
      await cubit.retry(id);
      expect(repository.sentIds, [id]);
    },
  );
  test(
    'read-only preserves history and refuses sends including rejected permission',
    () async {
      repository.sendResult = const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Read only',
          cause: ChatIssue(9457),
        ),
      );
      cubit.send('Hello');
      await chatTick();
      expect(cubit.state.conversation!.canSend, isFalse);
      expect(cubit.state.messages.first.id, 5);
      expect(cubit.send('Again'), isFalse);
    },
  );
  test('validates empty, whitespace, long Unicode and image-only messages', () {
    expect(validChatContent('   '), isFalse);
    expect(validChatContent('a' * 2001), isFalse);
    expect(validChatContent('Xin chào!'), isTrue);
    expect(validChatContent('', hasImage: true), isTrue);
  });
  test(
    'monotonic counterpart reads require verified reader, never initial flags',
    () {
      expect(cubit.state.counterpartReadId, 0);
      realtime.controller.add(const ChatReadEvent(1, 56, 100));
      realtime.controller.add(const ChatReadEvent(2, 15, 100));
      expect(cubit.state.counterpartReadId, 0);
      realtime.controller.add(const ChatReadEvent(1, 15, 10));
      realtime.controller.add(const ChatReadEvent(1, 15, 6));
      expect(cubit.state.counterpartReadId, 10);
    },
  );
  testWidgets(
    'read only explicitly viewed incoming IDs; debounce and monotonic',
    (tester) async {
      cubit.viewed(99);
      cubit.viewed(5);
      cubit.viewed(5);
      expect(repository.readIds, isEmpty);
      await tester.pump(const Duration(milliseconds: 400));
      expect(repository.readIds, [5]);
      cubit.viewed(5);
      await tester.pump(const Duration(milliseconds: 400));
      expect(repository.readIds, [5]);
    },
  );
  test(
    'reconnect gap cursor captured before metadata and live message arrives',
    () async {
      realtime.controller.add(const ChatConnectionEvent(false));
      repository.pendingConversation = Completer();
      repository.pendingBackfill = Completer();
      realtime.controller.add(const ChatConnectionEvent(true));
      realtime.controller.add(ChatMessageEvent(chatMessage(9)));
      repository.pendingConversation!.complete(
        const Result.success(chatConversation),
      );
      await chatTick();
      expect(repository.cursors.last, (null, 5));
      repository.pendingBackfill!.complete(
        Result.success([chatMessage(6), chatMessage(7), chatMessage(9)]),
      );
      await chatTick();
      expect(cubit.state.messages.map((m) => m.id), [5, 6, 7, 9]);
    },
  );
  test(
    'history paging and out-of-order events keep deterministic server ID order',
    () async {
      repository.history = List.generate(30, (i) => chatMessage(i + 5));
      await cubit.load();
      repository.earlier = [chatMessage(1), chatMessage(3)];
      await cubit.older();
      realtime.controller.add(ChatMessageEvent(chatMessage(40)));
      realtime.controller.add(ChatMessageEvent(chatMessage(36)));
      realtime.controller.add(ChatMessageEvent(chatMessage(40)));
      expect(cubit.state.messages.map((m) => m.id), [
        1,
        3,
        ...List.generate(30, (i) => i + 5),
        36,
        40,
      ]);
    },
  );
  test(
    'image retry reuses successful upload, not local attachment bytes',
    () async {
      repository.sendResult = const Result.failure(
        AppFailure(code: AppErrorCode.networkUnavailable, message: 'Offline'),
      );
      cubit.send(
        '',
        image: ChatImage(Uint8List.fromList([1, 2, 3]), 'image/png'),
      );
      await chatTick();
      final id = repository.sentIds.single;
      expect(repository.uploads, 1);
      expect(cubit.state.messages.last.attachmentUrl, isNotNull);
      repository.sendResult = Result.success(
        chatMessage(8, mine: true, clientId: id),
      );
      await cubit.retry(id);
      expect(repository.uploads, 1);
    },
  );
  test('logout rejects late send and clears private state', () async {
    repository.pendingSend = Completer();
    cubit.send('Private');
    final id = repository.sentIds.single;
    realtime.controller.add(const ChatSessionEnded());
    repository.pendingSend!.complete(
      Result.success(chatMessage(8, mine: true, clientId: id)),
    );
    await chatTick();
    expect(cubit.state.messages, isEmpty);
    expect(cubit.state.conversation, isNull);
    realtime.controller.add(ChatMessageEvent(chatMessage(9)));
    expect(cubit.state.messages, isEmpty);
  });
  test(
    'revoked conversation authorization hides history and disables the composer',
    () async {
      repository.conversationResult = const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Unavailable',
          cause: ChatIssue(9453),
        ),
      );
      await cubit.refresh();
      expect(cubit.state.conversation, isNull);
      expect(cubit.state.messages, isEmpty);
      expect(cubit.send('Hello'), isFalse);
    },
  );
  test(
    'permission refresh keeps readable history but disables sends',
    () async {
      repository.conversationResult = const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Read only',
          cause: ChatIssue(9457),
        ),
      );
      await cubit.refresh();
      expect(cubit.state.messages.first.id, 5);
      expect(cubit.state.conversation!.canSend, isFalse);
    },
  );
  test(
    'inbox refresh retains previously loaded pages in authoritative order',
    () async {
      final paged = _PagedChatFake();
      final inbox = ChatInboxCubit(paged, realtime)..bind('56');
      await inbox.load();
      await inbox.load(more: true);
      expect(inbox.state.conversations.map((c) => c.id), [1, 2]);
      await inbox.load();
      expect(inbox.state.conversations.map((c) => c.id), [1, 2]);
      expect(paged.pages, [0, 1, 0, 1]);
      await inbox.close();
    },
  );
  test(
    'cancelled upload does not send, and keeps the failed image available for explicit retry',
    () async {
      repository.pendingUpload = Completer();
      cubit.send(
        '',
        image: ChatImage(Uint8List.fromList([1, 2, 3]), 'image/png'),
      );
      await chatTick();
      final id = cubit.state.messages.last.clientMessageId!;
      cubit.cancelUpload(id);
      repository.pendingUpload!.complete(
        const Result.success(
          ChatAttachment(
            'https://images.example.com/uploaded.png',
            'uploaded.png',
            'IMAGE',
            3,
          ),
        ),
      );
      await chatTick();
      expect(repository.sentIds, isEmpty);
      expect(cubit.state.messages.last.delivery, ChatDelivery.failed);
      expect(cubit.state.messages.last.localImage, isNotNull);
    },
  );
  test(
    'out-of-order live delivery cannot advance the REST recovery high-water mark',
    () async {
      realtime.controller.add(ChatMessageEvent(chatMessage(9)));
      realtime.controller.add(const ChatConnectionEvent(false));
      repository.newer = [chatMessage(6), chatMessage(7), chatMessage(9)];
      realtime.controller.add(const ChatConnectionEvent(true));
      await chatTick();
      expect(repository.cursors.last, (null, 5));
      expect(cubit.state.messages.map((m) => m.id), [5, 6, 7, 9]);
    },
  );
  test('foreground push recovers active conversation through REST', () async {
    repository.newer = [chatMessage(6)];
    realtime.controller.add(const ChatRefreshEvent(1));
    await chatTick();
    expect(cubit.state.messages.last.id, 6);
  });
  test(
    'inbox keeps server order, deduplicates loads and resets between accounts',
    () async {
      final inbox = ChatInboxCubit(repository, realtime)..bind('56');
      repository.pendingList = Completer();
      final a = inbox.load();
      final b = inbox.load(more: true);
      expect(repository.listCalls, 1);
      repository.pendingList!.complete(
        const Result.success(ChatPage([chatConversation], 0, 1)),
      );
      await a;
      await b;
      expect(inbox.state.conversations.single.id, 1);
      inbox.bind('57');
      expect(inbox.state.conversations, isEmpty);
      await inbox.close();
    },
  );
}

class _PagedChatFake extends ChatFake {
  final pages = <int>[];
  @override
  Future<Result<ChatPage>> conversations({int page = 0}) async {
    pages.add(page);
    return Result.success(
      ChatPage(
        [
          ChatConversation(
            id: page + 1,
            counterpartId: 15 + page,
            counterpartName: 'Teacher',
          ),
        ],
        page,
        2,
      ),
    );
  }
}
