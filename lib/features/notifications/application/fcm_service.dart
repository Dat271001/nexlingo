import 'dart:async';

import 'package:nexlingo/core/config/platform_features.dart';
import 'package:nexlingo/core/logging/app_logger.dart';

import '../domain/notification_repository.dart';
import '../domain/notification_target.dart';
import '../domain/push_gateway.dart';

final class FcmService {
  FcmService(this._gateway, this._repository);
  final PushGateway _gateway;
  final NotificationRepository _repository;
  static const _log = ConsoleAppLogger();
  void Function(PushNotice)? onForeground;
  void Function(PushNotice)? onChatForeground;
  void Function(PushNotice)? onTap;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  final Set<String> _seenForeground = {}, _seenTaps = {};
  Future<void>? _starting;
  Future<bool>? _permissionWork;
  Future<void> _tokenWork = Future.value();
  String? _account, _registeredToken, _attemptedToken;
  final Set<String> _ownedTokens = {};
  int _generation = 0;
  int _tokenEvent = 0;
  bool _permissionGranted = false;
  bool _ready = false, _disposed = false, _navigationReady = false;
  PushNotice? _pendingTap;

  Future<void> presentForeground(PushNotice notice) async {
    if (_disposed ||
        _account == null ||
        ((notice.title ?? '').isEmpty && (notice.body ?? '').isEmpty)) {
      return;
    }
    try {
      await _gateway.presentForeground(notice);
    } on Exception {
      _log.warning('[Push] OS notification could not be posted.');
    }
  }

  Future<void> start() => _starting ??= _start();

  Future<bool> requestPermissionForLogin({
    required bool Function() isCurrent,
  }) async {
    await start();
    if (!_ready || _disposed || !isCurrent()) return false;
    try {
      await _requestPermission();
      return true;
    } catch (_) {
      // Permission is optional and must not interfere with the Login form.
      return false;
    }
  }

  Future<bool> _requestPermission() => _permissionWork ??= _gateway
      .requestPermission()
      .whenComplete(() => _permissionWork = null);
  Future<void> _start() async {
    try {
      if (!await _gateway.initialize() || _disposed) {
        _starting = null;
        return;
      }
      _ready = true;
      _subscriptions.add(
        _gateway.tokenRefresh.listen((token) {
          _tokenEvent++;
          if (_account != null && _permissionGranted) {
            unawaited(_queueToken(token));
          }
        }, onError: (Object _) {}),
      );
      _subscriptions.add(
        _gateway.foreground.listen((notice) {
          if (_hiddenChat(notice)) return;
          if (_account != null && _remember(_seenForeground, notice.id)) {
            if (notice.target?.route == NotificationRoute.chat) {
              onChatForeground?.call(notice);
            }
            onForeground?.call(notice);
          }
        }, onError: (Object _) {}),
      );
      _subscriptions.add(
        _gateway.opened.listen(_opened, onError: (Object _) {}),
      );
      PushNotice? initial;
      try {
        initial = await _gateway.initialMessage();
      } catch (_) {
        // A failed cold-tap read must not prevent device-token registration.
      }
      if (_disposed) return;
      if (initial != null) _opened(initial);
      await synchronize();
    } catch (_) {
      // Push is optional; backend notifications remain available.
      _log.warning('[Push] Firebase initialization or listener setup failed.');
      if (!_ready) _starting = null;
    }
  }

  void bindAccount(String? account) {
    if (_disposed || _account == account) return;
    final replacing = _account != null;
    _generation++;
    _account = account;
    _registeredToken = null;
    _attemptedToken = null;
    _ownedTokens.clear();
    _permissionGranted = false;
    _navigationReady = false;
    if (replacing) _pendingTap = null;
    if (account != null) unawaited(synchronize());
  }

  Future<void> synchronize() async {
    final generation = _generation;
    if (!_ready || _account == null || _disposed) return;
    try {
      final permission = await _requestPermission();
      if (!_current(generation)) return;
      _permissionGranted = permission;
      if (!permission) {
        _log.debug('[Push] Notification permission not granted.');
        return;
      }
      final tokenEvent = _tokenEvent;
      final token = await _gateway.getToken();
      if (token == null) _log.debug('[Push] Device token not ready.');
      if (token != null && _current(generation) && tokenEvent == _tokenEvent) {
        await _queueToken(token);
      }
    } catch (_) {
      // Retry only on an auth/resume/token event, never a polling loop.
      _log.warning('[Push] Could not synchronize device permission or token.');
    }
  }

