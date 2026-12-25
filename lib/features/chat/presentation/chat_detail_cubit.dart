import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:uuid/uuid.dart';

import '../domain/chat.dart';

enum ChatChange { none, initial, older, newer, send, status }

final class ChatDetailState {
  const ChatDetailState({
    this.conversation,
    this.messages = const [],
    this.loading = false,
    this.loadingOlder = false,
    this.hasOlder = true,
    this.connected = false,
    this.counterpartReadId = 0,
    this.failure,
    this.change = ChatChange.none,
    this.changeId = 0,
  });
  final ChatConversation? conversation;
  final List<ChatMessage> messages;
  final bool loading, loadingOlder, hasOlder, connected;
  final int counterpartReadId, changeId;
  final AppFailure? failure;
  final ChatChange change;
  ChatDetailState copy({
    ChatConversation? conversation,
    List<ChatMessage>? messages,
    bool? loading,
    bool? loadingOlder,
    bool? hasOlder,
    bool? connected,
    int? counterpartReadId,
    AppFailure? failure,
    ChatChange change = ChatChange.none,
  }) => ChatDetailState(
    conversation: conversation ?? this.conversation,
    messages: messages ?? this.messages,
    loading: loading ?? this.loading,
    loadingOlder: loadingOlder ?? this.loadingOlder,
    hasOlder: hasOlder ?? this.hasOlder,
    connected: connected ?? this.connected,
    counterpartReadId: counterpartReadId ?? this.counterpartReadId,
    failure: failure,
    change: change,
    changeId: change == ChatChange.none ? changeId : changeId + 1,
  );
}

final class ChatDetailCubit extends Cubit<ChatDetailState> {
  ChatDetailCubit(
    ChatRepository repository,
    this.realtime,
    this.conversationId,
    this.userId, {
    required this.onChanged,
    String Function()? uuid,
    ChatConversation? initialConversation,
  }) : repository = repository.createScope(),
       _uuid = uuid ?? const Uuid().v4,
       super(
         ChatDetailState(
           conversation: initialConversation?.id == conversationId
               ? initialConversation
               : null,
         ),
       ) {
    _subscription = realtime.events.listen(_event);
    if (state.conversation case final initial?) applyConversation(initial);
  }
  final ChatRepository repository;
  final ChatRealtime realtime;
  final int conversationId, userId;
  final void Function() onChanged;
  final String Function() _uuid;
  late final StreamSubscription<ChatEvent> _subscription;
  final _sending = <String>{};
  final _changing = <int>{};
  final _uploads = <String, ChatUpload>{};
  int? _recoveryCursor;
  int? _restCursor;
  int _generation = 0, _localOrder = 0, _readSent = 0, _readWanted = 0;
  bool _backfilling = false, _backfillAgain = false, _reading = false;
  Timer? _readTimer;
  bool _sessionActive = true;
  bool _refreshing = false;
  bool _refreshAgain = false;
  bool _current(int generation) =>
      !isClosed && _sessionActive && generation == _generation;
  int? get latestServerId => state.messages
      .where((m) => m.id != null)
      .map((m) => m.id!)
      .fold<int?>(null, (a, b) => a == null ? b : max(a, b));
  Future<void> load() async {
    if (state.loading || isClosed || !_sessionActive) return;
    final generation = _generation;
    emit(state.copy(loading: true));
    if (state.conversation == null) {
      final conversation = await repository.conversation(conversationId);
      if (!_current(generation)) return;
      if (conversation.isFailure) {
        if (_conversationUnavailable(conversation.failureOrNull!)) return;
        emit(state.copy(loading: false, failure: conversation.failureOrNull));
        return;
      }
      applyConversation(conversation.dataOrNull!);
    }
    final result = await repository.messages(conversationId);
    if (!_current(generation)) return;
    if (result.isFailure && _conversationUnavailable(result.failureOrNull!)) {
      return;
    }
    emit(
      state.copy(
        loading: false,
        failure: result.failureOrNull,
        hasOlder: result.isSuccess
            ? result.dataOrNull!.length == 30
            : state.hasOlder,
      ),
    );
    if (result.isSuccess) {
      _merge(result.dataOrNull!, ChatChange.initial);
      _advanceRestCursor(result.dataOrNull!);
    }
  }

