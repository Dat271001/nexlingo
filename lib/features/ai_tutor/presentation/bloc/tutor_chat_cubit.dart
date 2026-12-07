import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:uuid/uuid.dart';

import '../../domain/tutor.dart';
import 'tutor_stream_reducer.dart';

final class TutorChatState {
  const TutorChatState({
    this.conversation,
    this.isDraft = false,
    this.messages = const [],
    this.loading = true,
    this.refreshing = false,
    this.sending = false,
    this.stopping = false,
    this.uploading = false,
    this.uploadProgress = 0,
    this.hasOlder = false,
    this.loadingOlder = false,
    this.pending,
    this.uncertain = false,
    this.waiting = false,
    this.unavailable = false,
    this.accessLost = false,
    this.failure,
    this.notice = 0,
    this.accepted = 0,
    this.uploadUncertain = false,
    this.historyUnavailable = false,
    this.historyWindow = false,
    this.config,
    this.usage,
    this.questionContext,
    this.contextRejected = false,
    this.coolingDown = false,
    this.retryAt,
  });
  final TutorConversation? conversation;
  final bool isDraft;
  final List<TutorMessage> messages;
  final bool loading,
      refreshing,
      sending,
      stopping,
      uploading,
      hasOlder,
      loadingOlder;
  final bool uncertain, waiting, unavailable, accessLost, uploadUncertain;
  final bool historyUnavailable;
  final bool historyWindow;
  final double uploadProgress;
  final TutorSendRequest? pending;
  final AppFailure? failure;
  final int notice, accepted;
  final TutorConfig? config;
  final TutorUsage? usage;
  final TutorQuestionContext? questionContext;
  final bool contextRejected, coolingDown;
  final DateTime? retryAt;
  TutorMessage? get streaming {
    for (var i = messages.length - 1; i >= 0; i--) {
      final m = messages[i];
      if (m.role == TutorRole.assistant &&
          m.status == TutorMessageStatus.streaming) {
        return m;
      }
    }
    return null;
  }

  bool get canSend =>
      (isDraft || conversation != null) &&
      config?.enabled == true &&
      conversation?.documentRemoved != true &&
      !contextRejected &&
      !coolingDown &&
      !loading &&
      !sending &&
      !uploading &&
      !unavailable &&
      !accessLost &&
      !uncertain &&
      !historyUnavailable &&
      !historyWindow &&
      streaming == null &&
      (conversation?.document?.ready ?? true);
}

