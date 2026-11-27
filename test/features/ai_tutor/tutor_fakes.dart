import 'dart:async';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';

final class FakeTutorRealtime implements TutorRealtime {
  final controller = StreamController<TutorEvent>.broadcast(sync: true);
  @override
  Stream<TutorEvent> get tutorEvents => controller.stream;
  void add(TutorEvent event) => controller.add(event);
  Future<void> close() => controller.close();
}

class FakeTutorRepository implements TutorRepository {
  @override
  bool unavailable = false;
  @override
  Stream<bool> get availabilityChanges => const Stream.empty();
  @override
  int revision = 1;
  int reads = 0, creates = 0, uploads = 0, clears = 0, cancels = 0;
  final sent = <TutorSendRequest>[];
  List<TutorMessage> history = [];
  TutorConversation current = TutorConversation(
    id: 1,
    title: 'English practice',
  );
  TutorConversationPage page = TutorConversationPage([], 0, 0);
  TutorDocument doc = const TutorDocument(
    id: 70,
    conversationId: 1,
    title: 'Notes.pdf',
    status: TutorDocumentStatus.ready,
  );
  TutorFile? file;
  Future<Result<TutorSendReceipt>> Function(TutorSendRequest)? onSend;
  Future<Result<List<TutorMessage>>> Function(int?)? onMessages;
  Future<Result<TutorConversation>> Function()? onConversation;
  Future<Result<TutorConversation>> Function(int?)? onCreate;
  Future<Result<TutorConversationPage>> Function()? onConversations;
  static const settings = TutorConfig(
    enabled: true,
    maxMessageChars: 1000,
    dailyLimit: 10,
    attachment: TutorAttachmentPolicy(
      fileTypes: ['pdf', 'docx', 'pptx', 'xlsx', 'txt'],
      maxBytes: 10 * 1024 * 1024,
      maxPerConversation: 3,
      retentionDays: 7,
    ),
  );
  Future<Result<TutorConfig>> Function()? onConfig;
  Future<Result<TutorUsage?>> Function()? onUsage;
  Future<Result<TutorMessage>> Function(int)? onMessage;
  int messageReads = 0, usageReads = 0;
  @override
  Future<Result<TutorConfig>> config() async =>
      onConfig?.call() ?? const Result.success(settings);
  @override
  Future<Result<TutorUsage?>> usage() async {
    usageReads++;
    return onUsage?.call() ?? const Result.success(null);
  }

  @override
  Future<Result<TutorMessage>> message(int id) async {
    messageReads++;
    if (onMessage != null) return onMessage!(id);
    return Result.success(
      history.where((m) => m.id == id).firstOrNull ?? tutorMessage(id),
    );
  }

  @override
  TutorRepository createScope() => this;
  @override
  void clearSession() {
    clears++;
  }

  @override
  Future<Result<TutorConversationPage>> conversations({int page = 0}) async =>
      onConversations?.call() ?? Result.success(this.page);
  @override
  Future<Result<TutorConversation>> create({int? materialId}) async {
    creates++;
    return onCreate?.call(materialId) ?? Result.success(current);
  }

  @override
  Future<Result<TutorConversation>> conversation(int id) async =>
      onConversation?.call() ?? Result.success(current);
  @override
  Future<Result<List<TutorMessage>>> messages(int id, {int? beforeId}) async {
    reads++;
    return onMessages?.call(beforeId) ?? Result.success(List.of(history));
  }

  @override
  Future<Result<TutorSendReceipt>> send(
    int id,
    TutorSendRequest request,
  ) async {
    sent.add(request);
    return onSend?.call(request) ??
        const Result.success(
          TutorSendReceipt(10, 11, TutorMessageStatus.streaming),
        );
  }

  @override
  Future<Result<void>> cancel(int messageId) async {
    cancels++;
    return const Result.success(null);
  }

  @override
  Future<Result<void>> delete(int id) async => const Result.success(null);
  @override
  Future<Result<TutorFile?>> chooseFile() async => Result.success(file);
  @override
  Future<Result<TutorDocument>> upload(
    int id,
    TutorFile file, {
    required void Function(double) onProgress,
  }) async {
    uploads++;
    onProgress(1);
    return Result.success(doc);
  }

  @override
  Future<Result<TutorDocument>> document(int id) async => Result.success(doc);
}

TutorMessage tutorMessage(
  int id, {
  int conversation = 1,
  String content = '',
  TutorMessageStatus status = TutorMessageStatus.streaming,
  TutorRole role = TutorRole.assistant,
  List<TutorCitation> citations = const [],
  List<TutorAction> actions = const [],
}) => TutorMessage(
  id: id,
  conversationId: conversation,
  role: role,
  status: status,
  content: content,
  citations: citations,
  actions: actions,
);
Future<void> tutorTick() =>
    Future<void>.delayed(const Duration(milliseconds: 60));
