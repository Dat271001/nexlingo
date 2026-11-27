import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';

enum TutorMessageStatus { streaming, completed, cancelled, failed, unknown }

enum TutorRole { user, assistant, unknown }

enum TutorMessageMode { ask, summary, unknown }

enum TutorDocumentStatus { pending, processing, ready, noText, failed, unknown }

abstract final class TutorLimits {
  static const messagePageSize = 30;
}

enum TutorLocationUnit { page, slide, sheet, section, unknown }

final class TutorAttachmentPolicy {
  const TutorAttachmentPolicy({
    required this.fileTypes,
    required this.maxBytes,
    required this.maxPerConversation,
    required this.retentionDays,
  });
  final List<String> fileTypes;
  final int maxBytes, maxPerConversation, retentionDays;
  int? validate(TutorFile file) =>
      !fileTypes.any((type) => type.toLowerCase() == file.extension)
      ? 9508
      : file.size <= 0 || file.size > maxBytes
      ? 9509
      : null;
}

final class TutorConfig {
  const TutorConfig({
    required this.enabled,
    required this.maxMessageChars,
    required this.dailyLimit,
    required this.attachment,
  });
  final bool enabled;
  final int maxMessageChars;
  final int? dailyLimit;
  final TutorAttachmentPolicy attachment;
}

final class TutorUsage {
  const TutorUsage({
    required this.limit,
    required this.used,
    required this.remaining,
    this.resetAt,
  });
  final int? limit, remaining;
  final int used;
  final DateTime? resetAt;
}

final class TutorQuestionContext {
  const TutorQuestionContext({required this.attemptId, required this.itemId});
  final int attemptId, itemId;
  bool get valid => attemptId > 0 && itemId > 0;
}

final class TutorCitation {
  const TutorCitation({
    required this.number,
    required this.sourceType,
    required this.sourceId,
    required this.title,
    this.courseId,
    this.page,
    this.unit = TutorLocationUnit.unknown,
  });
  final int number, sourceId;
  final String sourceType, title;
  final int? courseId, page;
  final TutorLocationUnit unit;
}

final class TutorAction {
  const TutorAction({
    required this.type,
    required this.id,
    required this.label,
    this.courseId,
    this.page,
    this.unit = TutorLocationUnit.unknown,
  });
  final String type, label;
  final int id;
  final int? courseId, page;
  final TutorLocationUnit unit;
}

final class TutorDocument {
  const TutorDocument({
    required this.id,
    required this.title,
    required this.status,
    this.kind,
    this.fileType,
    this.materialId,
    this.courseId,
    this.conversationId,
    this.pageCount,
    this.truncated = false,
    this.hasSummary = false,
    this.expiresAt,
  });
  final int id;
  final String title;
  final String? kind, fileType;
  final int? materialId, courseId, conversationId, pageCount;
  final TutorDocumentStatus status;
  final bool truncated, hasSummary;
  final DateTime? expiresAt;
  bool get processing =>
      status == TutorDocumentStatus.pending ||
      status == TutorDocumentStatus.processing;
  bool get ready =>
      status == TutorDocumentStatus.ready &&
      !(expiresAt?.isBefore(DateTime.now()) ?? false);
}

final class TutorConversation {
  TutorConversation({
    required this.id,
    this.title,
    this.document,
    List<TutorDocument> attachments = const [],
    this.createdAt,
    this.updatedAt,
    this.documentRemoved = false,
  }) : attachments = List.unmodifiable(attachments);
  final int id;
  final String? title;
  final TutorDocument? document;
  final List<TutorDocument> attachments;
  final DateTime? createdAt, updatedAt;
  final bool documentRemoved;
  List<TutorDocument> get documents => [?document, ...attachments];
}

final class TutorConversationPage {
  TutorConversationPage(this.items, this.page, this.totalPages);
  final List<TutorConversation> items;
  final int page, totalPages;
  bool get hasMore => page + 1 < totalPages;
}

final class TutorMessage {
  TutorMessage({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.status,
    this.content = '',
    this.mode = TutorMessageMode.ask,
    this.documentId,
    this.createdAt,
    this.context,
    List<TutorCitation> citations = const [],
    List<TutorAction> actions = const [],
  }) : citations = List.unmodifiable(citations),
       actions = List.unmodifiable(actions);
  final int id, conversationId;
  final TutorRole role;
  final TutorMessageStatus status;
  final TutorMessageMode mode;
  final String content;
  final int? documentId;
  final DateTime? createdAt;
  final TutorQuestionContext? context;
  final List<TutorCitation> citations;
  final List<TutorAction> actions;
  bool get terminal =>
      status != TutorMessageStatus.streaming &&
      status != TutorMessageStatus.unknown;
  TutorMessage copyWith({
    String? content,
    TutorMessageStatus? status,
    List<TutorCitation>? citations,
    List<TutorAction>? actions,
  }) => TutorMessage(
    id: id,
    conversationId: conversationId,
    role: role,
    status: status ?? this.status,
    content: content ?? this.content,
    mode: mode,
    documentId: documentId,
    createdAt: createdAt,
    context: context,
    citations: citations ?? this.citations,
    actions: actions ?? this.actions,
  );
}