final class TutorChatCubit extends Cubit<TutorChatState> {
  TutorChatCubit(
    TutorRepository repository,
    TutorRealtime realtime, {
    int? conversationId,
    this.materialId,
    TutorQuestionContext? questionContext,
    String Function()? uuid,
    this.watchdog = const Duration(seconds: 5),
    this.recoveryDelays = const [
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
    ],
  }) : repository = repository.createScope(),
       _id = conversationId,
       _questionContext = questionContext,
       _uuid = uuid ?? const Uuid().v4,
       super(TutorChatState(isDraft: conversationId == null)) {
    _revision = this.repository.revision;
    _subscription = realtime.tutorEvents.listen(_event);
  }
  final TutorRepository repository;
  final int? materialId;
  final String Function() _uuid;
  final Duration watchdog;
  final List<Duration> recoveryDelays;
  late final int _revision;
  late final StreamSubscription<TutorEvent> _subscription;
  int? _id;
  TutorStreamReducer? _reducer;
  TutorConversation? _conversation;
  TutorSendRequest? _pending;
  TutorConfig? _config;
  TutorUsage? _usage;
  TutorQuestionContext? _questionContext;
  bool _contextRejected = false, _usageReading = false, _usageDirty = false;
  DateTime? _retryAt;
  Timer? _cooldown;
  bool get _coolingDown => _retryAt?.isAfter(DateTime.now()) ?? false;
  AppFailure? _failure;
  bool _loading = true,
      _refreshing = false,
      _sending = false,
      _stopping = false,
      _uploading = false,
      _hasOlder = false,
      _loadingOlder = false,
      _uncertain = false,
      _waiting = false,
      _unavailable = false,
      _accessLost = false,
      _active = true,
      _ended = false,
      _uploadUncertain = false;
  int _notice = 0, _accepted = 0, _poll = 0;
  double _uploadProgress = 0;
  Timer? _batch, _recovery, _remoteRefresh;
  bool _remoteDirty = false;
  bool _historyUnavailable = false;
  bool _historyWindow = false;
  final _documentsInFlight = <int>{};
  bool get _valid => !isClosed && !_ended && repository.revision == _revision;
  void _publish() {
    if (!_valid) return;
    emit(
      TutorChatState(
        conversation: _conversation,
        isDraft: _id == null,
        messages: _reducer?.messages ?? const [],
        loading: _loading,
        refreshing: _refreshing,
        sending: _sending,
        stopping: _stopping,
        uploading: _uploading,
        uploadProgress: _uploadProgress,
        hasOlder: _hasOlder,
        loadingOlder: _loadingOlder,
        pending: _pending,
        uncertain: _uncertain,
        waiting: _waiting,
        unavailable: _unavailable,
        accessLost: _accessLost,
        failure: _failure,
        notice: _notice,
        accepted: _accepted,
        uploadUncertain: _uploadUncertain,
        historyUnavailable: _historyUnavailable,
        historyWindow: _historyWindow,
        config: _config,
        usage: _usage,
        questionContext: _questionContext,
        contextRejected: _contextRejected,
        coolingDown: _coolingDown,
        retryAt: _retryAt,
      ),
    );
  }

  void _fail(AppFailure failure) {
    _failure = failure;
    _notice++;
    final code = TutorIssue.from(failure);
    final issue = TutorIssue.details(failure);
    if (issue?.isRateLimit == true && (issue?.retryAfterSeconds ?? 0) > 0) {
      _retryAt = DateTime.now().add(
        Duration(seconds: issue!.retryAfterSeconds!),
      );
      _cooldown?.cancel();
      _cooldown = Timer(Duration(seconds: issue.retryAfterSeconds!), () {
        _retryAt = null;
        _publish();
      });
    }
    if (code == 9515) _contextRejected = true;
    if (code == 9512) _unavailable = true;
    if (code == 9500 ||
        failure.code == AppErrorCode.sessionExpired ||
        failure.code == AppErrorCode.unauthorized) {
      _accessLost = true;
      _conversation = null;
      _reducer?.clear();
      _pending = null;
      _recovery?.cancel();
    }
    if (_unavailable || _accessLost) {
      _recovery?.cancel();
      _recovery = null;
      _remoteRefresh?.cancel();
      _remoteRefresh = null;
    }
    _publish();
  }

  Future<void> load() async {
    if (!_valid || _refreshing || _sending) return;
    _refreshing = true;
    _unavailable = false;
    _waiting = false;
    _poll = 0;
    _publish();
    final settings = await repository.config();
    if (!_valid) return;
    _config = settings.dataOrNull;
    if (settings.isFailure || !_config!.enabled) {
      _refreshing = false;
      _loading = false;
      _fail(
        settings.failureOrNull ??
            const AppFailure(
              code: AppErrorCode.validation,
              message: 'Tutor disabled',
              cause: TutorIssue(9512),
            ),
      );
      // Existing history remains readable if configuration temporarily fails.
      if (_id == null || _accessLost) return;
      _refreshing = true;
    } else {
      unawaited(refreshUsage());
    }
    final id = _id;
    if (id == null) {
      _loading = false;
      _refreshing = false;
      _publish();
      return;
    }
    final result = await repository.conversation(id);
    if (!_valid) return;
    _refreshing = false;
    if (result.isFailure) {
      _loading = false;
      _fail(result.failureOrNull!);
      return;
    }
    _conversation = result.dataOrNull!;
    _id = _conversation!.id;
    _accessLost = false;
    _reducer ??= TutorStreamReducer(_id!);
    await refresh();
  }

