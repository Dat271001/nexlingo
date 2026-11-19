import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/roadmap/data/roadmap_history_repository_impl.dart';
import 'package:nexlingo/features/roadmap/domain/roadmap_history.dart';
import 'package:nexlingo/features/roadmap/presentation/roadmap_history_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import '../../../app/router/navigation_capture.dart';
import '../../../helpers/fakes/fake_token_storage.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  tearDown(AppNotification.removeCurrent);

  for (final (width, scale, locale, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 1.6, 'vi', false),
    (320.0, 2.0, 'en', true),
  ]) {
    testWidgets('history list and read-only details $width/$scale/$locale', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = _HistoryRepository();
      final boundary = GlobalKey();
      await tester.pumpWidget(
        _app(
          RoadmapHistoryPage(repository: repo),
          scale: scale,
          locale: locale,
          dark: dark,
          boundary: boundary,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(locale == 'vi' ? '37,5%' : '37.5%'), findsOneWidget);
      expect(
        find.text(locale == 'vi' ? 'Hiện tại' : 'Current'),
        findsOneWidget,
      );
      expect(find.text('13/11/2026'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'history-list-$width-$scale-$locale',
      );
      await tester.pumpWidget(
        _app(
          RoadmapHistoryPage(repository: repo, version: 2),
          scale: scale,
          locale: locale,
          dark: dark,
          boundary: boundary,
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.versionRequests, [2]);
      expect(
        find.text(locale == 'vi' ? 'Chi tiết lộ trình' : 'Roadmap details'),
        findsOneWidget,
      );
      final stage = find.byKey(const ValueKey('roadmapHistoryStage-1'));
      await tester.ensureVisible(stage);
      await tester.pumpAndSettle();
      expect(stage.hitTestable(), findsOneWidget);
      await tester.tap(stage);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('4/7'),
        200,
        scrollable: find.descendant(
          of: find.byType(RoadmapHistoryPage),
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('4/7'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(ExpansionTile), findsNothing);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'history-details-$width-$scale-$locale',
      );
    });
  }

  testWidgets('history loading, empty, retry and warm failure retain data', (
    tester,
  ) async {
    final repo = _HistoryRepository();
    final first = Completer<Result<List<RoadmapVersion>>>();
    repo.listLoader = () => first.future;
    await tester.pumpWidget(_app(RoadmapHistoryPage(repository: repo)));
    await tester.pump();
    expect(find.byType(NexLingoSkeleton), findsOneWidget);
    const error = Result<List<RoadmapVersion>>.failure(
      AppFailure(
        code: AppErrorCode.networkUnavailable,
        message: 'private backend detail',
      ),
    );
    first.complete(error);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
    expect(find.textContaining('private backend'), findsNothing);
    repo.listLoader = () async => const Result.success([]);
    await tester.tap(find.byKey(const Key('roadmapHistoryRetry')));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có lịch sử lộ trình.'), findsOneWidget);
    repo.listLoader = null;
    await tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh();
    await tester.pumpAndSettle();
    expect(find.text('Lộ trình phiên bản 2'), findsOneWidget);
    final pending = Completer<Result<List<RoadmapVersion>>>();
    repo.listLoader = () => pending.future;
    final refresh = tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh();
    await tester.pump();
    expect(find.text('Lộ trình phiên bản 2'), findsOneWidget);
    expect(find.byType(NexLingoSkeleton), findsNothing);
    pending.complete(error);
    await refresh;
    await tester.pumpAndSettle();
    expect(find.text('Lộ trình phiên bản 2'), findsOneWidget);
    expect(find.byKey(const Key('roadmapHistoryRetry')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'old version response cannot replace new detail and missing metrics stay absent',
    (tester) async {
      final repo = _HistoryRepository();
      final pending = Completer<Result<HistoricalRoadmap>>();
      repo.detailLoader = (version) => version == 2
          ? pending.future
          : Future.value(Result.success(_detail(version, metadata: false)));
      await tester.pumpWidget(
        _app(RoadmapHistoryPage(repository: repo, version: 2)),
      );
      await tester.pump();
      await tester.pumpWidget(
        _app(RoadmapHistoryPage(repository: repo, version: 3)),
      );
      await tester.pumpAndSettle();
      pending.complete(Result.success(_detail(2)));
      await tester.pumpAndSettle();
      expect(find.text('Lộ trình phiên bản 3'), findsOneWidget);
      expect(find.text('Lộ trình phiên bản 2'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text('0%'), findsNothing);
      expect(find.text('0/0'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'expanded historical lessons remain lazy and retain expansion on refresh',
    (tester) async {
      final repo = _HistoryRepository()
        ..detailLoader = (v) async => Result.success(_detail(v, modules: 100));
      await tester.pumpWidget(
        _app(RoadmapHistoryPage(repository: repo, version: 2)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('roadmapHistoryStage-1')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('roadmapHistoryModule-old-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('roadmapHistoryModule-old-99')),
        findsNothing,
      );
      await tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('roadmapHistoryModule-old-0')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'historical roadmap uses stored counts and formats legacy topics as stages',
    (tester) async {
      final requests = <String>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      addTearDown(dio.close);
      final summary = {
        'version': 2,
        'current': false,
        'cefrLevel': 'A2',
        'progressPercent': 37.5,
        'completedModules': 3,
        'totalModules': 8,
      };
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            requests.add(request.path);
            final data = request.path.endsWith('/history')
                ? [summary]
                : {
                    'summary': summary,
                    'roadmap': {
                      'cefrLevel': 'A2',
                      'totalWeeks': 1,
                      'milestones': [
                        {
                          'weekNumber': 3,
                          'title': 'Tuần 3: Mua sắm',
                          'description': 'Backend description',
                          'modules': [
                            {
                              'moduleKey': 'old-vocab',
                              'type': 'VOCABULARY',
                              'title': 'Words',
                            },
                          ],
                        },
                      ],
                    },
                    'modules': [
                      {
                        'weekNumber': 3,
                        'moduleKey': 'old-vocab',
                        'doneCount': 4,
                        'totalCount': 7,
                        'status': 'IN_PROGRESS',
                      },
                    ],
                  };
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: {'success': true, 'data': data},
              ),
            );
          },
        ),
      );
      final repository = RoadmapHistoryRepositoryImpl(
        dio,
        TokenManager(FakeTokenStorage()),
      );
      final key = GlobalKey();
      final router = GoRouter(
        initialLocation: '/roadmap/history',
        routes: [
          GoRoute(
            path: '/roadmap/history',
            builder: (_, _) => RoadmapHistoryPage(repository: repository),
            routes: [
              GoRoute(
                path: ':version',
                builder: (_, state) => RoadmapHistoryPage(
                  repository: repository,
                  version: int.parse(state.pathParameters['version']!),
                ),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          theme: navigationCaptureTheme(AppTheme.light()),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => RepaintBoundary(key: key, child: child!),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Lịch sử lộ trình'), findsOneWidget);
      await captureNavigation(tester, key, 'roadmap-history-list');
      await tester.tap(find.text('Lộ trình phiên bản 2'));
      await tester.pumpAndSettle();
      expect(find.text('Chi tiết lộ trình'), findsOneWidget);
      expect(find.text('Lịch sử lộ trình'), findsNothing);
      expect(find.text('Chặng 3'), findsOneWidget);
      expect(find.text('Mua sắm'), findsOneWidget);
      expect(find.text('37,5%'), findsOneWidget);
      expect(find.text('Backend description'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('roadmapHistoryStage-3')));
      await tester.pumpAndSettle();
      expect(find.text('Backend description'), findsOneWidget);
      expect(find.text('4/7'), findsOneWidget);
      expect(requests, [
        '/api/v1/onboarding/roadmap/history',
        '/api/v1/onboarding/roadmap/history/2',
      ]);
      expect(find.byType(FilledButton), findsNothing);
      expect(tester.takeException(), isNull);
      await captureNavigation(tester, key, 'roadmap-history-stage');
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Lịch sử lộ trình'), findsOneWidget);
      expect(find.text('Lộ trình phiên bản 2'), findsOneWidget);
      expect(requests.length, 2);
    },
  );
}

const _version = RoadmapVersion(
  version: 2,
  current: false,
  cefrLevel: 'A2',
  progressPercent: 37.5,
  completedModules: 3,
  totalModules: 8,
);

HistoricalRoadmap _detail(
  int version, {
  bool metadata = true,
  int modules = 2,
}) => HistoricalRoadmap(
  summary: metadata
      ? RoadmapVersion(
          version: version,
          current: false,
          cefrLevel: 'A2',
          progressPercent: 37.5,
          completedModules: 3,
          totalModules: 8,
          generatedAt: DateTime(2026, 11, 13),
        )
      : RoadmapVersion(version: version, current: false),
  roadmap: OnboardingRoadmap(
    milestones: [
      OnboardingMilestone(
        weekNumber: 1,
        title: 'Tuần 1: Du lịch và giao tiếp trong cuộc sống hàng ngày',
        description: 'Luyện tập các tình huống giao tiếp thường gặp.',
        modules: [
          for (var i = 0; i < modules; i++)
            OnboardingRoadmapModule(
              moduleKey: 'old-$i',
              title: 'Từ vựng và giao tiếp hàng ngày $i',
              doneCount: i == 0 ? 4 : null,
              totalCount: i == 0 ? 7 : null,
            ),
        ],
      ),
    ],
  ),
);

final class _HistoryRepository implements RoadmapHistoryRepository {
  Future<Result<List<RoadmapVersion>>> Function()? listLoader;
  Future<Result<HistoricalRoadmap>> Function(int)? detailLoader;
  final versionRequests = <int>[];
  @override
  Future<Result<List<RoadmapVersion>>> versions() async => listLoader != null
      ? listLoader!()
      : Result.success([
          const RoadmapVersion(version: 3, current: true),
          RoadmapVersion(
            version: 2,
            current: false,
            cefrLevel: _version.cefrLevel,
            progressPercent: _version.progressPercent,
            completedModules: 3,
            totalModules: 8,
            generatedAt: DateTime(2026, 11, 13),
          ),
        ]);
  @override
  Future<Result<HistoricalRoadmap>> version(int version) {
    versionRequests.add(version);
    return detailLoader?.call(version) ??
        Future.value(Result.success(_detail(version)));
  }
}

Widget _app(
  Widget child, {
  double scale = 1,
  String locale = 'vi',
  bool dark = false,
  GlobalKey? boundary,
}) => MaterialApp(
  theme: navigationCaptureTheme(dark ? AppTheme.dark() : AppTheme.light()),
  locale: Locale(locale),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  builder: (context, child) => RepaintBoundary(
    key: boundary,
    child: MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale)),
      child: AppNotificationHost(child: child!),
    ),
  ),
  home: child,
);
