import 'dart:async';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/chat/domain/chat.dart';

const chatConversation = ChatConversation(
  id: 1,
  counterpartId: 15,
  counterpartName: 'John Smith',
  counterpartRole: 'TEACHER',
  canSend: true,
);
ChatMessage chatMessage(
  int id, {
  bool mine = false,
  String? clientId,
  String? content,
  int conversationId = 1,
}) => ChatMessage(
  id: id,
  conversationId: conversationId,
  senderId: mine ? 56 : 15,
  mine: mine,
  clientMessageId: clientId,
  content: content ?? 'Message $id',
  createdAt: DateTime(2026, 11, 12, 10, id % 60),
);

class ChatFake implements ChatRepository {
  @override
  int revision = 0;
  List<ChatMessage> history = [];
  List<ChatMessage> newer = [];
  List<ChatMessage> earlier = [];
  ChatConversation detail = chatConversation;
  List<ChatConversation>? listedConversations;
  Result<ChatPage>? listResult;
  Result<ChatConversation>? conversationResult;
  Result<List<ChatMessage>>? historyResult;
  Result<ChatMessage>? sendResult;
  Result<List<ChatContact>>? contactsResult;
  Result<ChatConversation>? openResult;
  Completer<Result<List<ChatContact>>>? pendingContacts;
  Completer<Result<ChatConversation>>? pendingOpen;
  Completer<Result<ChatMessage>>? pendingSend;
  Completer<Result<List<ChatMessage>>>? pendingHistory;
  Completer<Result<List<ChatMessage>>>? pendingBackfill;
  Completer<Result<ChatConversation>>? pendingConversation;
  Completer<Result<ChatPage>>? pendingList;
  Completer<Result<ChatAttachment>>? pendingUpload;
  bool allowHistory = false;
  int? repliedTo;
  final removed = <(int, int)>[];
  @override
  Future<Result<bool>> canAccess() async => Result.success(allowHistory);
  @override
  Future<Result<List<ChatMessage>>> search(int id, String query) async =>
      Result.success(
        history.where((m) => m.content?.contains(query) == true).toList(),
      );
  @override
  Future<Result<List<ChatMessage>>> around(int id, int messageId) async =>
      Result.success(history);
  @override
  Future<Result<ChatConversation>> createGroup(
    String name,
    List<int> members,
  ) async => Result.success(detail);
  @override
  Future<Result<ChatConversation>> renameGroup(int id, String name) async =>
      Result.success(detail);
  @override
  Future<Result<ChatConversation>> groupAvatar(int id, String? url) async =>
      Result.success(detail);
  @override
  Future<Result<ChatConversation>> addMembers(
    int id,
    List<int> members,
  ) async => Result.success(detail);
  @override
  Future<Result<void>> removeMember(int id, int userId) async {
    removed.add((id, userId));
    return const Result.success(null);
  }

  List<String> sentIds = [];
  List<int> readIds = [];
  List<int> openedCounterpartIds = [];
  List<bool> contactsRefreshes = [];
  List<(int?, int?)> cursors = [];
  int tickets = 0, clears = 0, uploads = 0, listCalls = 0, contactsCalls = 0;
  int openCalls = 0;
  int conversationCalls = 0;
  @override
  ChatRepository createScope() => this;
  @override
  void clearSession() {
    clears++;
  }

  @override
  Future<Result<List<ChatContact>>> contacts({bool refresh = false}) async {
    contactsCalls++;
    contactsRefreshes.add(refresh);
    return pendingContacts?.future ??
        contactsResult ??
        const Result.success([
          ChatContact(
            counterpartId: 15,
            fullName: 'John Smith',
            courseNames: ['English Pro Max'],
            canChat: true,
          ),
        ]);
  }

  @override
  Future<Result<ChatPage>> conversations({int page = 0}) {
    listCalls++;
    return pendingList?.future ??
        Future.value(
          listResult ??
              Result.success(ChatPage(listedConversations ?? [detail], 0, 1)),
        );
  }