final class TutorSendRequest {
  const TutorSendRequest({
    required this.clientMessageId,
    this.content,
    this.mode = TutorMessageMode.ask,
    this.documentId,
    this.context,
  });
  final String clientMessageId;
  final String? content;
  final TutorMessageMode mode;
  final int? documentId;
  final TutorQuestionContext? context;
}

final class TutorSendReceipt {
  const TutorSendReceipt(
    this.userMessageId,
    this.assistantMessageId,
    this.status,
  );
  final int userMessageId, assistantMessageId;
  final TutorMessageStatus status;
}

final class TutorFile {
  const TutorFile({
    required this.name,
    required this.size,
    required this.openRead,
  });
  final String name;
  final int size;
  final Stream<List<int>> Function() openRead;
  String get extension => name.split('.').last.toLowerCase();
}

final class TutorIssue {
  const TutorIssue(
    this.code, {
    this.retryAfterSeconds,
    this.limit,
    this.used,
    this.resetAt,
    this.upgradeTo,
    this.currentPlan,
    this.limitType,
  });
  final int code;
  final int? retryAfterSeconds, limit, used;
  final DateTime? resetAt;
  final String? upgradeTo, currentPlan, limitType;
  bool get isLimit => {6001, 8116, 8117, 9407, 9451, 9513}.contains(code);
  bool get isRateLimit => {4029, 9455, 9502, 9503, 9514}.contains(code);
  static TutorIssue? details(AppFailure? failure) =>
      failure?.cause is TutorIssue ? failure!.cause! as TutorIssue : null;
  static int? from(AppFailure? failure) => failure?.cause is TutorIssue
      ? (failure!.cause! as TutorIssue).code
      : null;
}

abstract interface class TutorRepository {
  int get revision;
  bool get unavailable;
  Stream<bool> get availabilityChanges;
  TutorRepository createScope();
  void clearSession();
  Future<Result<TutorConfig>> config();
  Future<Result<TutorUsage?>> usage();
  Future<Result<TutorMessage>> message(int id);
  Future<Result<TutorConversationPage>> conversations({int page = 0});
  Future<Result<TutorConversation>> create({int? materialId});
  Future<Result<TutorConversation>> conversation(int id);
  Future<Result<List<TutorMessage>>> messages(int id, {int? beforeId});
  Future<Result<TutorSendReceipt>> send(int id, TutorSendRequest request);
  Future<Result<void>> cancel(int messageId);
  Future<Result<void>> delete(int id);
  Future<Result<TutorFile?>> chooseFile();
  Future<Result<TutorDocument>> upload(
    int id,
    TutorFile file, {
    required void Function(double) onProgress,
  });
  Future<Result<TutorDocument>> document(int id);
}

sealed class TutorEvent {
  const TutorEvent({this.conversationId});
  final int? conversationId;
}

final class TutorConnection extends TutorEvent {
  const TutorConnection(this.connected);
  final bool connected;
}

final class TutorSessionEnded extends TutorEvent {
  const TutorSessionEnded();
}

final class TutorDelta extends TutorEvent {
  const TutorDelta(this.messageId, this.seq, this.text, {super.conversationId});
  final int messageId, seq;
  final String text;
}

final class TutorCitations extends TutorEvent {
  const TutorCitations(this.messageId, this.items, {super.conversationId});
  final int messageId;
  final List<TutorCitation> items;
}

final class TutorActions extends TutorEvent {
  const TutorActions(this.messageId, this.items, {super.conversationId});
  final int messageId;
  final List<TutorAction> items;
}

final class TutorDone extends TutorEvent {
  const TutorDone(
    this.messageId,
    this.status,
    this.content, {
    super.conversationId,
    this.citations,
    this.actions,
  });
  final int messageId;
  final TutorMessageStatus status;
  final String? content;
  final List<TutorCitation>? citations;
  final List<TutorAction>? actions;
}

final class TutorError extends TutorEvent {
  const TutorError(this.messageId, this.code, [this.content]);
  const TutorError.scoped(
    this.messageId,
    this.code,
    this.content, {
    super.conversationId,
  });
  final int messageId, code;
  final String? content;
}

final class TutorDocumentChanged extends TutorEvent {
  const TutorDocumentChanged(this.documentId, {super.conversationId});
  final int documentId;
}

abstract interface class TutorRealtime {
  Stream<TutorEvent> get tutorEvents;
}
