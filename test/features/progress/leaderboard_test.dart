import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/notifications/data/notification_target_mapper.dart';
import 'package:nexlingo/features/notifications/domain/notification_item.dart';
import 'package:nexlingo/features/notifications/presentation/notification_cubit.dart';
import 'package:nexlingo/features/notifications/presentation/notification_navigation.dart';
import 'package:nexlingo/features/progress/data/league_repository_impl.dart';
import 'package:nexlingo/features/progress/domain/league.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';
import 'package:nexlingo/features/progress/presentation/leaderboard_cubit.dart';
import 'package:nexlingo/features/progress/presentation/league_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/router/navigation_capture.dart';
import '../../helpers/fakes/fake_token_storage.dart';
import '../notifications/notification_fakes.dart';

class _Backend implements LeagueRepository, LeaderboardRepository {
  int leagues = 0, summaries = 0;
  bool disabled = false, notifications = true, publiclyVisible = true;
  final settingsPayloads = <({bool? visible, bool? notificationsEnabled})>[];
  Completer<Result<LeaderboardSummary>>? pendingSummary;
  Completer<Result<LeaderboardSettings>>? pendingSettings;
  final reads = <Completer<Result<GlobalLeaderboard>>>[];
  @override
  Future<Result<LeagueSnapshot>> current() async {
    leagues++;
    return disabled
        ? const Result.failure(
            AppFailure(
              code: AppErrorCode.server,
              message: 'off',
              cause: ProgressFailureDetails(9473),
            ),
          )
        : const Result.success(
            LeagueSnapshot(hidden: false, participating: false, standings: []),
          );
  }

  @override
  Future<Result<GlobalLeaderboard>> global({
    required String metric,
    required String period,
    String? from,
    String? to,
    int? limit,
    int? around,
  }) {
    final c = Completer<Result<GlobalLeaderboard>>();
    reads.add(c);
    return c.future;
  }

  @override
  Future<Result<LeaderboardSummary>> summary() async {
    summaries++;
    if (pendingSummary != null) return pendingSummary!.future;
    return const Result.success(LeaderboardSummary(visible: true));
  }

  @override
  Future<Result<LeaderboardSettings>> updateSettings({
    bool? visible,
    bool? notificationsEnabled,
  }) async {
    settingsPayloads.add((
      visible: visible,
      notificationsEnabled: notificationsEnabled,
    ));
    if (pendingSettings != null) return pendingSettings!.future;
    if (visible != null) publiclyVisible = visible;
    if (notificationsEnabled != null) notifications = notificationsEnabled;
    return Result.success(
      LeaderboardSettings(
        visible: publiclyVisible,
        notificationsEnabled: notifications,
      ),
    );
  }
}