  Future<void> _queueToken(String token) {
    final account = _account;
    final generation = _generation;
    if (account == null || token.isEmpty) return Future.value();
    _tokenWork = _tokenWork
        .then((_) async {
          if (!_current(generation) || token == _registeredToken) return;
          final previous = _registeredToken;
          _attemptedToken = token;
          _ownedTokens.add(token);
          final result = await _repository.registerToken(account, token);
          if (!_current(generation)) return;
          if (result.isFailure) {
            _log.warning(
              '[Push] Device registration failed: ${result.failureOrNull?.code.name}',
            );
            return;
          }
          _log.debug('[Push] Device registration accepted.');
          _registeredToken = token;
          if (previous != null && previous != token) {
            final removed = await _repository.removeToken(account, previous);
            if (_current(generation) && removed.isSuccess) {
              _ownedTokens.remove(previous);
            }
          }
        })
        .catchError((Object _) {});
    return _tokenWork;
  }

  Future<void> beforeLogout() async {
    final account = _account;
    final tokens = {..._ownedTokens, ?_registeredToken, ?_attemptedToken};
    bindAccount(null);
    final cleanupGeneration = _generation;
    if (account == null) return;
    var active = true;
    bool current() => active && !_disposed && _generation == cleanupGeneration;
    try {
      await (() async {
        // Read the SDK token even if a refresh event was missed. Keep this read
        // alongside pending registration so logout retains its short deadline.
        final deviceToken = _logoutToken();
        // Complete any already-issued registration before its removal.
        await _tokenWork;
        if (!current()) return;
        final token = await deviceToken;
        if (token != null && token.isNotEmpty) tokens.add(token);
        if (!current()) return;
        await Future.wait(
          tokens.map((token) => _repository.removeToken(account, token)),
        );
      })().timeout(const Duration(seconds: 3));
    } catch (_) {
      // Logout always proceeds. Every transport call has its own deadline.
    } finally {
      active = false;
    }
  }

  Future<String?> _logoutToken() async {
    try {
      return await (() async {
        if (!_ready) await start();
        if (!_ready || _disposed) return null;
        return _gateway.getToken();
      })().timeout(const Duration(seconds: 1));
    } catch (_) {
      // SDK failure must not prevent removal of tokens already known locally.
      return null;
    }
  }

  bool _current(int generation) =>
      !_disposed && generation == _generation && _account != null;

  void setNavigationReady(bool ready) {
    _navigationReady = ready;
    _flushTap();
  }

  bool _hiddenChat(PushNotice notice) =>
      !PlatformFeatures.userMessaging &&
      notice.target?.route == NotificationRoute.chat;

  void _opened(PushNotice notice) {
    if (_disposed || _hiddenChat(notice) || !_remember(_seenTaps, notice.id)) {
      return;
    }
    // Final destinations re-fetch the owned report/eligibility after login.
    // Preserve only those explicit intents; other unbound targets keep the
    // established inbox fallback. Account replacement still clears the intent.
    final route = notice.target?.route;
    final finalIntent =
        route == NotificationRoute.finalReport ||
        route == NotificationRoute.finalTest ||
        route == NotificationRoute.chat;
    _pendingTap = _account == null && !finalIntent
        ? PushNotice(id: notice.id)
        : notice;
    _flushTap();
  }

  void _flushTap() {
    final notice = _pendingTap;
    if (!_navigationReady || _account == null || notice == null || _disposed) {
      return;
    }
    _pendingTap = null;
    onTap?.call(notice);
  }

  bool _remember(Set<String> seen, String id) {
    if (!seen.add(id)) return false;
    if (seen.length > 100) seen.remove(seen.first);
    return true;
  }

  Future<void> dispose() async {
    _disposed = true;
    _generation++;
    onForeground = null;
    onChatForeground = null;
    onTap = null;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
  }
}
