import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/notifications/data/firebase_push_gateway.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('failed Firebase initialization is single-flight and retryable', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final gateway = FirebasePushGateway(preferences);
    const channel = BasicMessageChannel<Object?>(
      'dev.flutter.pigeon.firebase_core_platform_interface.'
      'FirebaseCoreHostApi.initializeCore',
      StandardMessageCodec(),
    );
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final gate = Completer<void>();
    var calls = 0;
    messenger.setMockDecodedMessageHandler(channel, (_) async {
      calls++;
      await gate.future;
      // Pigeon error envelope, no Firebase app or network connection is created.
      return <Object?>['unavailable', 'Synthetic initialization failure', null];
    });
    addTearDown(() => messenger.setMockDecodedMessageHandler(channel, null));

    final first = gateway.initialize();
    final second = FirebasePushGateway(preferences).initialize();
    final pending = expectLater(
      Future.wait([first, second]),
      throwsA(isA<Exception>()),
    );
    gate.complete();
    await pending;
    expect(calls, 1);
    await expectLater(gateway.initialize(), throwsA(isA<Exception>()));
    expect(calls, 2);
    expect(preferences.getBool('notifications.permissionRequested'), isNull);
    expect(preferences.getBool('diagnostics.collectionApproved.v1'), isNull);
  });
}