void main() {
  setUpAll(loadNavigationCaptureFonts);
  testWidgets(
    'league opens the unread result once and never on the previous route',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      const item = NotificationItem(
        id: 42,
        title: 'Weekly result',
        message: 'Rank 3, 120 XP',
        read: false,
        type: 'LEAGUE_RESULT',
      );
      final repo = FakeNotificationRepository()
        ..items = [item]
        ..count = 1;
      final inbox = NotificationCubit(repo)
        ..bindAccount('u1', deferInitialCount: true);
      addTearDown(inbox.close);
      await tester.pumpWidget(
        BlocProvider.value(
          value: inbox,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        LeaguePage(repository: _Backend(), accountId: 'u1'),
                  ),
                ),
                child: const Text('Open rankings'),
              ),
            ),
          ),
        ),
      );
      expect(find.text(item.message), findsNothing);
      await tester.tap(find.text('Open rankings'));
      await tester.pumpAndSettle();
      expect(find.text(item.message), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open rankings'));
      await tester.pumpAndSettle();
      expect(find.byType(LeaguePage), findsOneWidget);
      expect(find.text(item.message), findsNothing);
    },
  );
  testWidgets(
    'settings opens during prefetch and confirms notification choice',
    (tester) async {
      final repo = _Backend()
        ..pendingSummary = Completer()
        ..pendingSettings = Completer()
        ..publiclyVisible = false;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: LeaguePage(repository: repo),
        ),
      );
      await tester.pump();
      expect(repo.summaries, 1);
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Show my ranking publicly'), findsOneWidget);
      expect(find.text('Settings'), findsNothing);
      expect(find.text('Enable / Disable'), findsNothing);
      expect(find.byType(SwitchListTile), findsNWidgets(2));
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile).first).value,
        isFalse,
      );
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile).last).value,
        isFalse,
      );
      expect(repo.summaries, 1);
      repo.pendingSummary!.complete(
        const Result.success(LeaderboardSummary(visible: false)),
      );
      await tester.pump();
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile).first).value,
        isFalse,
      );
      repo.pendingSettings!.complete(
        const Result.success(
          LeaderboardSettings(visible: false, notificationsEnabled: true),
        ),
      );
      repo.pendingSettings = null;
      await tester.pumpAndSettle();
      expect(find.byType(SwitchListTile), findsNWidgets(2));
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile).last).value,
        isTrue,
      );
      await tester.tap(find.byType(SwitchListTile).last);
      await tester.pumpAndSettle();
      expect(repo.settingsPayloads, hasLength(2));
      expect(repo.settingsPayloads.last.notificationsEnabled, isFalse);
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile).last).value,
        isFalse,
      );
      expect(repo.settingsPayloads.first, (
        visible: null,
        notificationsEnabled: null,
      ));
      expect(repo.settingsPayloads.last.visible, isNull);
      Navigator.of(tester.element(find.byType(SwitchListTile).last)).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      expect(repo.settingsPayloads, hasLength(2));
      expect(repo.leagues, 1);
      expect(repo.reads, isEmpty);
      await tester.tap(find.text('League results'));
      await tester.pumpAndSettle();
      expect(find.text('No weekly league result yet.'), findsOneWidget);
      expect(repo.leagues, 1);
    },
  );
  test(
    'settings failure retains confirmed value and blocks duplicate saves',
    () async {
      final repo = _Backend();
      final cubit = LeaderboardCubit(repo);
      addTearDown(cubit.close);
      await cubit.saveSettings();
      expect(cubit.state.notificationsEnabled, isTrue);
      repo.pendingSettings = Completer();
      final saving = cubit.saveSettings(notificationsEnabled: false);
      expect(cubit.state.settingsLoading, isTrue);
      expect(await cubit.saveSettings(notificationsEnabled: false), isFalse);
      expect(repo.settingsPayloads, hasLength(2));
      repo.pendingSettings!.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.server, message: 'Unavailable'),
        ),
      );
      expect(await saving, isFalse);
      expect(cubit.state.notificationsEnabled, isTrue);
      expect(cubit.state.settingsLoading, isFalse);
      expect(cubit.state.settingsFailure, isNotNull);
    },
  );
  testWidgets('scrolling 100 global ranks stays lazy without refetching', (
    tester,
  ) async {
    final repo = _Backend();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LeaguePage(repository: repo, initialGlobal: true),
      ),
    );
    repo.reads.single.complete(
      Result.success(
        GlobalLeaderboard(
          top: [
            for (var i = 1; i <= 100; i++)
              LeaderboardEntry(
                userId: i,
                rank: i,
                displayName: 'Learner $i',
                score: 1000 - i,
              ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final ranks = find.textContaining('Learner ');
    expect(ranks.evaluate().length, lessThan(100));
    final position = Scrollable.of(
      tester.element(find.text('Learner 1')),
    ).position;
    final samples = <int>[];
    for (var i = 1; i <= 70; i++) {
      final clock = Stopwatch()..start();
      position.jumpTo(i * 32.0);
      await tester.pump(const Duration(milliseconds: 16));
      if (i > 10) samples.add(clock.elapsedMicroseconds);
    }
    samples.sort();
    debugPrint(
      'Host widget pump (60 samples, microseconds): p50=${samples[29]}, p95=${samples[56]}',
    );
    expect(find.text('Learner 1'), findsNothing);
    expect(ranks.evaluate().length, inInclusiveRange(1, 50));
    expect(repo.reads.length, 1);
    expect(repo.leagues, 0);
    expect(tester.takeException(), isNull);
  });
  test(
    'an HTTP 404 without a business code disables the league only',
    () async {
      final calls = <String>[];
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (r, h) {
              calls.add(r.path);
              if (r.path == '/api/v1/leagues/me') {
                h.reject(
                  DioException.badResponse(
                    statusCode: 404,
                    requestOptions: r,
                    response: Response<void>(
                      requestOptions: r,
                      statusCode: 404,
                    ),
                  ),
                );
              } else {
                h.resolve(
                  Response<Map<String, dynamic>>(
                    requestOptions: r,
                    statusCode: 200,
                    data: {
                      'success': true,
                      'data': {'totalParticipants': 0},
                    },
                  ),
                );
              }
            },
          ),
        );
      final cubit = LeaderboardCubit(
        LeagueRepositoryImpl(dio, TokenManager(FakeTokenStorage())),
      );
      addTearDown(cubit.close);
      await cubit.loadLeague();
      expect(cubit.state.leagueUnavailable, isTrue);
      expect(cubit.state.leagueFailure, isNull);
      await cubit.loadLeague(force: true);
      await cubit.loadGlobal(metric: 'XP', period: 'WEEKLY');
      expect(cubit.state.global?.totalParticipants, 0);
      expect(calls, ['/api/v1/leagues/me', '/api/v1/leaderboards/global']);
    },
  );
  testWidgets(
    'global deep link renders Vietnamese rankings without fetching league',
    (tester) async {
      final repo = _Backend(), boundary = GlobalKey();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: navigationCaptureTheme(AppTheme.dark()),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => RepaintBoundary(key: boundary, child: child!),
          home: LeaguePage(repository: repo, initialGlobal: true),
        ),
      );
      expect(repo.reads.length, 1);
      expect(repo.leagues, 0);
      expect(repo.summaries, 1);
      repo.reads.single.complete(
        const Result.success(
          GlobalLeaderboard(
            totalParticipants: 80,
            me: LeaderboardMe(rank: 21, score: 115, gapToNext: 20),
            top: [
              LeaderboardEntry(
                userId: 3,
                rank: 1,
                score: 540,
                displayName: 'Minh Anh',
              ),
              LeaderboardEntry(
                userId: 9,
                rank: 2,
                score: 410,
                displayName: 'Thanh Hương',
              ),
              LeaderboardEntry(
                userId: 12,
                rank: 3,
                score: 350,
                displayName: 'Hà An',
              ),
            ],
            around: [
              LeaderboardEntry(
                userId: 7,
                rank: 21,
                score: 115,
                displayName: 'Bảo An',
                currentViewer: true,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Bảo An'), findsOneWidget);
      for (final rank in [1, 2, 3]) {
        expect(find.text('$rank'), findsOneWidget);
      }
      expect(find.text('#21'), findsOneWidget);
      expect(find.text('115 XP'), findsOneWidget);
      expect(find.textContaining('Hạng của bạn'), findsNothing);
      expect(find.text('80 người tham gia'), findsNothing);
      expect(tester.takeException(), isNull);
      await captureNavigation(tester, boundary, 'global-390-dark');
      final trigger = find.byTooltip('Khoảng thời gian: Tuần này');
      final bottom = tester.getBottomLeft(trigger).dy;
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Hôm nay')).dy, greaterThan(bottom));
      expect(repo.reads.length, 1);
      await captureNavigation(tester, boundary, 'global-period-menu-390-dark');
      await tester.tap(find.text('Hôm nay'));
      await tester.pump();
      expect(repo.reads.length, 2);
      repo.reads.last.complete(const Result.success(GlobalLeaderboard()));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Khoảng thời gian: Hôm nay'), findsOneWidget);
    },
  );
  test('Dio uses documented routes, filters and sparse PATCH', () async {
    final calls = <RequestOptions>[];
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (r, h) {
            calls.add(r);
            h.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: r,
                statusCode: 200,
                data: {'success': true, 'data': <String, dynamic>{}},
              ),
            );
          },
        ),
      );
    final repo = LeagueRepositoryImpl(dio, TokenManager(FakeTokenStorage()));
    expect((await repo.current()).isSuccess, isTrue);
    expect((await repo.summary()).isSuccess, isTrue);
    expect(
      (await repo.global(metric: 'STUDY_TIME', period: 'ALL_TIME')).isSuccess,
      isTrue,
    );
    expect((await repo.updateSettings(visible: false)).isSuccess, isTrue);
    expect(calls.map((r) => r.path), [
      '/api/v1/leagues/me',
      '/api/v1/leaderboards/me',
      '/api/v1/leaderboards/global',
      '/api/v1/users/me/leaderboard-settings',
    ]);
    expect(calls[2].queryParameters, {
      'metric': 'STUDY_TIME',
      'period': 'ALL_TIME',
    });
    expect(calls.last.method, 'PATCH');
    expect(calls.last.data, {'visible': false});
    expect((await repo.updateSettings()).isSuccess, isTrue);
    expect(calls.last.method, 'PATCH');
    expect(calls.last.data, isEmpty);
  });
  test('ties, unknown tier and Vietnamese wall time survive decoding', () {
    final global = LeagueRepositoryImpl.mapGlobal({
      'top': [
        {'rank': 2, 'userId': 7},
        {'rank': 2, 'userId': 3},
      ],
      'me': {'rank': null},
    });
    expect(global.top.map((e) => e.userId), [7, 3]);
    expect(global.top.map((e) => e.rank), [2, 2]);
    expect(global.me?.rank, isNull);
    final league = LeagueRepositoryImpl.map({
      'tier': 'NEW',
      'resetsAt': '2026-11-30T00:00:00',
      'lastResult': {'outcome': 'STAY'},
    });
    expect(league.tier, 'NEW');
    expect(league.resetsAt, DateTime.utc(2026, 11, 29, 17));
    expect(league.lastResult?.rank, isNull);
  });
  test(
    'only selected query wins; same-filter refresh failure retains data',
    () async {
      final repo = _Backend(), c = LeaderboardCubit(repo);
      addTearDown(c.close);
      Future<void> get(String metric, {bool force = false}) =>
          c.loadGlobal(metric: metric, period: 'WEEKLY', force: force);
      final first = get('XP'),
          joined = get('XP', force: true),
          second = get('STUDY_TIME');
      expect(repo.reads.length, 2);
      const latest = GlobalLeaderboard(metric: 'STUDY_TIME');
      repo.reads[1].complete(const Result.success(latest));
      await second;
      repo.reads.first.complete(
        const Result.success(GlobalLeaderboard(metric: 'XP')),
      );
      await first;
      await joined;
      expect(c.state.global, same(latest));
      final failed = get('STUDY_TIME', force: true);
      repo.reads.last.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.timeout, message: 'timeout'),
        ),
      );
      await failed;
      expect(c.state.global, same(latest));
      expect(c.state.globalFailure, isNotNull);
      final lateRead = get('XP', force: true);
      expect(await c.saveSettings(visible: false), true);
      repo.reads.last.complete(
        const Result.success(GlobalLeaderboard(metric: 'XP')),
      );
      await lateRead;
      expect(c.state.global, isNull);
      expect(c.state.summary?.visible, false);
    },
  );
  test('typed notification destinations', () {
    String? location(String route, [int? id]) => notificationLocation(
      null,
      target: parseNotificationTarget({'route': route, 'courseId': id}),
    );
    expect(location('LEADERBOARD_COURSE', 8), '/classrooms/8?view=leaderboard');
    expect(location('LEADERBOARD_COURSE'), isNull);
    expect(location('LEAGUE'), '/progress/league');
    expect(location('LEADERBOARD_GLOBAL'), '/progress/league?tab=global');
  });
  for (final disabled in [false, true]) {
    testWidgets(
      'league first, global remains lazy when disabled is ($disabled)',
      (tester) async {
        final repo = _Backend()..disabled = disabled;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: LeaguePage(repository: repo),
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(repo.leagues, 1);
        expect(repo.summaries, 1);
        expect(repo.reads, isEmpty);
        final leagueTab = find.widgetWithText(Tab, 'League');
        expect(leagueTab, findsOneWidget);
        if (disabled) {
          expect(
            find.text('The league is currently unavailable.'),
            findsOneWidget,
          );
        }
        await tester.tap(find.text('Global'));
        await tester.pump();
        expect(repo.reads.length, 1);
        repo.reads.single.complete(
          const Result.success(
            GlobalLeaderboard(
              top: [
                LeaderboardEntry(
                  userId: 55,
                  displayName: 'Visible leader',
                  rank: 1,
                  score: 21,
                ),
              ],
              me: LeaderboardMe(hidden: true),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Visible leader'), findsOneWidget);
        expect(find.text('You are hidden from leaderboards'), findsOneWidget);
        await tester.tap(leagueTab);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Global'));
        await tester.pumpAndSettle();
        expect(repo.reads.length, 1);
        expect(repo.leagues, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