  Future<void> refreshUsage() async {
    if (!_valid) return;
    if (_usageReading) {
      _usageDirty = true;
      return;
    }
    _usageReading = true;
    do {
      _usageDirty = false;
      final result = await repository.usage();
      if (!_valid) break;
      _usage = result.dataOrNull;
      _publish();
    } while (_usageDirty && _valid);
    _usageReading = false;
  }

  void clearContext() {
    if (!_valid || _sending || _uncertain) return;
    _questionContext = null;
    _contextRejected = false;
    _publish();
  }

  Future<void> recover({bool automatic = false}) async {
    if (!_valid ||
        !_active ||
        _refreshing ||
        _sending ||
        _uncertain ||
        _id == null ||
        _reducer == null) {
      return;
    }
    final targets = {
      ..._reducer!.reconcileIds,
      for (final m in _reducer!.messages)
        if (m.status == TutorMessageStatus.streaming) m.id,
    };
    if (targets.isEmpty) {
      await refresh(automatic: automatic);
      return;
    }
    _refreshing = true;
    if (!automatic) {
      _poll = 0;
      _waiting = false;
    }
    _publish();
    for (final id in targets) {
      final versions = _reducer!.versions;
      final result = await repository.message(id);
      if (!_valid) return;
      if (result.isSuccess &&
          result.dataOrNull!.conversationId == _id &&
          result.dataOrNull!.id == id) {
        _reducer!.snapshot([result.dataOrNull!], startedAt: versions);
        if (result.dataOrNull!.terminal) unawaited(refreshUsage());
      } else if (result.isFailure &&
          (!automatic ||
              {9500, 9512}.contains(TutorIssue.from(result.failureOrNull)))) {
        _fail(result.failureOrNull!);
      }
    }
    _refreshing = false;
    _scheduleRecovery();
    _publish();
    for (final doc in _conversation?.documents ?? <TutorDocument>[]) {
      if (doc.processing) unawaited(refreshDocument(doc.id));
    }
  }

  Future<void> refresh({bool automatic = false, bool latest = false}) async {
    if (!_valid ||
        _id == null ||
        _reducer == null ||
        (_historyWindow && !latest) ||
        _refreshing ||
        !_active ||
        _sending ||
        _uncertain) {
      return;
    }
    _refreshing = true;
    if (!automatic) {
      _poll = 0;
      _waiting = false;
    }
    final versions = _reducer!.versions;
    _publish();
    final result = await repository.messages(_id!);
    if (!_valid) return;
    _loading = false;
    _refreshing = false;
    if (result.isFailure) {
      _historyUnavailable = _reducer!.length == 0;
      if (!automatic ||
          {9500, 9505, 9512}.contains(TutorIssue.from(result.failureOrNull)) ||
          result.failureOrNull?.code == AppErrorCode.sessionExpired ||
          result.failureOrNull?.code == AppErrorCode.unauthorized) {
        _fail(result.failureOrNull!);
      }
      _scheduleRecovery();
      _publish();
      return;
    }
    final items = result.dataOrNull!;
    _historyUnavailable = false;
    if (latest) {
      _reducer!.clear();
      _historyWindow = false;
    }
    _reducer!.snapshot(items, startedAt: latest ? null : versions);
    if (_reducer!.length == items.length) {
      _hasOlder = items.length == TutorLimits.messagePageSize;
    }
    _scheduleRecovery();
    _publish();
    if (_remoteDirty) _scheduleRemoteRefresh();
    for (final doc in _conversation?.documents ?? <TutorDocument>[]) {
      if (doc.processing) unawaited(refreshDocument(doc.id));
    }
  }

