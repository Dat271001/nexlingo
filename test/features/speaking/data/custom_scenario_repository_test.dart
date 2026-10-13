import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import 'package:nexlingo/features/speaking/data/dto/custom_scenario_dtos.dart';
import 'package:nexlingo/features/speaking/data/repositories/custom_scenario_repository_impl.dart';
import 'package:nexlingo/features/speaking/domain/entities/custom_scenario.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_repository.dart';
import '../../../helpers/fakes/fake_token_storage.dart';
import '../custom_scenario_fakes.dart';

class _Adapter implements HttpClientAdapter {
  Object? data;
  int status = 200;
  final requests = <RequestOptions>[];
  Completer<void>? hold;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? body,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (hold != null) await hold!.future;
    return ResponseBody.fromString(
      jsonEncode(
        status == 200 || status == 201 ? {'success': true, 'data': data} : data,
      ),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Dio dio;
  late _Adapter adapter;
  late CustomScenarioRepositoryImpl repo;
  final scenarioJson = {
    'id': 131,
    ...scenarioDraftToJson(scenarioDraft),
    'createdAt': '2026-10-10T12:30:00',
  };
  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    adapter = _Adapter();
    dio.httpClientAdapter = adapter;
    repo = CustomScenarioRepositoryImpl(dio, TokenManager(FakeTokenStorage()));
  });
  tearDown(() => dio.close(force: true));
  test(
    'CRUD uses owned endpoints, exact schema and no mutation replay',
    () async {
      adapter.data = scenarioJson;
      adapter.status = 201;
      final created = await repo.save(scenarioDraft);
      expect(created.dataOrNull!.id, 131);
      expect(adapter.requests.single.method, 'POST');
      expect(adapter.requests.single.path, '/api/v1/me/speaking-scenarios');
      expect(adapter.requests.single.data, scenarioDraftToJson(scenarioDraft));
      expect(
        adapter.requests.single.extra[RequestExtraKeys.skipTokenRefresh],
        true,
      );
      adapter.status = 200;
      expect((await repo.detail(131)).dataOrNull!.draft, scenarioDraft);
      expect((await repo.save(scenarioDraft, id: 131)).isSuccess, true);
      expect(adapter.requests.last.method, 'PUT');
      adapter.data = null;
      expect((await repo.delete(131)).isSuccess, true);
      expect(adapter.requests.last.method, 'DELETE');
      expect(adapter.requests.last.path, '/api/v1/me/speaking-scenarios/131');
      expect(adapter.requests, hasLength(4));
    },
  );
  test('pagination reads exact page contract and rejects wrong page', () async {
    adapter.data = {
      'currentPage': 1,
      'pageSize': 20,
      'totalPages': 2,
      'totalElements': 21,
      'content': [scenarioJson],
    };
    final result = await repo.list(page: 1);
    expect(result.dataOrNull!.hasMore, false);
    expect(result.dataOrNull!.totalElements, 21);
    expect(adapter.requests.last.queryParameters, {
      'page': 1,
      'size': 20,
      'sort': 'createdAt,desc',
    });
    expect((await repo.list(page: 0)).isFailure, true);
  });
  test(
    'suggestion never creates, has 60s timeout and rejection stays rejected',
    () async {
      adapter.data = {
        'rejected': false,
        'suggestion': scenarioDraftToJson(scenarioDraft),
        'changes': [
          {'field': 'goals', 'note': 'Clearer goal'},
        ],
      };
      final result = await repo.suggest('Dinner', const ScenarioDraft());
      expect(result.dataOrNull!.suggestion, scenarioDraft);
      expect(result.dataOrNull!.changes.single.field, 'goals');
      expect(adapter.requests.single.path, endsWith('/suggest'));
      expect(
        adapter.requests.single.receiveTimeout,
        const Duration(seconds: 60),
      );
      adapter.data = {
        'rejected': true,
        'rejectReason': 'Not suitable',
        'suggestion': null,
        'changes': <Object>[],
      };
      final rejected = (await repo.suggest(
        'Dinner',
        scenarioDraft,
      )).dataOrNull!;
      expect(rejected.rejected, true);
      expect(rejected.suggestion, isNull);
      adapter.data = {'rejected': false, 'suggestion': null};
      expect((await repo.suggest('Dinner', scenarioDraft)).isFailure, true);
      expect(adapter.requests.every((r) => r.path.endsWith('/suggest')), true);
    },
  );
  for (final code in [8101, 8102, 8117, 6001, 8118, 8105]) {
    test('backend code $code is preserved without replay', () async {
      adapter.status = 403;
      adapter.data = {'code': code, 'message': 'private backend data'};
      final result = await repo.save(scenarioDraft);
      expect((result.failureOrNull!.cause as SpeakingError).code, code);
      expect(adapter.requests, hasLength(1));
    });
  }
  test(
    'usage null is unlimited, not zero; missing fields are rejected',
    () async {
      adapter.data = {
        'plan': 'PREMIUM',
        'dailyLimit': null,
        'remainingToday': null,
        'usedToday': 3,
        'customScenarioCount': 4,
        'customScenarioLimit': 20,
        'customSessionTurnLimit': 20,
      };
      final usage = (await repo.usage()).dataOrNull!;
      expect(usage.canSuggest, true);
      expect(usage.remainingToday, isNull);
      expect(usage.customScenarioLimit, 20);
      adapter.data = {'plan': 'PREMIUM'};
      expect((await repo.usage()).isFailure, true);
    },
  );
  test('invalid form never reaches backend', () async {
    expect((await repo.detail(0)).isFailure, true);
    expect((await repo.delete(-1)).isFailure, true);
    expect((await repo.list(page: -1)).isFailure, true);
    expect((await repo.save(scenarioDraft, id: 0)).isFailure, true);
    expect(
      (await repo.suggest('Dinner', ScenarioDraft(title: 'x' * 101))).isFailure,
      true,
    );
    expect((await repo.save(const ScenarioDraft())).isFailure, true);
    expect((await repo.suggest('', const ScenarioDraft())).isFailure, true);
    expect(adapter.requests, isEmpty);
    final invalid = ScenarioDraft(
      title: 'ab',
      situation: 'short',
      aiRole: 'a',
      goals: ['', 'a' * 151, 'ok', 'extra'],
      hints: ['x' * 121],
      cefrLevel: 'X',
    );
    expect(
      invalid.invalidFields.keys,
      containsAll([
        'title',
        'situation',
        'aiRole',
        'goals',
        'goals.0',
        'goals.1',
        'hints.0',
        'cefrLevel',
      ]),
    );
  });
  test('cancellation only affects its request owner', () async {
    adapter.data = scenarioJson;
    adapter.hold = Completer<void>();
    final arrived = Completer<void>();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (o, h) {
          if (!arrived.isCompleted) arrived.complete();
          h.next(o);
        },
      ),
    );
    final child = repo.scoped();
    final pending = child.detail(131);
    await arrived.future;
    child.cancel();
    adapter.hold!.complete();
    expect(isSpeakingCancellation((await pending).failureOrNull), true);
    expect((await repo.detail(131)).isSuccess, true);
  });
}
