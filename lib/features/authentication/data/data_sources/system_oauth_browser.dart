import 'dart:async';
import 'package:flutter/services.dart';
import 'package:nexlingo/features/authentication/domain/entities/oauth_failure.dart';
import 'package:nexlingo/features/authentication/domain/repositories/oauth_browser.dart';

final class SystemOAuthBrowser implements OAuthBrowser {
  SystemOAuthBrowser({required String baseUrl, MethodChannel? channel})
    : _baseUrl = baseUrl,
      _channel = channel ?? const MethodChannel('app.nexlingo/oauth_browser') {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'callbackAvailable') _callbacks.add(null);
    });
  }
  final _callbacks = StreamController<void>.broadcast();
  @override
  Stream<void> get callbacks => _callbacks.stream;
  final String _baseUrl;
  final MethodChannel _channel;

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

  @override
  Future<String?> open() async {
    try {
      return await _channel.invokeMethod<String>(
        'open',
        authorizationUri.toString(),
      );
    } on PlatformException {
      throw OAuthFailure.unavailable;
    } on MissingPluginException {
      throw OAuthFailure.unavailable;
    }
  }

  @override
  Future<bool> hasPendingCallback() async {
    try {
      return await _channel.invokeMethod<bool>('hasPendingCallback') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<String?> takePendingCallback() =>
      _channel.invokeMethod<String>('takePendingCallback');
}