  Future<void> older() async {
    if (!_valid ||
        !_hasOlder ||
        _loadingOlder ||
        _id == null ||
        _sending ||
        _uncertain ||
        state.streaming != null) {
      return;
    }
    final before = _reducer!.messages.first.id;
    _loadingOlder = true;
    _publish();
    final result = await repository.messages(_id!, beforeId: before);
    if (!_valid) return;
    _loadingOlder = false;
    if (result.isFailure) {
      _fail(result.failureOrNull!);
      return;
    }
    final items = result.dataOrNull!;
    _historyWindow = _historyWindow || _reducer!.length + items.length > 300;
    _reducer!.snapshot(items, retainOlder: true);
    _hasOlder = items.length == TutorLimits.messagePageSize;
    _publish();
  }

  Future<void> ask(String content, {TutorQuestionContext? context}) async {
    final text = content.trim();
    if (!state.canSend ||
        text.isEmpty ||
        text.length > _config!.maxMessageChars) {
      return;
    }
    _pending = TutorSendRequest(
      clientMessageId: _uuid(),
      content: text,
      context: context ?? _questionContext,
    );
    await _send();
  }

  Future<void> summary(TutorDocument doc) async {
    if (!state.canSend ||
        !doc.ready ||
        !(_conversation?.documents.any((d) => d.id == doc.id) ?? false)) {
      return;
    }
    _pending = TutorSendRequest(
      clientMessageId: _uuid(),
      mode: TutorMessageMode.summary,
      documentId: doc.id == _conversation?.document?.id ? null : doc.id,
    );
    await _send();
  }

  Future<void> retrySend() async {
    if (!_valid ||
        _sending ||
        !_uncertain ||
        _pending == null ||
        _coolingDown ||
        _unavailable ||
        _accessLost ||
        _config?.enabled != true ||
        _conversation?.documentRemoved == true) {
      return;
    }
    await _send();
  }

  Future<void> retryAnswer(TutorMessage message) async {
    if (!state.canSend || message.status != TutorMessageStatus.failed) return;
    final previous = state.messages
        .where((m) => m.id < message.id && m.role == TutorRole.user)
        .lastOrNull;
    if (previous == null || previous.mode == TutorMessageMode.unknown) return;
    if (previous.mode == TutorMessageMode.summary) {
      final doc =
          _conversation?.documents
              .where((d) => d.id == previous.documentId)
              .firstOrNull ??
          _conversation?.document;
      if (doc != null) await summary(doc);
    } else {
      await ask(previous.content, context: previous.context);
    }
  }

  Future<void> _send() async {
    if (!_valid || _pending == null || _sending) return;
    final request = _pending!;
    _sending = true;
    _uncertain = false;
    _waiting = false;
    _poll = 0;
    _publish();
    if (_id == null) {
      final created = await repository.create(materialId: materialId);
      if (!_valid) return;
      if (created.isFailure) {
        _sending = false;
        _pending = null;
        _fail(created.failureOrNull!);
        return;
      }
      final conversation = created.dataOrNull!;
      _id = conversation.id;
      _conversation = conversation;
      _reducer = TutorStreamReducer(conversation.id);
      if (conversation.documentRemoved ||
          !(conversation.document?.ready ?? true)) {
        _sending = false;
        _pending = null;
        _scheduleRecovery();
        _publish();
        return;
      }
      _publish();
    }
    final result = await repository.send(_id!, request);
    if (!_valid) return;
    unawaited(refreshUsage());
    _sending = false;
    if (result.isFailure) {
      final failure = result.failureOrNull!, code = TutorIssue.from(failure);
      _uncertain = code == null;
      if (!_uncertain) _pending = null;
      _fail(failure);
      if (code == 9505) await reconcileAttachments();
      if (code == 9502) await refresh();
      return;
    }
    _reducer!.acknowledge(result.dataOrNull!, request);
    _pending = null;
    _questionContext = null;
    _accepted++;
    _publish();
    if (_reducer!.needsReconcile) await recover(automatic: true);
    _scheduleRecovery();
  }

  Future<void> stop() async {
    final message = state.streaming;
    if (!_valid || message == null || _stopping) return;
    _stopping = true;
    _publish();
    final result = await repository.cancel(message.id);
    if (!_valid) return;
    _stopping = false;
    if (result.isFailure && TutorIssue.from(result.failureOrNull) != 9511) {
      _fail(result.failureOrNull!);
    }
    // Cancellation acknowledgement is not a fabricated terminal message.
    await recover();
  }

