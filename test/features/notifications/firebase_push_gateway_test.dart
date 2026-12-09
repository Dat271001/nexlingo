import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/features/notifications/data/firebase_push_gateway.dart';
import 'package:nexlingo/features/notifications/data/push_notice_mapper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Messaging extends Mock implements FirebaseMessaging {}

class _Settings extends Mock implements NotificationSettings {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    test(
      'foreground system notification is posted by exactly one platform path: $platform',
      () async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        SharedPreferences.setMockInitialValues({});
        const channel = MethodChannel('app.nexlingo/push');
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        final calls = <MethodCall>[];
        messenger.setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
        final gateway = FirebasePushGateway(
          await SharedPreferences.getInstance(),
        );
        final notice = parsePushNotice(
          {'eventId': '12'},
          fallbackId: 'fallback',
          messageId: 'fcm-id',
          title: 'Schedule',
          body: 'Check your calendar.',
        );
        await gateway.presentForeground(notice);
        if (platform == TargetPlatform.android) {
          expect(calls.single.method, 'show');
          expect(calls.single.arguments, {
            'id': 'event:12',
            'messageId': 'fcm-id',
            'title': 'Schedule',
            'body': 'Check your calendar.',
          });
        } else {
          expect(calls, isEmpty);
        }
      },
    );
  }

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    test(
      'failed Firebase initialization is single-flight and retryable $platform',
      () async {
        debugDefaultTargetPlatformOverride = platform;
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
          return <Object?>[
            'unavailable',
            'Synthetic initialization failure',
            null,
          ];
        });
        addTearDown(
          () => messenger.setMockDecodedMessageHandler(channel, null),
        );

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
        expect(
          preferences.getBool('notifications.permissionRequested'),
          isNull,
        );
        expect(
          preferences.getBool('diagnostics.collectionApproved.v1'),
          isNull,
        );
      },
    );
  }

  test('unsupported platform never initializes Firebase', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    SharedPreferences.setMockInitialValues({});
    final gateway = FirebasePushGateway(await SharedPreferences.getInstance());
    expect(await gateway.initialize(), isFalse);
  });

  test(
    'iOS waits for APNs without polling then obtains FCM on next sync',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      SharedPreferences.setMockInitialValues({});
      final sdk = _Messaging();
      when(() => sdk.getAPNSToken()).thenAnswer((_) async => null);
      when(() => sdk.getToken()).thenAnswer((_) async => 'ios-fcm');
      final gateway = FirebasePushGateway(
        await SharedPreferences.getInstance(),
        messaging: sdk,
      );
      expect(await gateway.getToken(), isNull);
      verifyNever(() => sdk.getToken());
      verify(() => sdk.getAPNSToken()).called(1);
      when(() => sdk.getAPNSToken()).thenAnswer((_) async => 'apns-token');
      expect(await gateway.getToken(), 'ios-fcm');
      verify(() => sdk.getToken()).called(1);
      when(() => sdk.getAPNSToken()).thenThrow(StateError('APNs unavailable'));
      await expectLater(gateway.getToken(), throwsStateError);
      verifyNever(() => sdk.getToken());
    },
  );

  test('Android obtains FCM without requesting an APNs token', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    SharedPreferences.setMockInitialValues({});
    final sdk = _Messaging();
    when(() => sdk.getToken()).thenAnswer((_) async => 'android-fcm');
    final gateway = FirebasePushGateway(
      await SharedPreferences.getInstance(),
      messaging: sdk,
    );
    expect(await gateway.getToken(), 'android-fcm');
    verifyNever(() => sdk.getAPNSToken());
  });

  test('provisional iOS permission is usable without another prompt', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    SharedPreferences.setMockInitialValues({});
    final sdk = _Messaging();
    final settings = _Settings();
    when(
      () => settings.authorizationStatus,
    ).thenReturn(AuthorizationStatus.provisional);
    when(() => sdk.getNotificationSettings()).thenAnswer((_) async => settings);
    final gateway = FirebasePushGateway(
      await SharedPreferences.getInstance(),
      messaging: sdk,
    );
    expect(await gateway.requestPermission(), isTrue);
    verifyNever(() => sdk.requestPermission());
  });
}