  void applyConversation(ChatConversation conversation) {
    if (!_sessionActive || isClosed || conversation.id != conversationId) {
      return;
    }
    final cutoff = conversation.clearedBeforeId;
    if (cutoff < (state.conversation?.clearedBeforeId ?? 0)) return;
    emit(
      state.copy(
        conversation: conversation,
        counterpartReadId: max(
          state.counterpartReadId,
          conversation.readByOthers(userId),
        ),
        messages: cutoff == 0
            ? null
            : List.unmodifiable(
                state.messages.where((m) => m.id == null || m.id! > cutoff),
              ),
      ),
    );
  }

  Future<void> refresh() async {
    if (isClosed || !_sessionActive) return;
    if (_refreshing) {
      _refreshAgain = true;
      return;
    }
    _refreshing = true;
    final cursor = _recoveryCursor ?? _restCursor;
    final generation = _generation;
    try {
      final result = await repository.conversation(conversationId);
      if (!_current(generation)) return;
      if (result.isSuccess) {
        applyConversation(result.dataOrNull!);
      } else {
        if (_conversationUnavailable(result.failureOrNull!)) return;
        emit(state.copy(failure: result.failureOrNull));
      }
      await backfill(afterId: cursor);
    } finally {
      _refreshing = false;
      if (_refreshAgain && _current(generation)) {
        _refreshAgain = false;
        unawaited(refresh());
      }
    }
  }

  Future<void> older() async {
    if (state.loadingOlder || !state.hasOlder || state.loading) return;
    final first = state.messages
        .where((m) => m.id != null)
        .map((m) => m.id!)
        .firstOrNull;
    if (first == null) return;
    final generation = _generation;
    emit(state.copy(loadingOlder: true));
    final result = await repository.messages(conversationId, before: first);
    if (!_current(generation)) return;
    if (result.isFailure && _conversationUnavailable(result.failureOrNull!)) {
      return;
    }
    emit(
      state.copy(
        loadingOlder: false,
        failure: result.failureOrNull,
        hasOlder: result.isSuccess
            ? result.dataOrNull!.length == 30
            : state.hasOlder,
      ),
    );
    if (result.isSuccess) _merge(result.dataOrNull!, ChatChange.older);
  }

  Future<void> backfill({int? afterId}) async {
    if (isClosed || !_sessionActive) return;
    if (_backfilling) {
      _backfillAgain = true;
      return;
    }
    _backfilling = true;
    final generation = _generation;
    // Capture before any awaits, not after live events move the last ID forward.
    var after = afterId ?? _recoveryCursor ?? _restCursor;
    try {
      while (_current(generation)) {
        final result = await repository.messages(conversationId, after: after);
        if (!_current(generation)) return;
        if (result.isFailure) {
          if (_conversationUnavailable(result.failureOrNull!)) return;
          emit(state.copy(failure: result.failureOrNull));
          return;
        }
        final batch = result.dataOrNull!;
        _merge(batch, ChatChange.newer);
        _advanceRestCursor(batch);
        final next = batch
            .where((m) => m.id != null)
            .map((m) => m.id!)
            .fold<int?>(null, (a, b) => a == null ? b : max(a, b));
        if (batch.length < 30 ||
            next == null ||
            after != null && next <= after) {
          break;
        }
        after = next;
      }
      if (_current(generation)) _recoveryCursor = null;
    } finally {
      _backfilling = false;
      if (_backfillAgain && _current(generation)) {
        _backfillAgain = false;
        unawaited(backfill());
      }
    }
  }

  void _advanceRestCursor(List<ChatMessage> batch) {
    for (final message in batch) {
      if (message.id != null) _restCursor = max(_restCursor ?? 0, message.id!);
    }
  }

