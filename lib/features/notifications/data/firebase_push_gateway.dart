import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:nexlingo/core/logging/crash_reporting.dart';
import 'package:nexlingo/core/logging/firebase_crash_sink.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/push_gateway.dart';
import 'push_notice_mapper.dart';

@pragma('vm:entry-point')
Future<void> nexlingoBackgroundMessage(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp();
  }
  // The OS presents notification payloads. The authenticated inbox is read
  // on resume; this isolate never owns UI, navigation or account state.
}

final class FirebasePushGateway implements PushGateway {
  FirebasePushGateway(this._preferences, {FirebaseMessaging? messaging})
    : _injectedMessaging = messaging;
  final SharedPreferences _preferences;
  final FirebaseMessaging? _injectedMessaging;
  Future<bool>? _permissionRequest;
  static const _permissionKey = 'notifications.permissionRequested';
  static bool _backgroundRegistered = false;
  static Future<void>? _initializing;
  FirebaseMessaging get _messaging =>
      _injectedMessaging ?? FirebaseMessaging.instance;

  @override
  Future<bool> initialize() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return false;
    }
    await (_initializing ??= _initializeFirebase());
    unawaited(
      CrashReporting.instance.attach(() => FirebaseCrashSink(_preferences)),
    );
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
    if (!_backgroundRegistered) {
      FirebaseMessaging.onBackgroundMessage(nexlingoBackgroundMessage);
      _backgroundRegistered = true;
    }
    return true;
  }

  static Future<void> _initializeFirebase() async {
    try {
      if (Firebase.apps.isEmpty) {
        // Native resources select the Android flavor or registered iOS Runner.
        await Firebase.initializeApp();
      }
    } on Object {
      _initializing = null;
      rethrow;
    }
  }

  @override
  Future<bool> requestPermission() => _permissionRequest ??= _readPermission()
      .whenComplete(() => _permissionRequest = null);

  Future<bool> _readPermission() async {
    var settings = await _messaging.getNotificationSettings();
    if (settings.authorizationStatus != AuthorizationStatus.authorized &&
        settings.authorizationStatus != AuthorizationStatus.provisional &&
        _preferences.getBool(_permissionKey) != true) {
      settings = await _messaging.requestPermission();
      await _preferences.setBool(_permissionKey, true);
    }
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<String?> getToken() async {
    if (defaultTargetPlatform == TargetPlatform.iOS &&
        await _messaging.getAPNSToken() == null) {
      // APNs can arrive after permission. Resume/onTokenRefresh owns retry.
      return null;
    }
    return _messaging.getToken();
  }

  @override
  Stream<String> get tokenRefresh => _messaging.onTokenRefresh;
  @override
  Future<void> presentForeground(PushNotice notice) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    await const MethodChannel('app.nexlingo/push').invokeMethod<void>('show', {
      'id': notice.id,
      'messageId': notice.messageId,
      'title': notice.title,
      'body': notice.body,
    });
  }

  @override
  Stream<PushNotice> get foreground => FirebaseMessaging.onMessage.map(_notice);
  @override
  Stream<PushNotice> get opened =>
      FirebaseMessaging.onMessageOpenedApp.map(_notice);
  @override
  Future<PushNotice?> initialMessage() async {
    final message = await _messaging.getInitialMessage();
    return message == null ? null : _notice(message);
  }

  static PushNotice _notice(RemoteMessage message) => parsePushNotice(
    message.data,
    messageId: message.messageId,
    title: message.notification?.title,
    body: message.notification?.body,
    fallbackId: message.messageId ?? '${message.sentTime}:${message.data}',
  );
}
