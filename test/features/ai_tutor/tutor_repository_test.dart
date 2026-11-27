import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/features/ai_tutor/data/tutor_repository_impl.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';
import '../../helpers/fakes/fake_token_storage.dart';

void main() {
  late _Adapter adapter;
  late TutorRepositoryImpl repo;
  setUp(() {
    adapter = _Adapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://backend.test'))
      ..httpClientAdapter = adapter;
    addTearDown(dio.close);
    final tokens = TokenManager(FakeTokenStorage()),
        notifier = SessionExpirationNotifier();
    addTearDown(notifier.dispose);
    repo = TutorRepositoryImpl(
      dio,
      tokens,
      TokenRefreshCoordinator(
        tokenManager: tokens,
        sessionExpirationNotifier: notifier,
        refresh: (_) async =>
            const TokenPair(accessToken: 'new', refreshToken: 'new-refresh'),
      ),
    );
  });
  test(
    'create accepts 201, sends material ID only and protects payload',
    () async {
      adapter.status = 201;
      adapter.data = {
        'id': 3,
        'title': null,
        'document': null,
        'attachments': <Object?>[],
      };
      final response = await repo.create(materialId: 41);
      expect(response.dataOrNull!.id, 3);
      expect(adapter.requests.single.path, '/api/v1/tutor/conversations');
      expect(adapter.requests.single.data, {'materialId': 41});
      expect(adapter.requests.single.extra['privatePayload'], isTrue);
      expect(adapter.requests.single.headers['idempotency-key'], isNull);
    },
  );
  test('send accepts 202; UUID preserved as body and replay key', () async {
    adapter.status = 202;
    adapter.data = {
      'userMessageId': 10,
      'assistantMessageId': 11,
      'status': 'COMPLETED',
    };
    const request = TutorSendRequest(
      clientMessageId: 'abcdefgh',
      content: 'Question',
    );
    final result = await repo.send(3, request);
    await repo.send(3, request);
    expect(result.dataOrNull!.status, TutorMessageStatus.completed);
    expect(
      adapter.requests.map((r) => r.data),
      everyElement({
        'clientMessageId': 'abcdefgh',
        'content': 'Question',
        'mode': 'ASK',
      }),
    );
    expect(adapter.requests.first.headers['idempotency-key'], 'abcdefgh');
  });
  test('only config re-enables disabled availability across scopes', () async {
    final scope = repo.createScope();
    adapter.status = 503;
    adapter.code = 9512;
    await scope.conversations();
    expect(repo.unavailable, isTrue);
    adapter.status = 200;
    adapter.code = null;
    adapter.data = {'content': <Object?>[], 'currentPage': 0, 'totalPages': 0};
    expect((await scope.conversations()).isSuccess, isTrue);
    expect(repo.unavailable, isTrue);
    adapter.data = tutorConfigJson;
    expect((await scope.config()).isSuccess, isTrue);
    expect(repo.unavailable, isFalse);
  });
  test(
    'exact history cursor, server order, no unsupported message endpoint',
    () async {
      adapter.data = [
        {
          'id': 2,
          'conversationId': 3,
          'role': 'USER',
          'status': 'COMPLETED',
          'content': 'Q',
        },
      ];
      expect((await repo.messages(3, beforeId: 9)).dataOrNull!.single.id, 2);
      expect(adapter.requests.single.queryParameters, {
        'size': 30,
        'beforeId': 9,
      });
      expect(
        adapter.requests.single.path,
        '/api/v1/tutor/conversations/3/messages',
      );
      adapter.data = [
        {'id': 2, 'conversationId': 7},
      ];
      expect((await repo.messages(3)).isFailure, isTrue);
    },
  );
  for (var code = 9500; code <= 9515; code++) {
    test(
      'business error $code is typed and never exposes server text',
      () async {
        adapter.status = 503;
        adapter.code = code;
        final result = await repo.conversation(3);
        expect(TutorIssue.from(result.failureOrNull), code);
        expect(result.failureOrNull!.message, isNot(contains('secret')));
      },
    );
  }
  test(
    'plain 503 does not disable Tutor and malformed envelope fails',
    () async {
      adapter.status = 503;
      expect(
        TutorIssue.from((await repo.conversation(3)).failureOrNull),
        isNull,
      );
      adapter.status = 200;
      adapter.success = false;
      expect((await repo.conversation(3)).isFailure, isTrue);
    },
  );
  test('empty and oversized question never call network', () async {
    adapter.data = tutorConfigJson;
    await repo.config();
    adapter.requests.clear();
    await repo.send(
      3,
      const TutorSendRequest(clientMessageId: 'abcdefgh', content: '   '),
    );
    await repo.send(
      3,
      TutorSendRequest(clientMessageId: 'abcdefgh', content: 'a' * 1001),
    );
    expect(adapter.requests, isEmpty);
  });
  test(
    'multipart file stream is bounded, correct field, no upload replay key',
    () async {
      adapter.data = tutorConfigJson;
      await repo.config();
      adapter.requests.clear();
      adapter.status = 202;
      adapter.data = {
        'id': 70,
        'conversationId': 3,
        'title': 'notes.txt',
        'status': 'PENDING',
      };
      var opened = false;
      final file = TutorFile(
        name: 'notes.txt',
        size: 4,
        openRead: () {
          opened = true;
          return Stream.value([65, 66, 67, 68]);
        },
      );
      final result = await repo.upload(3, file, onProgress: (_) {});
      expect(result.dataOrNull!.id, 70);
      expect(
        adapter.requests.single.path,
        '/api/v1/tutor/conversations/3/attachments',
      );
      final form = adapter.requests.single.data as FormData;
      expect(form.files.single.key, 'file');
      expect(form.files.single.value.length, 4);
      expect(adapter.requests.single.headers['idempotency-key'], isNull);
      expect(opened, isTrue);
    },
  );
  test(
    'remaining endpoints use cancel POST, delete DELETE, document GET',
    () async {
      adapter.data = null;
      await repo.cancel(11);
      await repo.delete(3);
      adapter.data = {'id': 70, 'title': 'notes', 'status': 'READY'};
      await repo.document(70);
      expect(adapter.requests.map((r) => '${r.method} ${r.path}'), [
        'POST /api/v1/tutor/messages/11/cancel',
        'DELETE /api/v1/tutor/conversations/3',
        'GET /api/v1/tutor/documents/70',
      ]);
    },
  );
  test('config, usage and single-message recovery use V2 endpoints', () async {
    adapter.data = {
      ...tutorConfigJson,
      'dailyLimit': null,
      'maxMessageChars': 240,
    };
    final config = (await repo.config()).dataOrNull!;
    expect(config.maxMessageChars, 240);
    expect(config.dailyLimit, isNull);
    adapter.data = {
      'features': [
        {'feature': 'TUTOR_DAILY', 'limit': 6, 'used': 2, 'remaining': 4},
      ],
    };
    expect((await repo.usage()).dataOrNull!.remaining, 4);
    adapter.data = {
      'id': 11,
      'conversationId': 3,
      'role': 'ASSISTANT',
      'status': 'COMPLETED',
      'content': 'Recovered',
    };
    expect((await repo.message(11)).dataOrNull!.content, 'Recovered');
    expect((await repo.message(12)).isFailure, isTrue);
    expect(adapter.requests.take(3).map((r) => r.path), [
      '/api/v1/tutor/config',
      '/api/v1/me/ai-usage',
      '/api/v1/tutor/messages/11',
    ]);
  });
  test('limit metadata supports upgrade, reset and unlimited', () async {
    adapter.status = 403;
    adapter.code = 9513;
    adapter.data = {
      'limitType': 'TUTOR_DAILY',
      'currentPlan': 'BASIC',
      'limit': 7,
      'used': 7,
      'resetAt': '2026-11-28T00:00:00',
      'upgradeTo': 'PREMIUM',
    };
    final issue = TutorIssue.details(
      (await repo.conversation(3)).failureOrNull,
    )!;
    expect(issue.isLimit, isTrue);
    expect(issue.isRateLimit, isFalse);
    expect(issue.upgradeTo, 'PREMIUM');
    expect(issue.limit, 7);
    expect(issue.resetAt, DateTime(2026, 11, 28));
  });
  test(
    'disabled config blocks sends and auth errors remain auth errors',
    () async {
      adapter.data = {...tutorConfigJson, 'enabled': false};
      await repo.config();
      adapter.requests.clear();
      expect(
        TutorIssue.from(
          (await repo.send(
            3,
            const TutorSendRequest(clientMessageId: 'abcdefgh', content: 'Q'),
          )).failureOrNull,
        ),
        9512,
      );
      expect(adapter.requests, isEmpty);
      adapter.status = 401;
      adapter.code = 1001;
      final result = await repo.conversation(3);
      expect(result.failureOrNull!.code.name, 'unauthorized');
      expect(TutorIssue.from(result.failureOrNull), isNull);
    },
  );
  test(
    'rate metadata prefers JSON then header without upgrade inference',
    () async {
      adapter.status = 429;
      adapter.code = 9514;
      adapter.data = {'retryAfterSeconds': 7};
      adapter.retryAfter = '12';
      final first = TutorIssue.details(
        (await repo.conversation(3)).failureOrNull,
      )!;
      expect(first.retryAfterSeconds, 7);
      expect(first.isRateLimit, isTrue);
      expect(first.upgradeTo, isNull);
      adapter.data = null;
      expect(
        TutorIssue.details(
          (await repo.conversation(3)).failureOrNull,
        )!.retryAfterSeconds,
        12,
      );
      adapter.status = 200;
      adapter.success = false;
      expect(TutorIssue.from((await repo.conversation(3)).failureOrNull), 9514);
    },
  );
}

const tutorConfigJson = {
  'enabled': true,
  'maxMessageChars': 1000,
  'dailyLimit': 10,
  'attachment': {
    'fileTypes': ['PDF', 'TXT', 'DOCX', 'PPTX', 'XLSX'],
    'maxBytes': 10485760,
    'maxPerConversation': 3,
    'retentionDays': 7,
  },
};

class _Adapter implements HttpClientAdapter {
  int status = 200;
  int? code;
  bool success = true;
  Object? data;
  String? retryAfter;
  final requests = <RequestOptions>[];
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (stream != null) await stream.drain<void>();
    return ResponseBody.fromString(
      jsonEncode({
        'success': success,
        'data': data,
        'code': code,
        'message': 'secret provider error',
      }),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        if (retryAfter != null) 'retry-after': [retryAfter!],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