  void _merge(List<ChatMessage> incoming, ChatChange change) {
    if (incoming.isEmpty) return;
    final values = [...state.messages];
    var modified = false;
    for (final message in incoming) {
      if (message.conversationId != conversationId ||
          message.id == null ||
          message.id! <= (state.conversation?.clearedBeforeId ?? 0)) {
        continue;
      }
      final matches = values
          .where(
            (m) =>
                m.id == message.id ||
                message.clientMessageId != null &&
                    m.senderId == message.senderId &&
                    m.clientMessageId == message.clientMessageId,
          )
          .toList();
      // A late history page or send acknowledgement must not undo an edit or recall.
      final current = matches.where((m) => m.id == message.id).firstOrNull;
      if (current != null &&
          (current.deleted ||
              (!message.deleted &&
                  current.editedAt != null &&
                  (message.editedAt == null ||
                      message.editedAt!.isBefore(current.editedAt!))))) {
        continue;
      }
      if (matches.isEmpty) {
        values.add(message);
        modified = true;
      } else if (matches.length > 1 ||
          message.deleted ||
          message.editedAt != current?.editedAt ||
          matches.single.id == null ||
          matches.single.delivery != ChatDelivery.sent ||
          matches.single.clientMessageId == null &&
              message.clientMessageId != null) {
        final clientId = matches
            .map((m) => m.clientMessageId)
            .whereType<String>()
            .firstOrNull;
        values.removeWhere(matches.contains);
        values.add(message.withClientMessageId(clientId));
        modified = true;
      }
    }
    if (!modified) return;
    final updated = {
      for (final m in values)
        if (m.deleted || m.editedAt != null) m.id: m,
    };
    if (updated.isNotEmpty) {
      for (var i = 0; i < values.length; i++) {
        final message = values[i];
        final parent = updated[message.replyTo?.id];
        if (parent != null && message.replyTo?.deleted == false) {
          values[i] = message.withClientMessageId(
            null,
            reply: ChatReply.fromMessage(parent),
          );
        }
      }
    }
    values.sort(
      (a, b) => a.id != null && b.id != null
          ? a.id!.compareTo(b.id!)
          : a.id != null
          ? -1
          : b.id != null
          ? 1
          : a.localOrder.compareTo(b.localOrder),
    );
    emit(state.copy(messages: List.unmodifiable(values), change: change));
  }

  Future<bool> editMessage(ChatMessage message, String content) =>
      _changeMessage(message, content.trim());

  Future<bool> recallMessage(ChatMessage message) =>
      _changeMessage(message, null);

  Future<bool> _changeMessage(ChatMessage message, String? text) async {
    final generation = _generation;
    final id = message.id;
    if (!_current(generation) || id == null) return false;
    final current = state.messages.where((m) => m.id == id).firstOrNull;
    if (current == null ||
        !current.actionable ||
        !current.mine ||
        current.senderId != userId ||
        message.conversationId != conversationId) {
      return false;
    }
    if (text != null) {
      if (state.conversation?.canSend != true || !validChatEdit(text)) {
        return false;
      }
      if (text == current.content) return true;
    }
    if (!_changing.add(id)) return false;
    try {
      final result = text == null
          ? await repository.recallMessage(id)
          : await repository.editMessage(id, text);
      if (!_current(generation)) return false;
      final updated = result.dataOrNull;
      if (updated == null ||
          updated.id != id ||
          updated.senderId != userId ||
          updated.conversationId != conversationId) {
        return false;
      }
      _merge([updated], ChatChange.status);
      onChanged();
      return true;
    } finally {
      _changing.remove(id);
    }
  }

  void _replace(String clientId, ChatMessage Function(ChatMessage) update) {
    final index = state.messages.indexWhere(
      (m) => m.mine && m.clientMessageId == clientId,
    );
    if (index < 0 || state.messages[index].id != null) return;
    final messages = [...state.messages];
    messages[index] = update(messages[index]);
    emit(
      state.copy(
        messages: List.unmodifiable(messages),
        change: ChatChange.status,
      ),
    );
  }

