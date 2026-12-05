import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/session_snapshot.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/network/interceptors/auth_interceptor.dart';
import 'package:nexlingo/features/notifications/application/fcm_service.dart';
import 'package:nexlingo/features/notifications/data/notification_repository_impl.dart';

import '../../helpers/fakes/fake_token_storage.dart';
import 'notification_fakes.dart';

final class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  Object? data = 'OK';
  bool success = true;
  int status = 200;
  Completer<void>? wait;
  final started = Completer<void>();
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (!started.isCompleted) started.complete();
    await wait?.future;
    return ResponseBody.fromString(
      jsonEncode({'success': success, 'data': data}),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

TokenPair _pair(String account) => TokenPair(
  accessToken: 'access-$account',
  refreshToken: 'refresh-$account',
  snapshot: SessionSnapshot(
    userId: account,
    fullName: 'Test',
    email: 'test@example.com',
    updatedAt: DateTime(2026),
  ),
);

void main() {
  late TokenManager tokens;
  late Dio dio;
  late _Adapter adapter;
  late NotificationRepositoryImpl repo;
  late SessionExpirationNotifier notifier;
  setUp(() async {
    tokens = TokenManager(FakeTokenStorage());
    await tokens.establishSession(_pair('a'));
    adapter = _Adapter();
    dio = Dio(BaseOptions(baseUrl: 'https://test.invalid'))
      ..httpClientAdapter = adapter
      ..interceptors.add(AuthInterceptor(tokens));
    notifier = SessionExpirationNotifier();
    repo = NotificationRepositoryImpl(
      dio,
      tokens,
      TokenRefreshCoordinator(
        tokenManager: tokens,
        sessionExpirationNotifier: notifier,
        refresh: (_) async => _pair('a'),
      ),
    );
  });
  tearDown(() {
    dio.close();
    notifier.dispose();
  });

  test(
    'POST token JSON and DELETE query use authenticated existing Dio',
    () async {
      expect((await repo.registerToken('a', 'fcm-token')).isSuccess, isTrue);
      expect((await repo.removeToken('a', 'fcm-token')).isSuccess, isTrue);
      final register = adapter.requests.first, remove = adapter.requests.last;
      expect(register.method, 'POST');
      expect(register.path, '/api/v1/notifications/token');
      expect(register.data, {'token': 'fcm-token', 'deviceType': 'ANDROID'});
      expect(register.headers['authorization'], 'Bearer access-a');
      expect(remove.method, 'DELETE');
      expect(remove.queryParameters, {'token': 'fcm-token'});
      expect(remove.data, isNull);
    },
  );
  test('iOS token uses the existing contract with IOS device type', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    expect((await repo.registerToken('a', 'ios-token')).isSuccess, isTrue);
    expect(adapter.requests.single.data, {
      'token': 'ios-token',
      'deviceType': 'IOS',
    });
    expect(adapter.requests.single.headers['authorization'], 'Bearer access-a');
  });

  test('Spring page and optional malformed fields map safely', () async {
    adapter.data = {
      'currentPage': 1,
      'totalPages': 3,
      'pageSize': 20,
      'totalElements': 43,
      'content': [
        {
          'id': 99,
          'title': 'Hello',
          'message': 'Message',
          'read': false,
          'createdAt': '2026-10-08T12:00:00Z',
          'type': 'NEW_TYPE',
          'refUrl': '/roadmap',
        },
        {
          'id': 100,
          'createdAt': 1,
          'type': <Object?>[],
          'refUrl': <String, Object?>{},
          'read': true,
        },
      ],
    };
    final result = await repo.load('a', page: 1);
    final page = result.dataOrNull!;
    expect(adapter.requests.single.queryParameters, {
      'page': 1,
      'size': 20,
      'sort': 'createdAt,desc',
    });
    expect(page.currentPage, 1);
    expect(page.hasMore, isTrue);
    expect(page.items.first.id, 99);
    expect(page.items.first.createdAt, DateTime.utc(2026, 10, 8, 12));
    expect(page.items.last.type, isNull);
    expect(page.items.last.refUrl, isNull);
  });
  test('numeric unread count is parsed directly, not from an object', () async {
    adapter.data = 123;
    expect((await repo.unreadCount('a')).dataOrNull, 123);
    expect(adapter.requests.single.path, '/api/v1/notifications/unread-count');
    adapter.data = {'count': 123};
    expect((await repo.unreadCount('a')).isFailure, isTrue);
  });
  test(
    'target is authoritative and offset-free dates use Vietnam time',
    () async {
      adapter.data = {
        'currentPage': 0,
        'totalPages': 1,
        'content': [
          {
            'id': 31,
            'read': false,
            'createdAt': '2026-10-24T09:00:00',
            'refUrl': '/roadmap',
            'target': {
              'route': 'ASSIGNMENT',
              'courseId': 10,
              'assignmentId': 3,
            },
          },
          {'id': 32, 'refUrl': '/roadmap', 'target': null},
        ],
      };
      final items = (await repo.load('a')).dataOrNull!.items;
      expect(items.first.createdAt, DateTime.utc(2026, 10, 24, 2));
      expect(items.first.target!.courseId, 10);
      expect(items.first.target!.assignmentId, 3);
      expect(items.every((item) => item.refUrl == null), isTrue);
      expect(items.last.target, isNull);
    },
  );
  test(
    'PATCH one/all read parse string envelopes and reject success false',
    () async {
      expect((await repo.markRead('a', 99)).isSuccess, isTrue);
      expect((await repo.markAllRead('a')).isSuccess, isTrue);
      expect(adapter.requests.map((r) => (r.method, r.path)), [
        ('PATCH', '/api/v1/notifications/99/read'),
        ('PATCH', '/api/v1/notifications/read-all'),
      ]);
      adapter.success = false;
      expect((await repo.markAllRead('a')).isFailure, isTrue);
    },
  );
  test(
    'wrong account never sends; late response after replacement is discarded',
    () async {
      expect((await repo.registerToken('b', 'token')).isFailure, isTrue);
      expect(adapter.requests, isEmpty);
      adapter.wait = Completer();
      final pending = repo.load('a');
      await adapter.started.future;
      await tokens.establishSession(_pair('b'));
      adapter.wait!.complete();
      expect((await pending).isFailure, isTrue);
      expect(
        adapter.requests.single.headers['authorization'],
        'Bearer access-a',
      );
    },
  );
  test('401 token cleanup is not retried under another account', () async {
    adapter.status = 401;
    expect((await repo.removeToken('a', 'token')).isFailure, isTrue);
    expect(adapter.requests.length, 1);
  });
  test(
    'logout service sends DELETE for this device with the current account bearer',
    () async {
      final gateway = FakePushGateway();
      final service = FcmService(gateway, repo);
      addTearDown(gateway.close);
      addTearDown(service.dispose);
      service.bindAccount('a');
      await service.start();
      await service.beforeLogout();
      final request = adapter.requests.last;
      expect(request.method, 'DELETE');
      expect(request.path, '/api/v1/notifications/token');
      expect(request.queryParameters, {'token': 'device-1'});
      expect(request.headers['authorization'], 'Bearer access-a');
      expect(tokens.accessToken, 'access-a');
      expect(adapter.requests.where((r) => r.method == 'DELETE'), hasLength(1));
    },
  );
}
