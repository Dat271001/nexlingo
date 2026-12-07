import '../../domain/tutor.dart';

/// Owns ordering only. REST and terminal events remain authoritative for content.
final class TutorStreamReducer {
  TutorStreamReducer(this.conversationId, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final int conversationId;
  final DateTime Function() _now;
  final _messages = <int, TutorMessage>{};
  final _streams = <int, _DeltaBuffer>{};
  final _orphans = <int, _Orphan>{};
  final _versions = <int, int>{};
  int revision = 0;
  final _reconcile = <int>{};
  bool get needsReconcile => _reconcile.isNotEmpty;
  Set<int> get reconcileIds => Set.unmodifiable(_reconcile);
  List<TutorMessage>? _cachedMessages;
  // A delta changes content, not order. Only insertions/evictions need a sort.
  List<TutorMessage>? _ordered;
  List<TutorMessage> get messages => _cachedMessages ??= List.unmodifiable(
    _ordered ??= _messages.values.toList()
      ..sort((a, b) => a.id.compareTo(b.id)),
  );
  Map<int, int> get versions => Map.of(_versions);
  int get orphanCount => _orphans.length;
  int get length => _messages.length;
  TutorMessage? message(int id) => _messages[id];
  void _markForReconcile(int id) {
    _reconcile.add(id);
    _versions[id] = ++revision;
  }

  void _put(TutorMessage message, {bool retainOlder = false}) {
    _cachedMessages = null;
    final ordered = _ordered;
    if (!_messages.containsKey(message.id)) {
      _ordered = null;
    } else if (ordered != null) {
      // Streaming normally patches the tail; older REST corrections are rare.
      final index = ordered.last.id == message.id
          ? ordered.length - 1
          : ordered.indexWhere((existing) => existing.id == message.id);
      ordered[index] = message;
    }
    _messages[message.id] = message;
    _versions[message.id] = ++revision;
    if (_messages.length > 300) {
      final evicted = _messages.keys.reduce(
        (a, b) => retainOlder ? (a > b ? a : b) : (a < b ? a : b),
      );
      _messages.remove(evicted);
      _ordered = null;
      _versions.remove(evicted);
      _streams.remove(evicted);
      _reconcile.remove(evicted);
    }
  }

  void snapshot(
    List<TutorMessage> items, {
    Map<int, int>? startedAt,
    bool retainOlder = false,
  }) {
    for (final m in items) {
      if (m.conversationId != conversationId) continue;
      // A lagging REST replica must not restart a finalized response.
      if (_messages[m.id]?.terminal == true && !m.terminal) continue;
      final existing = _messages[m.id];
      if (existing != null &&
          m.status == TutorMessageStatus.streaming &&
          existing.content.length > m.content.length &&
          existing.content.startsWith(m.content)) {
        continue;
      }
      if (startedAt != null &&
          (_versions[m.id] ?? 0) != (startedAt[m.id] ?? 0)) {
        continue;
      }
      _put(m, retainOlder: retainOlder);
      if (!_messages.containsKey(m.id)) continue;
      _reconcile.remove(m.id);
      _streams[m.id] = _DeltaBuffer(snapshot: true)
        ..finalizedMetadata = m.terminal;
      final orphan = _orphans.remove(m.id);
      if (orphan != null && _now().difference(orphan.created).inSeconds < 30) {
        for (final event in orphan.events) {
          apply(event);
        }
      }
    }
  }

  void acknowledge(TutorSendReceipt receipt, TutorSendRequest request) {
    if (!_messages.containsKey(receipt.userMessageId)) {
      _put(
        TutorMessage(
          id: receipt.userMessageId,
          conversationId: conversationId,
          role: TutorRole.user,
          status: TutorMessageStatus.completed,
          content: request.content ?? '',
          mode: request.mode,
          documentId: request.documentId,
          context: request.context,
        ),
      );
    }
    if (!_messages.containsKey(receipt.assistantMessageId)) {
      _put(
        TutorMessage(
          id: receipt.assistantMessageId,
          conversationId: conversationId,
          role: TutorRole.assistant,
          status: TutorMessageStatus.streaming,
          mode: request.mode,
          documentId: request.documentId,
        ),
      );
      _streams[receipt.assistantMessageId] = _DeltaBuffer();
    }
    final orphan = _orphans.remove(receipt.assistantMessageId);
    if (orphan != null && _now().difference(orphan.created).inSeconds < 30) {
      for (final event in orphan.events) {
        apply(event);
      }
    }
    if (receipt.status != TutorMessageStatus.streaming &&
        !(_messages[receipt.assistantMessageId]?.terminal ?? false)) {
      _markForReconcile(receipt.assistantMessageId);
    }
  }

  void apply(TutorEvent event) {
    if (event.conversationId != null &&
        event.conversationId != conversationId) {
      return;
    }
    final id = switch (event) {
      TutorDelta(:final messageId) => messageId,
      TutorDone(:final messageId) => messageId,
      TutorError(:final messageId) => messageId,
      TutorActions(:final messageId) => messageId,
      TutorCitations(:final messageId) => messageId,
      _ => null,
    };
    if (id == null) return;
    _orphans.removeWhere(
      (_, b) => _now().difference(b.created).inSeconds >= 30,
    );
    final m = _messages[id];
    if (m == null) {
      if (_orphans.length >= 16 && !_orphans.containsKey(id)) {
        _orphans.remove(_orphans.keys.first);
      }
      final b = _orphans.putIfAbsent(id, () => _Orphan(_now()));
      final bytes = switch (event) {
        TutorDelta(:final text) => text.length,
        TutorDone(:final content) ||
        TutorError(:final content) => content?.length ?? 0,
        _ => 128,
      };
      if (b.events.length < 128 && b.size + bytes <= 65536) {
        b.events.add(event);
        b.size += bytes;
      }
      return;
    }
    if (m.role != TutorRole.assistant) return;
    final b = _streams.putIfAbsent(id, () => _DeltaBuffer(snapshot: true));
    switch (event) {
      case TutorDelta(:final seq, :final text):
        if (m.terminal || b.snapshot || seq < b.next) return;
        if (b.deltas.containsKey(seq)) return;
        if (b.deltas.length >= 128 ||
            b.size + text.length > 65536 ||
            m.content.length + text.length > 262144) {
          b.deltas.clear();
          b.snapshot = true;
          _markForReconcile(id);
          return;
        }
        b.deltas[seq] = text;
        b.size += text.length;
        final result = StringBuffer(m.content);
        var changed = false;
        while (b.deltas.containsKey(b.next)) {
          final delta = b.deltas.remove(b.next++)!;
          result.write(delta);
          b.size -= delta.length;
          changed = true;
        }
        if (changed) _put(m.copyWith(content: result.toString()));
      case TutorCitations(:final items):
        if (b.finalizedMetadata) return;
        _put(m.copyWith(citations: items));
      case TutorActions(:final items):
        if (b.finalizedMetadata) return;
        _put(m.copyWith(actions: items));
      case TutorDone(
        :final status,
        :final content,
        :final citations,
        :final actions,
      ):
        if (status == TutorMessageStatus.unknown ||
            status == TutorMessageStatus.streaming ||
            (m.terminal &&
                (m.status != status ||
                    (content != null && m.content != content)))) {
          _markForReconcile(id);
          return;
        }
        if (m.terminal &&
            content == m.content &&
            (b.finalizedMetadata || (citations == null && actions == null))) {
          return;
        }
        if (content == null) _markForReconcile(id);
        b.deltas.clear();
        b.snapshot = true;
        b.finalizedMetadata = citations != null && actions != null;
        _put(
          m.copyWith(
            status: status,
            content: content,
            citations: citations,
            actions: actions,
          ),
        );
      case TutorError(:final content):
        if (m.status == TutorMessageStatus.failed && content == m.content) {
          return;
        }
        if (m.terminal &&
            (m.status != TutorMessageStatus.failed ||
                (content != null && content != m.content))) {
          _markForReconcile(id);
          return;
        }
        b.deltas.clear();
        b.snapshot = true;
        b.finalizedMetadata = true;
        _put(m.copyWith(status: TutorMessageStatus.failed, content: content));
        if (content == null) _markForReconcile(id);
      default:
        break;
    }
  }

  void suspend() {
    for (final b in _streams.values) {
      b.snapshot = true;
      b.deltas.clear();
    }
    _orphans.clear();
  }

  void clear() {
    _ordered = null;
    _cachedMessages = null;
    _messages.clear();
    _streams.clear();
    _orphans.clear();
    _versions.clear();
    _reconcile.clear();
  }
}

final class _DeltaBuffer {
  _DeltaBuffer({this.snapshot = false});
  bool snapshot;
  bool finalizedMetadata = false;
  int next = 1, size = 0;
  final deltas = <int, String>{};
}

final class _Orphan {
  _Orphan(this.created);
  final DateTime created;
  final events = <TutorEvent>[];
  int size = 0;
}