  bool send(String text, {ChatImage? image, ChatMessage? replyTo}) {
    if (isClosed ||
        state.conversation?.canSend != true ||
        (replyTo != null &&
            (replyTo.conversationId != conversationId ||
                !replyTo.actionable)) ||
        !validChatContent(text, hasImage: image != null)) {
      return false;
    }
    final id = _uuid();
    final message = ChatMessage(
      conversationId: conversationId,
      senderId: userId,
      clientMessageId: id,
      content: text.trim().isEmpty ? null : text.trim(),
      mine: true,
      createdAt: DateTime.now(),
      replyTo: replyTo == null ? null : ChatReply.fromMessage(replyTo),
      attachmentName: image?.name,
      localImage: image,
      delivery: ChatDelivery.sending,
      localOrder: ++_localOrder,
    );
    emit(
      state.copy(
        messages: List.unmodifiable([...state.messages, message]),
        change: ChatChange.send,
      ),
    );
    unawaited(_send(message));
    return true;
  }

  Future<void> retry(String clientId) async {
    if (!_sessionActive ||
        _sending.contains(clientId) ||
        state.conversation?.canSend != true) {
      return;
    }
    var message = state.messages
        .where((m) => m.mine && m.clientMessageId == clientId)
        .firstOrNull;
    if (message == null ||
        message.id != null ||
        message.delivery != ChatDelivery.failed) {
      return;
    }
    if (message.uncertain) {
      final generation = _generation;
      await backfill();
      if (!_current(generation) || state.conversation?.canSend != true) return;
      message = state.messages
          .where((m) => m.mine && m.clientMessageId == clientId)
          .firstOrNull;
      if (message == null || message.id != null) return;
    }
    _replace(clientId, (m) => m.pending(delivery: ChatDelivery.sending));
    await _send(message);
  }

  Future<void> _send(ChatMessage message) async {
    final clientId = message.clientMessageId!;
    if (!_sending.add(clientId)) return;
    final generation = _generation;
    try {
      ChatAttachment? attachment;
      if (message.attachmentUrl != null) {
        attachment = ChatAttachment(
          message.attachmentUrl!,
          message.attachmentName!,
          message.attachmentType!,
          message.attachmentSize!,
        );
      }
      if (attachment == null && message.localImage != null) {
        final operation = ChatUpload();
        _uploads[clientId] = operation;
        var lastPercent = -1;
        final upload = await repository.upload(
          message.localImage!,
          operation: operation,
          onProgress: (progress) {
            final percent = (progress * 100).floor();
            if (_current(generation) &&
                !operation.cancelled &&
                percent > lastPercent) {
              lastPercent = percent;
              _replace(clientId, (m) => m.pending(progress: progress));
            }
          },
        );
        if (!_current(generation)) return;
        _uploads.remove(clientId);
        if (operation.cancelled) return;
        if (upload.isFailure) {
          _failed(clientId, upload.failureOrNull!);
          return;
        }
        attachment = upload.dataOrNull;
        _replace(clientId, (m) => m.pending(attachment: attachment));
      }
      final result = await repository.send(
        conversationId,
        clientMessageId: clientId,
        content: message.content,
        attachment: attachment,
        replyToId: message.replyTo?.id,
      );
      if (!_current(generation)) return;
      if (result.isSuccess) {
        _merge([result.dataOrNull!], ChatChange.status);
        onChanged();
      } else {
        _failed(clientId, result.failureOrNull!);
        if (result.failureOrNull?.code == AppErrorCode.timeout) {
          await backfill();
        }
      }
    } finally {
      _sending.remove(clientId);
      _uploads.remove(clientId);
    }
  }

  void cancelUpload(String clientId) {
    _uploads[clientId]?.cancel();
    _replace(clientId, (m) => m.pending(delivery: ChatDelivery.failed));
  }

