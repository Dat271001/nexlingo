import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/notifications/application/fcm_service.dart';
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
    repo.pendingRegistration = Completer();
    service.bindAccount('a');
    unawaited(service.start());
    await tester.pump();
    var finished = false;
    unawaited(service.beforeLogout().then((_) => finished = true));
    await tester.pump();
    expect(finished, isFalse);
    await tester.pump(const Duration(seconds: 3));
    expect(finished, isTrue);
    service.bindAccount('b');
    repo.pendingRegistration!.complete(const Result.success(null));
    await tester.pump();
    expect(repo.calls, isNot(contains('remove:a:device-1')));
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
      service.onForeground = () => messages++;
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
