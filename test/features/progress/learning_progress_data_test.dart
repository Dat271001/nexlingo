import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/features/adaptive_learning/data/api/adaptive_learning_api.dart';
import 'package:nexlingo/features/adaptive_learning/data/data_sources/adaptive_learning_remote_data_source.dart';
import 'package:nexlingo/features/adaptive_learning/data/repositories/adaptive_learning_repository_impl.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/progress/data/learning_progress_api.dart';
import 'package:nexlingo/features/progress/data/learning_progress_mapper.dart';
import 'package:nexlingo/features/progress/data/learning_progress_repository_impl.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';
import 'package:nexlingo/features/progress/presentation/learning_progress_cubit.dart';
import '../../helpers/fakes/fake_token_storage.dart';
import 'progress_fixtures.dart';

void main() {
  test(
    'production summary preserves exact scores, delta, streak and server milestone',
    () {
      final data = LearningProgressMapper.summary(progressSummaryJson);
      expect(data.overallMastery, 54.51);
      expect(data.streak, 2);
      expect(data.todayMinutes, 0);
      expect(data.studiedToday, false);
      expect(data.focusSkills, [
        LearnerSkillType.pronunciation,
        LearnerSkillType.vocabulary,
      ]);
      expect(data.comparedWith, DateTime(2026, 10, 13));
      expect(data.changes.first.delta, 4.56);
      expect(data.changes.last.delta, -1.68);
      expect(data.nextMilestone!.percent, 90.93);
      expect(data.nextMilestone!.current, 54.56);
    },
  );
  test(
    'history preserves nulls, dates, timezone, zero minutes and studied flag',
    () {
      final data = LearningProgressMapper.history(
        progressHistoryJson(ProgressRange.month),
        ProgressRange.month,
      );
      expect(data.days.length, 30);
      expect(data.timezone, 'Asia/Ho_Chi_Minh');
      expect(data.days.first.mastery, isNull);
      expect(data.days[data.days.length - 7].studied, true);
      expect(data.days[data.days.length - 7].minutes, 0);
      expect(data.days.last.date, DateTime(2026, 10, 19));
      expect(data.days.last.mastery, 54.51);
      expect(data.days.last.studied, false);
    },
  );
  test(
    'today minutes use the server total without inferring missing values',
    () {
      for (final (today, expected) in <(Map<String, Object?>?, int?)>[
        (null, null),
        ({'measuredMinutes': 12, 'estimatedMinutes': 8}, null),
        ({'totalMinutes': 0}, 0),
        (
          {'totalMinutes': 20, 'measuredMinutes': 12, 'estimatedMinutes': 8},
          20,
        ),
        ({'totalMinutes': -1}, null),
      ]) {
        final data = LearningProgressMapper.summary({
          ...progressSummaryJson,
          'today': today,
        });
        expect(data.todayMinutes, expected);
      }
    },
  );
  test(
    'unknown enums and optional values are safe; invalid scores are not clamped to fake results',
    () {
      final data = LearningProgressMapper.summary({
        'overallMastery': 999,
        'focusSkills': ['FUTURE'],
        'changes': {'comparedWith': null},
      });
      expect(data.overallMastery, isNull);
      expect(data.comparedWith, isNull);
      expect(data.streak, isNull);
      expect(data.focusSkills.single, LearnerSkillType.unknown);
      final milestones = LearningProgressMapper.milestones({
        'achieved': [
          {'type': 'FUTURE', 'key': 'x'},
        ],
      });
      expect(milestones.achieved.single.type, 'FUTURE');
      expect(milestones.upcoming, isEmpty);
    },
  );
  test('wrong range, malformed data and repeated dates are rejected', () {
    expect(
      () => LearningProgressMapper.history(
        progressHistoryJson(ProgressRange.week),
        ProgressRange.month,
      ),
      throwsFormatException,
    );
    final j = progressHistoryJson(ProgressRange.week);
    final days = j['days'] as List;
    days[1] = days[0];
    expect(
      () => LearningProgressMapper.history(j, ProgressRange.week),
      throwsFormatException,
    );
    expect(() => LearningProgressMapper.summary([]), throwsFormatException);
  });

  late Dio dio;
  late _Adapter adapter;
  late LearningProgressRepositoryImpl repo;
  late TokenManager tokens;
  late SwrCache cache;
  late DateTime now;
  setUp(() async {
    now = DateTime(2026, 10, 20);
    cache = SwrCache(now: () => now);
    await cache.activateAccount('learner-a');
    adapter = _Adapter();
    dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    tokens = TokenManager(FakeTokenStorage());
    repo = LearningProgressRepositoryImpl(
      LearningProgressApi(dio),
      AdaptiveLearningRepositoryImpl(
        AdaptiveLearningRemoteDataSource(AdaptiveLearningApi(dio)),
      ),
      tokens,
      cache: cache,
    );
  });
  tearDown(() => dio.close(force: true));
  test('expired snapshots are not displayed as current progress', () async {
    await repo.summary();
    now = now.add(const Duration(days: 1));
    expect(repo.cached<LearningProgressSummary>('summary'), isNull);
  });
  test(
    'cached snapshot displays immediately and a new read revalidates it',
    () async {
      await repo.summary();
      adapter.pending = Completer();
      adapter.responseOverride = {
        'success': true,
        'data': {...progressSummaryJson, 'overallMastery': 60},
      };
      final cubit = LearningProgressCubit(repo);
      final read = cubit.loadSummary();
      expect(cubit.state.summary.data!.overallMastery, 54.51);
      expect(cubit.state.summary.loading, isTrue);
      adapter.pending!.complete();
      await read;
      expect(cubit.state.summary.data!.overallMastery, 60);
      expect(adapter.requests.length, 2);
      await cubit.close();
    },
  );
  test(
    'cache survives refresh failure but cannot leak across accounts',
    () async {
      await repo.summary();
      adapter.status = 503;
      final cubit = LearningProgressCubit(repo);
      await cubit.loadSummary();
      expect(cubit.state.summary.data!.overallMastery, 54.51);
      expect(cubit.state.summary.failure, isNotNull);
      await cubit.close();
      await cache.activateAccount('learner-b');
      expect(repo.cached<LearningProgressSummary>('summary'), isNull);
      adapter.status = 200;
      adapter.pending = Completer();
      final late = repo.summary();
      await Future<void>.delayed(Duration.zero);
      await cache.clearAccount();
      adapter.pending!.complete();
      expect((await late).isFailure, isTrue);
      expect(repo.cached<LearningProgressSummary>('summary'), isNull);
    },
  );
  test(
    'cache single-flights concurrent refreshes and isolates history ranges',
    () async {
      adapter.pending = Completer();
      final first = repo.summary();
      final second = repo.summary();
      await adapter.started.future;
      expect(adapter.requests.length, 1);
      adapter.pending!.complete();
      await Future.wait([first, second]);
      await repo.history(ProgressRange.month);
      expect(
        repo.cached<LearningProgressHistory>('history-30d')!.days.length,
        30,
      );
      expect(repo.cached<LearningProgressHistory>('history-7d'), isNull);
    },
  );
  test(
    'repository uses exact GET routes and range, without studentId or duplicate study-time',
    () async {
      await repo.profile();
      await repo.summary();
      await repo.history(ProgressRange.quarter);
      await repo.milestones();
      expect(adapter.requests.map((r) => r.path), [
        '/api/v1/learner/profile',
        '/api/v1/learner/progress/summary',
        '/api/v1/learner/progress/history',
        '/api/v1/learner/milestones',
      ]);
      expect(adapter.requests.every((r) => r.method == 'GET'), true);
      expect(adapter.requests[2].queryParameters, {'range': '90d'});
    },
  );
  test(
    '5017 is a typed failure for summary and reused adaptive profile',
    () async {
      adapter.status = 409;
      adapter.responseOverride = {'code': 5017, 'message': 'placement missing'};
      for (final result in [await repo.summary(), await repo.profile()]) {
        expect(
          (result.failureOrNull!.cause as ProgressFailureDetails).code,
          5017,
        );
      }
    },
  );
  test('missing success envelope maps to parsing failure', () async {
    adapter.responseOverride = {'success': false, 'data': progressSummaryJson};
    expect((await repo.summary()).failureOrNull!.code, AppErrorCode.parsing);
  });
  test('changed session rejects a late response', () async {
    adapter.pending = Completer();
    final result = repo.summary();
    await Future<void>.delayed(Duration.zero);
    await tokens.clear();
    adapter.pending!.complete();
    expect((await result).failureOrNull!.code, AppErrorCode.unauthorized);
  });
}

final class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final started = Completer<void>();
  int status = 200;
  Map<String, dynamic>? responseOverride;
  Completer<void>? pending;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (!started.isCompleted) started.complete();
    await pending?.future;
    final Object data = switch (options.path) {
      '/api/v1/learner/profile' => progressProfileJson,
      '/api/v1/learner/progress/summary' => progressSummaryJson,
      '/api/v1/learner/progress/history' => progressHistoryJson(
        ProgressRange.values.firstWhere(
          (r) => r.apiValue == options.queryParameters['range'],
        ),
      ),
      _ => {'achieved': <Object>[], 'upcoming': <Object>[]},
    };
    return ResponseBody.fromString(
      jsonEncode(responseOverride ?? {'success': true, 'data': data}),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