  void _failed(String clientId, AppFailure failure) {
    if (_conversationUnavailable(failure)) return;
    if (state.messages.any(
      (m) => m.mine && m.clientMessageId == clientId && m.id != null,
    )) {
      return;
    }
    _replace(
      clientId,
      (m) => m.pending(
        delivery: ChatDelivery.failed,
        failure: failure,
        uncertain:
            failure.code == AppErrorCode.timeout ||
            failure.code == AppErrorCode.networkUnavailable,
      ),
    );
    if (failure.cause case ChatIssue(code: 9457)) {
      emit(
        state.copy(
          conversation: state.conversation?.readOnly(),
          failure: failure,
        ),
      );
    } else if (failure.cause case ChatIssue(code: 9451 || 9452)) {
      emit(
        state.copy(
          conversation: state.conversation?.readOnly(),
          failure: failure,
        ),
      );
    } else {
      emit(state.copy(failure: failure));
    }
  }

  bool _conversationUnavailable(AppFailure failure) {
    if (failure.cause case ChatIssue(code: 9453)) {
      _generation++;
      repository.clearSession();
      _readTimer?.cancel();
      emit(ChatDetailState(failure: failure, changeId: state.changeId + 1));
      return true;
    }
    if (failure.cause case ChatIssue(code: 9451 || 9452 || 9457)) {
      emit(
        state.copy(
          conversation: state.conversation?.readOnly(),
          failure: failure,
        ),
      );
    }
    return false;
  }

  void viewed(int messageId) {
    if (isClosed || messageId <= _readSent) return;
    if (!state.messages.any((m) => m.id == messageId && !m.mine)) return;
    _readWanted = max(_readWanted, messageId);
    _readTimer?.cancel();
    _readTimer = Timer(const Duration(milliseconds: 350), _flushRead);
  }

  Future<void> _flushRead() async {
    if (_reading || _readWanted <= _readSent || isClosed) return;
    _reading = true;
    final target = _readWanted, generation = _generation;
    final result = await repository.read(conversationId, target);
    if (!_current(generation)) return;
    _reading = false;
    if (result.isSuccess) {
      _readSent = max(_readSent, target);
      onChanged();
      if (_readWanted > _readSent) unawaited(_flushRead());
    }
  }

  void _event(ChatEvent event) {
    if (isClosed) return;
    if (event is ChatSessionEnded) {
      _sessionActive = false;
      _generation++;
      repository.clearSession();
      _readTimer?.cancel();
      emit(const ChatDetailState());
      return;
    }
    if (!_sessionActive) return;
    if (event is ChatMessageEvent) {
      if (event.message.conversationId != conversationId) return;
      if (event.updated &&
          !state.loading &&
          !state.messages.any((m) => m.id == event.message.id)) {
        return;
      }
      final change = event.updated ? ChatChange.status : ChatChange.newer;
      _merge([event.message], change);
    } else if (event is ChatReadEvent &&
        event.conversationId == conversationId &&
        (event.userId == state.conversation?.counterpartId ||
            state.conversation?.members.any(
                  (member) => member.id == event.userId,
                ) ==
                true) &&
        event.userId != userId) {
      emit(
        state.copy(
          counterpartReadId: max(
            state.counterpartReadId,
            event.lastReadMessageId,
          ),
        ),
      );
    } else if (event is ChatConnectionEvent) {
      if (!event.connected) _recoveryCursor ??= _restCursor;
      emit(state.copy(connected: event.connected));
      if (event.connected && !state.loading) unawaited(refresh());
    } else if (event is ChatRefreshEvent &&
        (event.conversationId == null ||
            event.conversationId == conversationId)) {
      unawaited(refresh());
    }
  }

  @override
  Future<void> close() async {
    _sessionActive = false;
    _generation++;
    _readTimer?.cancel();
    repository.clearSession();
    await _subscription.cancel();
    await super.close();
  }
}
