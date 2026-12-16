import 'dart:typed_data';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';

final class ChatContact {
  const ChatContact({
    required this.counterpartId,
    required this.fullName,
    this.email,
    this.avatarUrl,
    this.role,
    this.courseNames = const [],
    this.canChat = false,
    this.cannotChatReason,
    this.conversationId,
  });
  final int counterpartId;
  final String fullName;
  final String? email, avatarUrl, role, cannotChatReason;
  final List<String> courseNames;
  final bool canChat;
  final int? conversationId;
}

final class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.counterpartId,
    required this.counterpartName,
    this.counterpartEmail,
    this.counterpartAvatar,
    this.counterpartRole,
    this.lastMessageId,
    this.lastMessageContent,
    this.lastMessageAt,
    this.clearedBeforeId = 0,
    this.unreadCount = 0,
    this.canSend = false,
  });
  final int id, counterpartId, unreadCount, clearedBeforeId;
  final String counterpartName;
  final String? counterpartEmail,
      counterpartAvatar,
      counterpartRole,
      lastMessageContent;
  final int? lastMessageId;
  final DateTime? lastMessageAt;
  final bool canSend;
  ChatConversation readOnly() => ChatConversation(
    id: id,
    counterpartId: counterpartId,
    counterpartName: counterpartName,
    counterpartEmail: counterpartEmail,
    counterpartAvatar: counterpartAvatar,
    counterpartRole: counterpartRole,
    lastMessageId: lastMessageId,
    lastMessageContent: lastMessageContent,
    lastMessageAt: lastMessageAt,
    clearedBeforeId: clearedBeforeId,
    unreadCount: unreadCount,
  );
}

final class ChatConversationEntry {
  const ChatConversationEntry(this.accountId, this.conversation);
  final String accountId;
  final ChatConversation conversation;
}

final class ChatContactEntry {
  const ChatContactEntry(this.accountId, this.contact);
  final String accountId;
  final ChatContact contact;
}

final class ChatCourseTeacherEntry {
  const ChatCourseTeacherEntry(
    this.accountId, {
    required this.courseId,
    this.teacherId,
    this.teacherName,
  });
  final String accountId;
  final int courseId;
  final int? teacherId;
  final String? teacherName;
}

enum ChatDelivery { sending, sent, failed }

final class ChatImage {
  const ChatImage(this.bytes, this.mimeType);
  static const maxBytes = 5 * 1024 * 1024;
  final Uint8List bytes;
  final String mimeType;
}

final class ChatUpload {
  bool cancelled = false;
  void Function()? onCancel;
  void cancel() {
    cancelled = true;
    onCancel?.call();
  }
}

final class ChatMessage {
  const ChatMessage({
    this.id,
    required this.conversationId,
    required this.senderId,
    this.senderName,
    this.senderAvatar,
    this.clientMessageId,
    this.content,
    this.attachmentUrl,
    this.createdAt,
    this.editedAt,
    this.deleted = false,
    this.isSystem = false,
    required this.mine,
    this.delivery = ChatDelivery.sent,
    this.uncertain = false,
    this.localImage,
    this.uploadProgress,
    this.failure,
    this.localOrder = 0,
  });
  final int? id;
  final int conversationId, senderId, localOrder;
  final String? senderName,
      senderAvatar,
      clientMessageId,
      content,
      attachmentUrl;
  final DateTime? createdAt, editedAt;
  final bool mine, uncertain, deleted, isSystem;
  bool get actionable =>
      id != null && delivery == ChatDelivery.sent && !deleted && !isSystem;
  final ChatDelivery delivery;
  final ChatImage? localImage;
  final double? uploadProgress;
  final AppFailure? failure;
  String get key => clientMessageId ?? 'server-$id';
  ChatMessage withClientMessageId(String? clientId) => ChatMessage(
    id: id,
    conversationId: conversationId,
    senderId: senderId,
    senderName: senderName,
    senderAvatar: senderAvatar,
    clientMessageId: clientMessageId ?? clientId,
    content: content,
    attachmentUrl: attachmentUrl,
    createdAt: createdAt,
    editedAt: editedAt,
    deleted: deleted,
    isSystem: isSystem,
    mine: mine,
    delivery: delivery,
    localOrder: localOrder,
  );
  ChatMessage pending({
    ChatDelivery? delivery,
    String? attachmentUrl,
    double? progress,
    bool uncertain = false,
    AppFailure? failure,
  }) => ChatMessage(
    id: id,
    conversationId: conversationId,
    senderId: senderId,
    senderName: senderName,
    senderAvatar: senderAvatar,
    clientMessageId: clientMessageId,
    content: content,
    attachmentUrl: attachmentUrl ?? this.attachmentUrl,
    createdAt: createdAt,
    editedAt: editedAt,
    deleted: deleted,
    isSystem: isSystem,
    mine: mine,
    delivery: delivery ?? this.delivery,
    localImage: localImage,
    uploadProgress: progress ?? uploadProgress,
    uncertain: uncertain,
    failure: failure,
    localOrder: localOrder,
  );
}

