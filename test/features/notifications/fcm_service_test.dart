import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/notifications/application/fcm_service.dart';
import 'package:nexlingo/features/notifications/data/push_notice_mapper.dart';
import 'package:nexlingo/features/notifications/domain/push_gateway.dart';

import 'notification_fakes.dart';

void main() {
  late FakePushGateway gateway;
  late FakeNotificationRepository repo;
  late FcmService service;
  setUp(() {
    gateway = FakePushGateway();
    repo = FakeNotificationRepository();
    service = FcmService(gateway, repo);
  });
  tearDown(() async {
    await service.dispose();
    await gateway.close();
  });
  test('cold final report waits for login and navigates once', () async {
    final notice = parsePushNotice({
      'eventId': 'final-8',
      'route': 'FINAL_REPORT',
      'assessmentId': '8',
    }, fallbackId: 'fcm');
    gateway.initial = notice;
    final opened = <PushNotice>[];
    service.onTap = opened.add;
    await service.start();
    service.setNavigationReady(true);
    expect(opened, isEmpty);
    service.bindAccount('learner');
    service.setNavigationReady(true);
    expect(opened.single.target!.assessmentId, 8);
    gateway.taps.add(notice);
    await pumpEventQueue();
    expect(opened, hasLength(1));
  });
  test(
    'iOS drops peer chat pushes without disabling other notifications',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final chat = parsePushNotice({
        'route': 'CHAT',
        'conversationId': '41',
        'senderId': '15',
      }, fallbackId: 'peer');
      gateway.initial = chat;
      final seen = <PushNotice>[];
      service.onTap = seen.add;
      service.onForeground = seen.add;
      service.onChatForeground = seen.add;
      await service.start();
      service.bindAccount('learner');
      service.setNavigationReady(true);
      gateway.messages.add(chat);
      gateway.taps.add(chat);
      gateway.messages.add(const PushNotice(id: 'lesson'));
      await pumpEventQueue();
      expect(seen.single.id, 'lesson');
    },
  );
  test(
    'cold CHAT waits for authentication and duplicate taps navigate once',
    () async {
      final notice = parsePushNotice({
        'eventId': 'chat-1',
        'route': 'CHAT',
        'conversationId': '41',
        'senderId': '15',
      }, fallbackId: 'chat-fcm');
      gateway.initial = notice;
      final opened = <PushNotice>[];
      service.onTap = opened.add;
      await service.start();
      service.setNavigationReady(true);
      expect(opened, isEmpty);
      service.bindAccount('learner');
      service.setNavigationReady(true);
      expect(opened.single.target!.conversationId, 41);
      gateway.taps.add(notice);
      await pumpEventQueue();
      expect(opened.length, 1);
    },
  );
  test(
    'foreground chat notifies chat state and the presentation listener once',
    () async {
      var chats = 0, announcements = 0;
      service.onChatForeground = (_) => chats++;
      service.onForeground = (_) => announcements++;
      await service.start();
      service.bindAccount('learner');
      final notice = parsePushNotice({
        'route': 'CHAT',
        'conversationId': '41',
      }, fallbackId: 'chat-foreground');
      gateway.messages.add(notice);
      await pumpEventQueue();
      expect(chats, 1);
      expect(announcements, 1);
    },
  );
  for (final allowed in [true, false]) {
    test(
      'Login requests permission=$allowed without registering signed-out tokens',
      () async {
        gateway.permission = allowed;
        expect(
          await service.requestPermissionForLogin(isCurrent: () => true),
          isTrue,
        );
        expect(gateway.permissionRequests, 1);
        expect(repo.calls, isEmpty);
        service.bindAccount('a');
        await service.synchronize();
        expect(repo.calls, allowed ? ['register:a:device-1'] : isEmpty);
      },
    );
  }
  test(
    'late Firebase initialization never prompts after leaving Login',
    () async {
      gateway.pendingInitialization = Completer<bool>();
      var current = true;
      final pending = service.requestPermissionForLogin(
        isCurrent: () => current,
      );
      current = false;
      gateway.pendingInitialization!.complete(true);
      expect(await pending, isFalse);
      expect(gateway.permissionRequests, 0);
      expect(repo.calls, isEmpty);
    },
  );
  test(
    'overlapping Login permission and authentication share the request',
    () async {
      await service.start();
      gateway.pendingPermission = Completer<bool>();
      final login = service.requestPermissionForLogin(isCurrent: () => true);
      service.bindAccount('a');
      final sync = service.synchronize();
      await pumpEventQueue();
      expect(gateway.permissionRequests, 1);
      gateway.pendingPermission!.complete(true);
      await login;
      await sync;
      expect(repo.calls, ['register:a:device-1']);
    },
  );
  test('unavailable Firebase never blocks Login', () async {
    gateway.available = false;
    expect(
      await service.requestPermissionForLogin(isCurrent: () => true),
      isFalse,
    );
    expect(gateway.permissionRequests, 0);
    expect(repo.calls, isEmpty);
  });
  test(
    'next start registers the device after Firebase was unavailable',
    () async {
      gateway.available = false;
      service.bindAccount('a');
      await service.start();
      expect(repo.calls, isEmpty);
      gateway.available = true;
      await service.start();
      expect(repo.calls, ['register:a:device-1']);
      expect(gateway.initializations, 2);
    },
  );
  test(
    'failed permission request can be retried without blocking Login',
    () async {
      await service.start();
      gateway.pendingPermission = Completer<bool>();
      final requested = service.requestPermissionForLogin(
        isCurrent: () => true,
      );
      await pumpEventQueue();
      gateway.pendingPermission!.completeError(
        StateError('permission unavailable'),
      );
      expect(await requested, isFalse);
      expect(repo.calls, isEmpty);
      gateway.pendingPermission = null;
      expect(
        await service.requestPermissionForLogin(isCurrent: () => true),
        isTrue,
      );
      expect(gateway.permissionRequests, 2);
    },
  );
  testWidgets('hung registration cannot block logout beyond three seconds', (
    tester,
  ) async {
    // Construct inside the widget test's clock, including the queued Future.
    final gateway = FakePushGateway();
    final repo = FakeNotificationRepository();
    final service = FcmService(gateway, repo);
    addTearDown(gateway.close);
    addTearDown(service.dispose);
    await service.start();
    repo.pendingRegistration = Completer();
    service.bindAccount('a');
    await tester.pump();
    expect(repo.calls, ['register:a:device-1']);
    var finished = false;
    unawaited(service.beforeLogout().then((_) => finished = true));
    await tester.pump();
    expect(finished, isFalse);
    await tester.pump(const Duration(seconds: 3));
    expect(finished, isTrue);
    repo.pendingRegistration!.complete(const Result.success(null));
    await tester.pump();
    expect(repo.calls, isNot(contains('remove:a:device-1')));
    service.bindAccount('b');
    await service.synchronize();
    expect(repo.calls, contains('register:b:device-1'));
  });
  test(
    'logout removes previous-process token even when permission is denied',
    () async {
      gateway.permission = false;
      service.bindAccount('a');
      await service.start();
      expect(repo.calls, isEmpty);
      await service.beforeLogout();
      expect(repo.calls, ['remove:a:device-1']);
    },
  );

  test(
    'registers after authentication/restoration, deduplicates listeners and token',
    () async {
      await service.start();
      await service.start();
      expect(repo.calls, isEmpty);
      service.bindAccount('a');
      await service.synchronize();
      await service.synchronize();
      expect(repo.calls, ['register:a:device-1']);
      expect(gateway.initializations, 1);
      var messages = 0;
      service.onForeground = (_) => messages++;
      gateway.messages.add(const PushNotice(id: 'one'));
      gateway.messages.add(const PushNotice(id: 'one'));
      expect(messages, 1);
    },
  );
  test('token refresh registers new once then removes old token', () async {
    service.bindAccount('a');
    await service.start();
    gateway.token = 'device-2';
    gateway.tokens.add('device-2');
    gateway.tokens.add('device-2');
    await service.synchronize();
    expect(repo.calls, [
      'register:a:device-1',
      'register:a:device-2',
      'remove:a:device-1',
    ]);
  });
  test(
    'logout waits for issued registration then removes token before returning',
    () async {
      service.bindAccount('a');
      await service.start();
      await service.beforeLogout();
      expect(repo.calls.last, 'remove:a:device-1');
      gateway.tokens.add('late');
      await service.synchronize();
      expect(repo.calls, isNot(contains('register:a:late')));
    },
  );
  test('logout during registration cleans attempted token', () async {
    repo.pendingRegistration = Completer();
    service.bindAccount('a');
    final starting = service.start();
    // Wait for the observed repository call, not a time-based delay.
    await pumpEventQueue();
    expect(repo.calls, ['register:a:device-1']);
    final logout = service.beforeLogout();
    repo.pendingRegistration!.complete(const Result.success(null));
    await starting;
    await logout;
    expect(repo.calls.last, 'remove:a:device-1');
  });
  test(
    'logout includes current SDK token when its refresh event was missed',
    () async {
      service.bindAccount('a');
      await service.start();
      gateway.token = 'device-2';
      await service.beforeLogout();
      expect(repo.calls, [
        'register:a:device-1',
        'remove:a:device-1',
        'remove:a:device-2',
      ]);
      await service.beforeLogout();
      expect(repo.calls.where((c) => c.startsWith('remove:')), hasLength(2));
    },
  );
  test('SDK token failure still removes the registered device token', () async {
    service.bindAccount('a');
    await service.start();
    gateway.pendingToken = Completer<String?>();
    final logout = service.beforeLogout();
    gateway.pendingToken!.completeError(StateError('FCM unavailable'));
    await logout;
    expect(repo.calls.last, 'remove:a:device-1');
  });
  test(
    'logout before push startup removes previous-process token without permission prompt',
    () async {
      service.bindAccount('a');
      await service.beforeLogout();
      expect(repo.calls, ['remove:a:device-1']);
      expect(gateway.permissionRequests, 0);
    },
  );
  test('late SDK read cannot remove the replacement account token', () async {
    service.bindAccount('a');
    await service.start();
    gateway.pendingToken = Completer<String?>();
    final logout = service.beforeLogout();
    service.bindAccount('b');
    gateway.pendingToken!.complete('device-1');
    await logout;
    await service.synchronize();
    expect(repo.calls.where((c) => c.startsWith('remove:')), isEmpty);
    expect(repo.calls.last, 'register:b:device-1');
  });
  test(
    'permission denial/null token do not register; resume retries failure',
    () async {
      gateway.permission = false;
      service.bindAccount('a');
      await service.start();
      expect(repo.calls, isEmpty);
      gateway.permission = true;
      gateway.token = null;
      await service.synchronize();
      expect(repo.calls, isEmpty);
      gateway.token = 'device-1';
      repo.failRegister = true;
      await service.synchronize();
      repo.failRegister = false;
      await service.synchronize();
      expect(repo.calls, ['register:a:device-1', 'register:a:device-1']);
    },
  );
  test('late token result never registers under old user', () async {
    await service.start();
    gateway.pendingToken = Completer();
    service.bindAccount('a');
    final sync = service.synchronize();
    service.bindAccount('b');
    gateway.pendingToken!.complete('device-1');
    await sync;
    await service.synchronize();
    expect(repo.calls, ['register:b:device-1']);
  });
  test(
    'cold tap waits for authentication/router, is inbox-only and deduplicated',
    () async {
      gateway.initial = const PushNotice(id: 'cold', refUrl: '/roadmap');
      final taps = <PushNotice>[];
      service.onTap = taps.add;
      await service.start();
      expect(taps, isEmpty);
      service.bindAccount('a');
      expect(taps, isEmpty);
      service.setNavigationReady(true);
      expect(taps.single.refUrl, isNull);
      gateway.taps.add(gateway.initial!);
      expect(taps.length, 1);
      gateway.taps.add(const PushNotice(id: 'warm', refUrl: '/roadmap'));
      expect(taps.last.refUrl, '/roadmap');
    },
  );
  test(
    'authenticated cold and warm taps deduplicate by backend eventId',
    () async {
      final data = {
        'eventId': '812',
        'target': '{"route":"ASSIGNMENT","courseId":10,"assignmentId":3}',
      };
      gateway.initial = parsePushNotice(data, fallbackId: 'cold-transport');
      final taps = <PushNotice>[];
      var foreground = 0;
      service.onTap = taps.add;
      service.onForeground = (_) => foreground++;
      service.bindAccount('a');
      await service.start();
      expect(taps, isEmpty);
      service.setNavigationReady(true);
      expect(taps.single.target!.assignmentId, 3);
      gateway.taps.add(parsePushNotice(data, fallbackId: 'warm-transport'));
      expect(taps, hasLength(1));
      gateway.messages.add(parsePushNotice(data, fallbackId: 'first-delivery'));
      gateway.messages.add(parsePushNotice(data, fallbackId: 'retry-delivery'));
      expect(foreground, 1);
    },
  );
  test(
    'pending old-account taps are cleared on logout/account change',
    () async {
      service.bindAccount('a');
      await service.start();
      var taps = 0;
      service.onTap = (_) => taps++;
      gateway.taps.add(const PushNotice(id: 'old'));
      service.bindAccount('b');
      service.setNavigationReady(true);
      expect(taps, 0);
    },
  );
}