  Future<void> attach() async {
    if (!_valid ||
        _uploading ||
        _uploadUncertain ||
        _id == null ||
        _conversation == null ||
        _config?.enabled != true ||
        _conversation!.documentRemoved ||
        _conversation!.attachments.length >=
            _config!.attachment.maxPerConversation ||
        _unavailable ||
        _accessLost) {
      return;
    }
    _uploading = true;
    _uploadProgress = 0;
    _publish();
    final selected = await repository.chooseFile();
    if (!_valid) return;
    if (selected.isFailure || selected.dataOrNull == null) {
      _uploading = false;
      if (selected.isFailure) _fail(selected.failureOrNull!);
      _publish();
      return;
    }
    final result = await repository.upload(
      _id!,
      selected.dataOrNull!,
      onProgress: (value) {
        if (_valid) {
          _uploadProgress = value;
          _publish();
        }
      },
    );
    if (!_valid) return;
    _uploading = false;
    if (result.isFailure) {
      _uploadUncertain = TutorIssue.from(result.failureOrNull) == null;
      _fail(result.failureOrNull!);
      if (_uploadUncertain) await reconcileAttachments();
      return;
    }
    final doc = result.dataOrNull!;
    _replaceDocument(doc, attachment: true);
    _poll = 0;
    _publish();
    _scheduleRecovery();
  }

  Future<void> reconcileAttachments() async {
    if (!_valid || _id == null) return;
    final result = await repository.conversation(_id!);
    if (!_valid) return;
    if (result.isFailure) {
      _fail(result.failureOrNull!);
      return;
    }
    _conversation = result.dataOrNull!;
    _uploadUncertain = false;
    _publish();
  }

  void _replaceDocument(TutorDocument doc, {bool attachment = false}) {
    final c = _conversation;
    if (c == null) return;
    final docs = {
      ...{for (final d in c.attachments) d.id: d},
      if (attachment || c.attachments.any((d) => d.id == doc.id)) doc.id: doc,
    };
    _conversation = TutorConversation(
      id: c.id,
      title: c.title,
      createdAt: c.createdAt,
      updatedAt: c.updatedAt,
      documentRemoved: c.documentRemoved,
      document: c.document?.id == doc.id ? doc : c.document,
      attachments: docs.values.toList(),
    );
  }

  Future<void> refreshDocument(int id) async {
    if (!_valid || !_active || !_documentsInFlight.add(id)) return;
    final result = await repository.document(id);
    _documentsInFlight.remove(id);
    if (!_valid) return;
    if (result.isFailure) {
      if (TutorIssue.from(result.failureOrNull) == 9505) {
        final c = _conversation;
        if (c != null) {
          _conversation = TutorConversation(
            id: c.id,
            title: c.title,
            documentRemoved: c.documentRemoved || c.document?.id == id,
            document: c.document?.id == id ? null : c.document,
            attachments: c.attachments.where((d) => d.id != id).toList(),
          );
        }
      }
      _fail(result.failureOrNull!);
      return;
    }
    _replaceDocument(result.dataOrNull!);
    _scheduleRecovery();
    _publish();
  }

  // V1 events have no conversation ID. Only REST may attach another device's
  // messages to this conversation; coalesce terminal events, never poll deltas.
  void _scheduleRemoteRefresh() {
    if (_remoteRefresh != null || !_valid || !_active) return;
    _remoteRefresh = Timer(const Duration(milliseconds: 500), () {
      _remoteRefresh = null;
      if (!_valid || !_active || _refreshing || _sending) return;
      _remoteDirty = false;
      unawaited(refresh(automatic: true));
    });
  }

