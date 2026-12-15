import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:nexlingo/features/authentication/domain/entities/oauth_callback.dart';
import 'package:nexlingo/features/authentication/domain/entities/oauth_failure.dart';
import 'package:nexlingo/features/authentication/domain/repositories/oauth_browser.dart';
import 'package:url_launcher/url_launcher.dart';

/// App-lifetime callback owner. Attach before startup awaits and before Router.
final class SystemOAuthBrowser
    with WidgetsBindingObserver
    implements OAuthBrowser {
  SystemOAuthBrowser({
    required String baseUrl,
    Future<bool> Function(Uri)? launch,
  }) : _baseUrl = baseUrl,
       _launch = launch ?? _launchExternal;

  final Future<bool> Function(Uri) _launch;
  final Set<String> _receivedCodes = {};
  Completer<String?>? _waiting;
  String? _pendingCallback;
  Timer? _returnTimer;
  Timer? _timeout;
  bool _attached = false;
  bool _disposed = false;
  bool _leftApp = false;
  final _callbacks = StreamController<void>.broadcast();
  @override
  Stream<void> get callbacks => _callbacks.stream;
  final String _baseUrl;

  Uri get authorizationUri {
    final uri = Uri.tryParse(_baseUrl);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      throw OAuthFailure.unavailable;
    }
    return uri.resolve('/oauth2/authorization/google');
  }

  void attach({String? initialUri}) {
    if (_attached || _disposed) return;
    _attached = true;
    WidgetsBinding.instance.addObserver(this);
    final uri = Uri.tryParse(
      initialUri ?? WidgetsBinding.instance.platformDispatcher.defaultRouteName,
    );
    if (uri != null) handleIncomingOAuthUri(uri);
  }

  /// Consume OAuth links, including duplicates, before Router can expose codes.
  bool handleIncomingOAuthUri(Uri uri) {
    if (_disposed || !OAuthCallback.isOAuthUri(uri)) return false;
    if (defaultTargetPlatform == TargetPlatform.iOS) return true;
    final parsed = OAuthCallback.parse(uri.toString());
    final code = parsed.code;
    if (code != null && !_receivedCodes.add(code)) return true;
    if (_waiting != null) {
      _finish(uri.toString());
    } else if (_pendingCallback == null) {
      _pendingCallback = uri.toString();
      _callbacks.add(null);
    }
    return true;
  }

  @override
  Future<bool> didPushRouteInformation(
    RouteInformation routeInformation,
  ) async => handleIncomingOAuthUri(routeInformation.uri);

  @override
  Future<bool> didPushRoute(String route) async {
    final uri = Uri.tryParse(route);
    return uri != null && handleIncomingOAuthUri(uri);
  }

  static Future<bool> _launchExternal(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  @override
  Future<String?> open() async {
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        _disposed ||
        _waiting != null) {
      throw OAuthFailure.unavailable;
    }
    final uri = authorizationUri;
    final waiting = Completer<String?>();
    _waiting = waiting;
    _leftApp = false;
    // Bound browser/plugin failures that never deliver a lifecycle callback.
    _timeout = Timer(const Duration(minutes: 5), () => _finish(null));
    unawaited(_openBrowser(uri, waiting));
    return waiting.future;
  }

  Future<void> _openBrowser(Uri uri, Completer<String?> waiting) async {
    try {
      if (!await _launch(uri) && identical(_waiting, waiting)) _failOpen();
    } catch (_) {
      if (identical(_waiting, waiting)) _failOpen();
    }
  }

  void _failOpen() {
    final waiting = _waiting;
    _clearWaiting();
    waiting?.completeError(OAuthFailure.unavailable);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_waiting == null) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _leftApp = true;
      _returnTimer?.cancel();
    } else if (state == AppLifecycleState.resumed && _leftApp) {
      // Some embedders deliver the URI just after the resumed lifecycle event.
      _returnTimer?.cancel();
      _returnTimer = Timer(const Duration(seconds: 1), () => _finish(null));
    }
  }

  void _finish(String? callback) {
    final waiting = _waiting;
    _clearWaiting();
    waiting?.complete(callback);
  }

  void _clearWaiting() {
    _waiting = null;
    _returnTimer?.cancel();
    _timeout?.cancel();
    _returnTimer = null;
    _timeout = null;
    _leftApp = false;
  }

  @override
  Future<bool> hasPendingCallback() async => _pendingCallback != null;

  @override
  Future<String?> takePendingCallback() async {
    final callback = _pendingCallback;
    _pendingCallback = null;
    return callback;
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    if (_attached) WidgetsBinding.instance.removeObserver(this);
    _finish(null);
    _pendingCallback = null;
    _receivedCodes.clear();
    await _callbacks.close();
  }
}
