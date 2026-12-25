import '../domain/chat.dart';

abstract final class ChatMapper {
  static Map<String, dynamic> object(Object? v) => v is Map<String, dynamic>
      ? v
      : throw const FormatException('Invalid chat object');
  static int integer(Object? v, {int min = 0}) => v is int && v >= min
      ? v
      : throw const FormatException('Invalid chat number');
  static int? optionalId(Object? v) => v == null ? null : integer(v, min: 1);
  static int realtimeId(Object? v) => integer(
    v is String && RegExp(r'^[0-9]+$').hasMatch(v) ? int.tryParse(v) : v,
    min: 1,
  );
  static String? text(Object? v) =>
      v is String && v.trim().isNotEmpty ? v : null;
  static List<dynamic> list(Object? v) =>
      v is List ? v : throw const FormatException('Invalid chat list');
  static DateTime? date(Object? v) =>
      v == null ? null : DateTime.parse(v as String);
  static ChatContact contact(Object? v) {
    final j = object(v);
    return ChatContact(
      counterpartId: integer(j['counterpartId'], min: 1),
      fullName: text(j['fullName']) ?? text(j['email']) ?? '',
      email: text(j['email']),
      avatarUrl: text(j['avatarUrl']),
      role: text(j['role']),
      courseNames: List.unmodifiable(
        list(j['courseNames'] ?? []).whereType<String>(),
      ),
      canChat: j['canChat'] == true,
      cannotChatReason: text(j['cannotChatReason']),
      conversationId: optionalId(j['conversationId']),
    );
  }

  static ChatConversation conversation(Object? v) {
    final j = object(v);
    final group = j['type'] == 'GROUP';
    return ChatConversation(
      id: integer(j['id'], min: 1),
      counterpartId: group ? null : integer(j['counterpartId'], min: 1),
      members: List.unmodifiable(
        list(j['members'] ?? []).map((value) {
          final member = object(value);
          return ChatMember(
            integer(member['userId'], min: 1),
            text(member['fullName']) ?? '',
            text(member['avatarUrl']),
            member['memberRole'] == 'ADMIN',
            integer(member['lastReadId'] ?? 0),
          );
        }),
      ),
      counterpartName: group
          ? text(j['name']) ?? ''
          : text(j['counterpartName']) ??
                text(j['name']) ??
                text(j['counterpartEmail']) ??
                '',
      counterpartEmail: text(j['counterpartEmail']),
      counterpartAvatar: text(j['counterpartAvatar']) ?? text(j['avatarUrl']),
      counterpartRole: text(j['counterpartRole']),
      lastMessageId: optionalId(j['lastMessageId']),
      lastMessageContent: text(j['lastMessageContent']),
      lastMessageAt: date(j['lastMessageAt']),
      clearedBeforeId: integer(j['myClearedBeforeId'] ?? 0),
      unreadCount: integer(j['unreadCount'] ?? 0),
      canSend: j['canSend'] == true,
    );
  }

  static ChatPage page(Object? v) {
    final j = object(v),
        page = integer(j['currentPage']),
        pages = integer(j['totalPages']);
    integer(j['pageSize'], min: 1);
    integer(j['totalElements']);
    if ((pages == 0 && page != 0) || (pages > 0 && page >= pages)) {
      throw const FormatException('Invalid chat pagination');
    }
    return ChatPage(
      List.unmodifiable(list(j['content']).map(conversation)),
      page,
      pages,
    );
  }

  static ChatMessage message(Object? v, {int? realtimeUserId}) {
    final j = object(v);
    final deleted = j['deleted'] == true;
    final reply = deleted || j['replyTo'] == null ? null : object(j['replyTo']);
    final sender = realtimeUserId == null
        ? integer(j['senderId'], min: 1)
        : realtimeId(j['senderId']);
    return ChatMessage(
      id: realtimeUserId == null
          ? integer(j['id'], min: 1)
          : realtimeId(j['id']),
      conversationId: realtimeUserId == null
          ? integer(j['conversationId'], min: 1)
          : realtimeId(j['conversationId']),
      senderId: sender,
      senderName: text(j['senderName']),
      senderAvatar:
          text(j['senderAvatar']) ??
          (realtimeUserId == null ? null : text(j['senderAvatarUrl'])),
      clientMessageId: text(j['clientMessageId']),
      deleted: deleted,
      isSystem: j['kind'] == 'SYSTEM',
      editedAt: date(j['editedAt']),
      content: deleted ? null : text(j['content']),
      attachmentUrl: deleted ? null : text(j['attachmentUrl']),
      attachmentName: deleted ? null : text(j['attachmentName']),
      attachmentType: deleted ? null : text(j['attachmentType']),
      attachmentSize: deleted ? null : int.tryParse('${j['attachmentSize']}'),
      replyTo: reply == null
          ? null
          : ChatReply(
              realtimeId(reply['id']),
              text(reply['senderName']),
              reply['deleted'] == true
                  ? null
                  : text(reply['content']) ?? text(reply['attachmentName']),
              deleted: reply['deleted'] == true,
            ),
      createdAt: date(j['createdAt']),
      mine: realtimeUserId == null
          ? (j['mine'] ?? j['isMine']) == true
          : sender == realtimeUserId,
    );
  }

  static RealtimeTicket ticket(Object? v) {
    final j = object(v), value = text(j['ticket']);
    if (value == null) throw const FormatException('Missing realtime ticket');
    return RealtimeTicket(value, integer(j['expiresIn'], min: 1));
  }
}