  void _event(TutorEvent event) {
    if (event is TutorSessionEnded) {
      _end();
      return;
    }
    if (!_valid || !_active) return;
    if (event.conversationId != null && event.conversationId != _id) return;
    if (event is TutorConnection) {
      if (!event.connected) _reducer?.suspend();
      if (event.connected && _id != null) {
        unawaited(recover());
        unawaited(refreshUsage());
      } else {
        _scheduleRecovery();
      }
      return;
    }
    if (event is TutorDocumentChanged) {
      if (_conversation?.documents.any((d) => d.id == event.documentId) ??
          false) {
        unawaited(refreshDocument(event.documentId));
      }
      return;
    }
    final terminalId = switch (event) {
      TutorDone(:final messageId) || TutorError(:final messageId) => messageId,
      _ => null,
    };
    if (terminalId != null &&
        _reducer?.message(terminalId) == null &&
        !_sending &&
        !_uncertain) {
      _remoteDirty = true;
      _scheduleRemoteRefresh();
    }
    final eventId = switch (event) {
      TutorDelta(:final messageId) ||
      TutorCitations(:final messageId) ||
      TutorActions(:final messageId) ||
      TutorDone(:final messageId) ||
      TutorError(:final messageId) => messageId,
      _ => null,
    };
    final wasStreaming =
        eventId != null &&
        _reducer?.message(eventId)?.status == TutorMessageStatus.streaming;
    final before = _reducer?.revision;
    _reducer?.apply(event);
    if (wasStreaming && event is TutorError) {
      _fail(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Tutor response failed',
          cause: TutorIssue(event.code),
        ),
      );
    }
    if (wasStreaming && before != _reducer?.revision) {
      _waiting = false;
      _recovery?.cancel();
      _recovery = null;
      _poll = 0;
    }
    if (terminalId != null &&
        wasStreaming &&
        _reducer?.message(terminalId)?.terminal == true) {
      unawaited(refreshUsage());
    }
    _batch ??= Timer(const Duration(milliseconds: 48), () {
      _batch = null;
      if (!_valid || !_active) return;
      _scheduleRecovery();
      _publish();
      if (_reducer?.needsReconcile ?? false) {
        unawaited(recover(automatic: true));
      }
    });
  }

  bool get _needsRecovery =>
      (_reducer?.needsReconcile ?? false) ||
      (_reducer?.messages.any(
            (m) => m.status == TutorMessageStatus.streaming,
          ) ??
          false) ||
      (_conversation?.documents.any((d) => d.processing) ?? false);
  void _scheduleRecovery() {
    if (_unavailable || _accessLost) return;
    if (!_needsRecovery) {
      _recovery?.cancel();
      _recovery = null;
      _waiting = false;
      return;
    }
    if (!_valid ||
        !_active ||
        _recovery != null ||
        _refreshing ||
        _sending ||
        !_needsRecovery) {
      return;
    }
    if (_poll >= recoveryDelays.length) {
      _waiting = true;
      _publish();
      return;
    }
    _recovery = Timer(_poll == 0 ? watchdog : recoveryDelays[_poll], () {
      _recovery = null;
      _poll++;
      if (_valid && _active) unawaited(recover(automatic: true));
    });
  }

  void setActive(bool active) {
    if (_active == active || !_valid) return;
    _active = active;
    if (!active) {
      _recovery?.cancel();
      _recovery = null;
      _batch?.cancel();
      _batch = null;
      _remoteRefresh?.cancel();
      _remoteRefresh = null;
      _reducer?.suspend();
    } else if (_id != null) {
      unawaited(recover());
      unawaited(refreshUsage());
    }
  }

  void _end() {
    _ended = true;
    _batch?.cancel();
    _recovery?.cancel();
    _remoteRefresh?.cancel();
    _cooldown?.cancel();
    _config = null;
    _usage = null;
    _questionContext = null;
    repository.clearSession();
    _reducer?.clear();
    _pending = null;
    _conversation = null;
    if (!isClosed) emit(const TutorChatState(loading: false, accessLost: true));
  }

  @override
  Future<void> close() async {
    _end();
    await _subscription.cancel();
    await super.close();
  }
}
