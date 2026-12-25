import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/features/ai_tutor/data/tutor_mapper.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';

import '../domain/chat.dart';
import 'chat_mapper.dart';

abstract interface class ChatSocket {
  Stream<Object?> get frames;
  void pong();
  Future<void> close();
}

typedef ChatSocketConnect = Future<ChatSocket> Function(Uri uri);

final class NativeChatSocket implements ChatSocket {
  NativeChatSocket(this.socket);
  final WebSocket socket;
  static Future<ChatSocket> connect(Uri uri) async {
    var abandoned = false;
    final work = WebSocket.connect(uri.toString());
    unawaited(
      work.then((socket) {
        if (abandoned) unawaited(socket.close());
      }, onError: (Object _) {}),
    );
    final socket = await work.timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        abandoned = true;
        throw TimeoutException('Realtime connection unavailable');
      },
    );
    socket.pingInterval = const Duration(seconds: 25);
    return NativeChatSocket(socket);
  }

  @override
  Stream<Object?> get frames => socket;
  @override
  void pong() => socket.add('pong');
  @override
  Future<void> close() async {
    await socket.close();
  }
}

final class ChatRealtimeService implements ChatRealtime, TutorRealtime {
  ChatRealtimeService(
    this.repository,
    this.baseUrl, {
    ChatSocketConnect? connect,
    double Function()? random,
    Stream<bool> onlineEvents = const Stream<bool>.empty(),
    this.retryBase = const Duration(seconds: 1),
    this.logger = const NoopAppLogger(),
  }) : _connectSocket = connect ?? NativeChatSocket.connect,
       _random = random ?? Random().nextDouble,
       _onlineEvents = onlineEvents;
  final ChatRepository repository;
  final AppLogger logger;
  final String baseUrl;
  final ChatSocketConnect _connectSocket;
  final double Function() _random;
  final Duration retryBase;
  final Stream<bool> _onlineEvents;
  StreamSubscription<bool>? _network;
  final _events = StreamController<ChatEvent>.broadcast(sync: true);
  final _tutorEvents = StreamController<TutorEvent>.broadcast(sync: true);
  @override
  Stream<TutorEvent> get tutorEvents => _tutorEvents.stream;
  final _seen = <String>{};
  StreamSubscription<Object?>? _subscription;
  ChatSocket? _socket;
  Timer? _retry;
  String? _account;
  bool _foreground = true, _disposed = false, _connecting = false;
  bool _enabled = false;
  int _generation = 0, _attempt = 0;
  @override
  Stream<ChatEvent> get events => _events.stream;
  @override
  void bind(String? accountId) {
    if (_account == accountId || _disposed) return;
    _stop();
    _account = accountId;
    _seen.clear();
    _attempt = 0;
    _events.add(const ChatSessionEnded());
    _tutorEvents.add(const TutorSessionEnded());
    if (_active) reconnect();
  }

  @override
  void setEnabled(bool enabled) {
    if (_disposed || _enabled == enabled) return;
    _enabled = enabled;
    if (enabled) {
      reconnect();
    } else {
      _stop();
      _events.add(const ChatConnectionEvent(false));
      _tutorEvents.add(const TutorConnection(false));
      logger.debug('Chat realtime: area inactive, connection stopped');
    }
  }

  @override
  void setForeground(bool foreground) {
    if (_foreground == foreground || _disposed) return;
    _foreground = foreground;
    if (!foreground) {
      _stop();
      _events.add(const ChatConnectionEvent(false));
      _tutorEvents.add(const TutorConnection(false));
    } else {
      reconnect();
    }
  }

  @override
  void reconnect() {
    if (!_active) return;
    if (_network == null) {
      final generation = _generation;
      _network = _onlineEvents.listen((online) {
        if (!_current(generation)) return;
        if (online) {
          reconnect();
        } else if (_socket != null) {
          _lost(generation, _socket!);
        }
      }, onError: (Object _) {});
    }
    if (_socket != null || _connecting) return;
    _retry?.cancel();
    _retry = null;
    unawaited(_connect());
  }

  @override
  void invalidateConversation(int conversationId) {
    if (_active && conversationId > 0) {
      _events.add(ChatRefreshEvent(conversationId));
    }
  }