  final clearedIds = <int>[];
  Completer<Result<void>>? pendingClear;
  @override
  Future<Result<void>> clearConversation(int id) async {
    clearedIds.add(id);
    final result =
        await (pendingClear?.future ??
            Future.value(const Result<void>.success(null)));
    if (result.isSuccess) {
      listedConversations = (listedConversations ?? [detail])
          .where((c) => c.id != id)
          .toList();
    }
    return result;
  }

  @override
  Future<Result<ChatConversation>> conversation(int id) {
    conversationCalls++;
    return pendingConversation?.future ??
        Future.value(conversationResult ?? Result.success(detail));
  }

  @override
  Future<Result<ChatConversation>> open(ChatContact contact) async {
    openCalls++;
    openedCounterpartIds.add(contact.counterpartId);
    return pendingOpen?.future ?? openResult ?? Result.success(detail);
  }

  @override
  Future<Result<List<ChatMessage>>> messages(
    int id, {
    int? before,
    int? after,
  }) {
    cursors.add((before, after));
    return after != null
        ? pendingBackfill?.future ?? Future.value(Result.success(newer))
        : before != null
        ? Future.value(Result.success(earlier))
        : pendingHistory?.future ??
              Future.value(historyResult ?? Result.success(history));
  }

  @override
  Future<Result<ChatMessage>> send(
    int id, {
    required String clientMessageId,
    String? content,
    String? attachmentUrl,
    ChatAttachment? attachment,
    int? replyToId,
  }) {
    repliedTo = replyToId;
    sentIds.add(clientMessageId);
    return pendingSend?.future ??
        Future.value(
          sendResult ??
              Result.success(
                chatMessage(
                  100,
                  conversationId: id,
                  mine: true,
                  clientId: clientMessageId,
                  content: content,
                ),
              ),
        );
  }

  final changes = <(int, String?)>[];
  Result<ChatMessage>? changeResult;
  @override
  Future<Result<ChatMessage>> editMessage(int messageId, String content) async {
    changes.add((messageId, content));
    return changeResult ??
        Result.success(
          ChatMessage(
            id: messageId,
            conversationId: 1,
            senderId: 56,
            mine: true,
            content: content,
            editedAt: DateTime(2026, 12, 16),
          ),
        );
  }

  @override
  Future<Result<ChatMessage>> recallMessage(int messageId) async {
    changes.add((messageId, null));
    return changeResult ??
        Result.success(
          ChatMessage(
            id: messageId,
            conversationId: 1,
            senderId: 56,
            mine: true,
            deleted: true,
          ),
        );
  }

  @override
  Future<Result<void>> read(int id, int lastReadMessageId) async {
    readIds.add(lastReadMessageId);
    return const Result.success(null);
  }

  @override
  Future<Result<int>> unread() async => const Result.success(3);
  @override
  Future<Result<RealtimeTicket>> ticket() async =>
      Result.success(RealtimeTicket('ticket-${++tickets}', 30));
  @override
  Future<Result<ChatImage?>> chooseImage() async => const Result.success(null);
  @override
  Future<Result<ChatImage?>> chooseFile() async => const Result.success(null);
  @override
  Future<Result<ChatAttachment>> upload(
    ChatImage image, {
    required void Function(double) onProgress,
    ChatUpload? operation,
  }) {
    uploads++;
    onProgress(.5);
    return pendingUpload?.future ??
        Future.value(
          const Result.success(
            ChatAttachment(
              'https://images.example.com/actual.png',
              'actual.png',
              'IMAGE',
              3,
            ),
          ),
        );
  }
}

class ChatRealtimeFake implements ChatRealtime {
  final controller = StreamController<ChatEvent>.broadcast(sync: true);
  String? account;
  bool foreground = true;
  bool enabled = false;
  final enableChanges = <bool>[];
  @override
  void setEnabled(bool value) {
    enabled = value;
    enableChanges.add(value);
  }

  @override
  Stream<ChatEvent> get events => controller.stream;
  @override
  void bind(String? accountId) {
    account = accountId;
  }

  @override
  void setForeground(bool value) {
    foreground = value;
  }

  @override
  void reconnect() {}
  @override
  void invalidateConversation(int conversationId) {
    controller.add(ChatRefreshEvent(conversationId));
  }

  @override
  Future<void> dispose() => controller.close();
}

Future<void> chatTick() => Future<void>.delayed(Duration.zero);