final class ChatPage {
  const ChatPage(this.items, this.page, this.totalPages);
  final List<ChatConversation> items;
  final int page, totalPages;
  bool get hasMore => page + 1 < totalPages;
}

final class RealtimeTicket {
  const RealtimeTicket(this.ticket, this.expiresIn);
  final String ticket;
  final int expiresIn;
}

final class ChatIssue {
  const ChatIssue(this.code);
  final int code;
}

abstract interface class ChatRepository {
  ChatRepository createScope();
  int get revision;
  Future<Result<List<ChatContact>>> contacts({bool refresh = false});
  Future<Result<ChatPage>> conversations({int page = 0});
  Future<Result<ChatConversation>> conversation(int id);
  Future<Result<void>> clearConversation(int id);
  Future<Result<ChatConversation>> open(ChatContact contact);
  Future<Result<List<ChatMessage>>> messages(int id, {int? before, int? after});
  Future<Result<ChatMessage>> send(
    int id, {
    required String clientMessageId,
    String? content,
    String? attachmentUrl,
  });
  Future<Result<ChatMessage>> editMessage(int messageId, String content);
  Future<Result<ChatMessage>> recallMessage(int messageId);
  Future<Result<void>> read(int id, int lastReadMessageId);
  Future<Result<int>> unread();
  Future<Result<RealtimeTicket>> ticket();
  Future<Result<ChatImage?>> chooseImage();
  Future<Result<String>> upload(
    ChatImage image, {
    required void Function(double) onProgress,
    ChatUpload? operation,
  });
  void clearSession();
}

sealed class ChatEvent {
  const ChatEvent();
}

final class ChatMessageEvent extends ChatEvent {
  const ChatMessageEvent(this.message, {this.updated = false});
  final ChatMessage message;
  final bool updated;
}

final class ChatReadEvent extends ChatEvent {
  const ChatReadEvent(this.conversationId, this.userId, this.lastReadMessageId);
  final int conversationId, userId, lastReadMessageId;
}

final class ChatConnectionEvent extends ChatEvent {
  const ChatConnectionEvent(this.connected);
  final bool connected;
}

final class ChatSessionEnded extends ChatEvent {
  const ChatSessionEnded();
}

final class ChatRefreshEvent extends ChatEvent {
  const ChatRefreshEvent([this.conversationId]);
  final int? conversationId;
}

abstract interface class ChatRealtime {
  Stream<ChatEvent> get events;
  void bind(String? accountId);
  void setForeground(bool foreground);
  void setEnabled(bool enabled);
  void reconnect();
  void invalidateConversation(int conversationId);
  Future<void> dispose();
}

// PATCH requires non-blank text even for images. The server counts UTF-16 units.
bool validChatEdit(String text) =>
    text.trim().isNotEmpty && text.length <= 2000;

bool validChatContent(String? content, {bool hasImage = false}) =>
    (content?.runes.length ?? 0) <= 2000 &&
    (content?.trim().isNotEmpty == true || hasImage);