  bool get _active => !_disposed && _enabled && _foreground && _account != null;
  bool _current(int generation) => _active && generation == _generation;
  Future<void> _connect() async {
    if (!_active || _connecting || _socket != null) return;
    _connecting = true;
    final generation = _generation;
    try {
      final result = await repository.ticket();
      if (!_current(generation)) return;
      if (result.isFailure) {
        logger.debug('Chat realtime: ticket request failed, retry scheduled');
        _schedule(generation);
        return;
      }
      final ticket = result.dataOrNull!;
      final base = Uri.parse(baseUrl);
      if (base.scheme != 'http' && base.scheme != 'https') {
        throw const FormatException('Invalid backend scheme');
      }
      final uri = base.replace(
        scheme: base.scheme == 'https' ? 'wss' : 'ws',
        path: '/api/v1/ws',
        queryParameters: {'ticket': ticket.ticket},
        fragment: '',
        userInfo: '',
      );
      final socket = await _connectSocket(uri);
      if (!_current(generation)) {
        await socket.close();
        return;
      }
      _socket = socket;
      _attempt = 0;
      // Subscribe before announcing connection: backfill and live events overlap safely.
      _subscription = socket.frames.listen(
        (frame) {
          if (_current(generation) && identical(_socket, socket)) _frame(frame);
        },
        onError: (Object _) => _lost(generation, socket),
        onDone: () => _lost(generation, socket),
        cancelOnError: true,
      );
      _events.add(const ChatConnectionEvent(true));
      _tutorEvents.add(const TutorConnection(true));
      logger.debug('Chat realtime: connected');
    } on Object {
      logger.debug('Chat realtime: connection failed, retry scheduled');
      if (_current(generation)) _schedule(generation);
    } finally {
      if (generation == _generation) _connecting = false;
    }
  }

  void _frame(Object? frame) {
    if (!_active) return;
    try {
      final raw = frame is String
          ? frame
          : frame is List<int>
          ? utf8.decode(frame)
          : null;
      if (raw == null) return;
      if (raw.trim() == 'ping') {
        _socket?.pong();
        return;
      }
      final event = ChatMapper.object(jsonDecode(raw));
      final userId = int.tryParse(_account ?? '');
      if (userId == null ||
          (event['targetUserId'] != null &&
              ChatMapper.realtimeId(event['targetUserId']) != userId)) {
        return;
      }
      final type = event['type'];
      if (type is String && type.startsWith('tutor.')) {
        final parsed = TutorMapper.event(type, event['data']);
        if (parsed != null) _tutorEvents.add(parsed);
        return;
      }
      final updated = type == 'chat.message.updated';
      if (type != 'chat.message' &&
          !updated &&
          type != 'chat.read' &&
          type != 'chat.conversation.updated') {
        logger.debug('Chat realtime: unsupported event ignored');
        return;
      }
      final eventId = ChatMapper.text(event['eventId']);
      if (eventId != null && _seen.contains(eventId)) return;
      ChatEvent parsed;
      if (type == 'chat.conversation.updated') {
        final data = ChatMapper.object(event['data']);
        parsed = ChatRefreshEvent(
          ChatMapper.realtimeId(data['conversationId']),
        );
      } else if (type == 'chat.message' || updated) {
        int? conversation;
        try {
          final data = ChatMapper.object(event['data']);
          conversation = ChatMapper.realtimeId(data['conversationId']);
          final message = ChatMapper.message(
            data['message'] ?? data,
            realtimeUserId: userId,
          );
          if (message.conversationId != conversation) return;
          parsed = ChatMessageEvent(message, updated: updated);
          logger.debug('Chat realtime: message received');
        } on Object {
          parsed = ChatRefreshEvent(conversation);
          logger.debug(
            'Chat realtime: incomplete message, authorized REST recovery requested',
          );
        }
      } else {
        final data = ChatMapper.object(event['data']);
        parsed = ChatReadEvent(
          ChatMapper.realtimeId(data['conversationId']),
          ChatMapper.realtimeId(data['readerId'] ?? data['userId']),
          ChatMapper.realtimeId(data['lastReadMessageId']),
        );
      }
      if (eventId != null && !_seen.add(eventId)) return;
      if (_seen.length > 512) _seen.remove(_seen.first);
      _events.add(parsed);
    } on Object {
      logger.debug('Chat realtime: malformed frame ignored');
    }
  }

  void _lost(int generation, ChatSocket socket) {
    if (!_current(generation) || !identical(_socket, socket)) return;
    _socket = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
    unawaited(socket.close());
    _events.add(const ChatConnectionEvent(false));
    _tutorEvents.add(const TutorConnection(false));
    logger.debug('Chat realtime: disconnected, retry scheduled');
    _schedule(generation);
  }

  void _schedule(int generation) {
    if (!_current(generation) || _retry != null) return;
    final multiplier = pow(2, min(_attempt++, 5)).toInt();
    final ms = min(
      30000,
      (retryBase.inMilliseconds * multiplier * (.8 + .4 * _random())).round(),
    );
    _retry = Timer(Duration(milliseconds: ms), () {
      _retry = null;
      unawaited(_connect());
    });
  }

  void _stop() {
    _generation++;
    _connecting = false;
    _retry?.cancel();
    _retry = null;
    unawaited(_network?.cancel());
    _network = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
    final socket = _socket;
    _socket = null;
    if (socket != null) unawaited(socket.close());
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _stop();
    _disposed = true;
    _account = null;
    _seen.clear();
    await _events.close();
    await _tutorEvents.close();
  }
}
