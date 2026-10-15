import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/adaptive_learning/data/adaptive_mapper.dart';
import 'package:nexlingo/features/adaptive_learning/data/dto/adaptive_dtos.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/bloc/today_plan_cubit.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/pages/today_plan_page.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/widgets/today_plan_cards.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/widgets/today_plan_home_card.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../helpers/notification_test_support.dart';
import 'adaptive_fixtures.dart';

void main() {
  setUpNotificationTests();
  testWidgets(
    'Home first-load failure keeps the card and retry recovers once',
    (tester) async {
      final pending = Completer<Result<TodayPlan>>();
      final repo = AdaptiveFakeRepository()..onLoad = () => pending.future;
      await pumpPlan(tester, repo, home: true);
      final card = find.byKey(const Key('homeHeroSurface'));
      final action = find.byKey(const Key('homePlanAction'));
      expect(card, findsOneWidget);
      expect(tester.widget<FilledButton>(action).onPressed, isNull);
      expect(find.byKey(const Key('homePlanProgressLoading')), findsOneWidget);
      pending.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.networkUnavailable, message: 'fixture'),
        ),
      );
      await tester.pumpAndSettle();
      expect(card, findsOneWidget);
      expect(find.byKey(const Key('homePlanProgressLoading')), findsNothing);
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      expect(
        find.descendant(of: action, matching: find.text('Thử lại')),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(action).onPressed, isNotNull);
      repo.onLoad = null;
      await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
      await tester.pumpAndSettle();
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(repo.calls, 2);
      expect(find.byKey(const Key('homePlanProgress')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Home refresh retains card values until replacement arrives', (
    tester,
  ) async {
    final repo = AdaptiveFakeRepository();
    final (_, cubit) = await pumpPlan(tester, repo, home: true);
    final card = find.byKey(const Key('homeHeroSurface'));
    final rect = tester.getRect(card);
    final minutes = tester
        .widget<Text>(find.byKey(const Key('homePlanMinutes')))
        .data;
    final pending = Completer<Result<TodayPlan>>();
    repo.onLoad = () => pending.future;
    final refresh = cubit.refresh();
    await tester.pump();
    expect(tester.getRect(card), rect);
    expect(
      tester.widget<Text>(find.byKey(const Key('homePlanMinutes'))).data,
      minutes,
    );
    expect(find.byKey(const Key('homePlanProgressLoading')), findsNothing);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('homePlanAction')))
          .onPressed,
      isNotNull,
    );
    pending.complete(Result.success(fixturePlan(completed: true)));
    await refresh;
    await tester.pumpAndSettle();
    expect(find.text('Hoàn thành kế hoạch hôm nay'), findsOneWidget);
    expect(repo.calls, 2);
    expect(tester.takeException(), isNull);
  });
  setUpAll(() async {
    if (!const bool.fromEnvironment('PLAN_CAPTURE')) return;
    final config =
        jsonDecode(File('.dart_tool/package_config.json').readAsStringSync())
            as Map<String, dynamic>;
    final root = Uri.parse(
      (config['packages'] as List).cast<Map<String, dynamic>>().firstWhere(
            (p) => p['name'] == 'flutter',
          )['rootUri']
          as String,
    );
    final fonts = root
        .replace(path: '${root.path}/')
        .resolve('../../bin/cache/artifacts/material_fonts/');
    for (final (family, name) in [
      ('Roboto', 'Roboto-Regular.ttf'),
      ('MaterialIcons', 'MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(
            File.fromUri(
              fonts.resolve(name),
            ).readAsBytes().then(ByteData.sublistView),
          ))
          .load();
    }
  });
  for (final width in [360.0, 375.0, 390.0, 412.0, 430.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('Today Plan $width/$scale long titles and backend values fit', (
        tester,
      ) async {
        final repo = AdaptiveFakeRepository()
          ..result = Result.success(
            fixturePlan(
              activities: [
                activityJson(status: 'TODO')
                  ..['title'] =
                      'Luyện phát âm trong những tình huống giao tiếp thường ngày với nội dung dài cần hiển thị đầy đủ',
                activityJson()..['recommendationId'] = 'progress',
                activityJson(status: 'COMPLETED')
                  ..['recommendationId'] = 'done',
              ],
            ),
          );
        final boundary = GlobalKey();
        await pumpPlan(
          tester,
          repo,
          size: Size(width, 900),
          scale: scale,
          boundary: boundary,
        );
        expect(find.text('28% hoàn thành'), findsOneWidget);
        expect(find.text('5 phút đã hoàn thành'), findsOneWidget);
        expect(find.text('Kế hoạch khoảng 18 phút'), findsOneWidget);
        expect(find.textContaining('2 / 3'), findsNothing);
        expect(find.textContaining('XP'), findsNothing);
        expect(find.byKey(const ValueKey('ipa-17')), findsOneWidget);
        expect(find.byType(TodayPlanActivityCard), findsNWidgets(3));
        expect(find.text('Bắt đầu'), findsOneWidget);
        expect(find.text('Tiếp tục'), findsOneWidget);
        expect(find.text('Đã xong'), findsOneWidget);
        expect(find.text('Phát âm'), findsWidgets);
        for (final key in ['ipa-17', 'progress', 'done']) {
          final card = find.byKey(ValueKey(key));
          await tester.ensureVisible(card);
          await tester.pumpAndSettle();
          final action = find.descendant(
            of: card,
            matching: find.byType(FilledButton),
          );
          expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
          final button = tester.widget<FilledButton>(action);
          expect(button.style!.minimumSize!.resolve({})!.height, 32);
          expect(button.onPressed == null, key == 'done');
          for (final element
              in find
                  .descendant(of: card, matching: find.byType(RichText))
                  .evaluate()) {
            expect(
              (element.renderObject! as RenderParagraph).didExceedMaxLines,
              false,
            );
          }
          expect(tester.takeException(), isNull);
        }
        if (const bool.fromEnvironment('PLAN_CAPTURE')) {
          final scroll = tester.state<ScrollableState>(
            find.byType(Scrollable).first,
          );
          scroll.position.jumpTo(0);
          await tester.pumpAndSettle();
          await tester.runAsync(() async {
            final image =
                await (boundary.currentContext!.findRenderObject()!
                        as RenderRepaintBoundary)
                    .toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final file = File(
              'artifacts/ui-review/today-plan-2026-10-07/plan-${width.toInt()}-$scale.png',
            );
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
      });
    }
  }
  testWidgets('empty is not complete; completion copy has no invented reward', (
    tester,
  ) async {
    final repo = AdaptiveFakeRepository()
      ..result = Result.success(fixturePlan(activities: []));
    await pumpPlan(tester, repo);
    expect(find.text('Hiện chưa có hoạt động phù hợp'), findsOneWidget);
    expect(find.text('Hoàn thành kế hoạch hôm nay'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    repo.result = Result.success(fixturePlan(completed: true));
    await pumpPlan(tester, repo);
    expect(find.text('Hoàn thành kế hoạch hôm nay'), findsOneWidget);
    expect(find.textContaining('XP'), findsNothing);
  });
  for (final (name, json, title, action, progress) in [
    (
      'ready',
      planJson()
        ..['progressPercent'] = 0
        ..['completedMinutes'] = 0,
      'Sẵn sàng bắt đầu?',
      'Bắt đầu',
      0.0,
    ),
    (
      'completed',
      planJson(completed: true)..['completedMinutes'] = 20,
      'Hoàn thành kế hoạch hôm nay',
      'Xem lại',
      1.0,
    ),
    (
      'empty',
      planJson(activities: [])..['progressPercent'] = 0,
      'Hiện chưa có hoạt động phù hợp',
      'Xem kế hoạch',
      0.0,
    ),
  ]) {
    testWidgets('Home plan $name keeps backend state and opens plan', (
      tester,
    ) async {
      final repo = AdaptiveFakeRepository()
        ..result = Result.success(mapTodayPlan(TodayPlanDto.fromJson(json)));
      final (router, _) = await pumpPlan(tester, repo, home: true);
      expect(find.text(title), findsOneWidget);
      final button = find.byKey(const Key('homePlanAction'));
      expect(
        find.descendant(of: button, matching: find.text(action)),
        findsOneWidget,
      );
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byKey(const Key('homePlanProgress')),
            )
            .value,
        progress,
      );
      expect(find.textContaining('XP'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.todayPlan);
      expect(repo.calls, 1);
    });
  }
  testWidgets('Home plan omits unknown minutes and progress', (tester) async {
    final json = planJson()
      ..['completedMinutes'] = null
      ..['budgetMinutes'] = null
      ..['estimatedMinutes'] = null
      ..['progressPercent'] = null;
    final repo = AdaptiveFakeRepository()
      ..result = Result.success(mapTodayPlan(TodayPlanDto.fromJson(json)));
    await pumpPlan(tester, repo, home: true);
    expect(find.byKey(const Key('homePlanMinutes')), findsNothing);
    expect(find.byKey(const Key('homePlanProgress')), findsNothing);
    expect(find.text('0%'), findsNothing);
    expect(find.text('2/3'), findsNothing);
    expect(
      find.byKey(const Key('homePlanAction')).hitTestable(),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'Home card and CTA open plan, activity return refreshes shared data once',
    (tester) async {
      final repo = AdaptiveFakeRepository();
      final (router, cubit) = await pumpPlan(tester, repo, home: true);
      expect(repo.calls, 1);
      await tester.tap(find.text('Kế hoạch hôm nay'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.todayPlan);
      expect(repo.calls, 1);
      await tester.ensureVisible(find.text('Tiếp tục'));
      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.pronunciationIpaDetail(17));
      repo.result = Result.success(fixturePlan(completed: true));
      router.pop();
      await tester.pumpAndSettle();
      expect(repo.calls, 2);
      expect(cubit.state.plan!.isCompleted, true);
      router.pop();
      await tester.pumpAndSettle();
      expect(repo.calls, 2);
      expect(find.text('Hoàn thành kế hoạch hôm nay'), findsOneWidget);
      await tester.tap(find.byKey(const Key('homePlanAction')));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.todayPlan);
      expect(repo.calls, 2);
    },
  );
  testWidgets('unsupported Assignment stays on page with shared banner', (
    tester,
  ) async {
    final repo = AdaptiveFakeRepository()
      ..result = Result.success(
        fixturePlan(
          activities: [
            activityJson(
              type: 'ASSIGNMENT',
              route: 'ASSIGNMENT',
              payload: {'courseId': 2, 'assignmentId': 3},
              status: 'TODO',
            ),
          ],
        ),
      );
    final (router, _) = await pumpPlan(tester, repo);
    await tester.tap(find.text('Chưa hỗ trợ'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.todayPlan);
    expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
    expect(repo.calls, 1);
  });
  testWidgets('first failure retry and refresh failure retain visible plan', (
    tester,
  ) async {
    final repo = AdaptiveFakeRepository()
      ..result = const Result.failure(
        AppFailure(code: AppErrorCode.timeout, message: 'fixture'),
      );
    final (_, cubit) = await pumpPlan(tester, repo);
    expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
    expect(find.byType(TodayPlanSummaryCard), findsNothing);
    repo.result = Result.success(fixturePlan());
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();
    final previous = cubit.state.plan;
    repo.result = const Result.failure(
      AppFailure(code: AppErrorCode.timeout, message: 'fixture'),
    );
    await cubit.refresh();
    await tester.pumpAndSettle();
    expect(cubit.state.plan, same(previous));
    expect(find.byType(TodayPlanSummaryCard), findsOneWidget);
    expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
  });
  testWidgets(
    'Roadmap missing topic metadata cannot advertise a start action',
    (tester) async {
      final activity = roadmapRecommendationJson();
      (activity['navigation'] as Map<String, dynamic>).remove('topicId');
      final repo = AdaptiveFakeRepository()
        ..result = Result.success(fixturePlan(activities: [activity]));
      final (router, _) = await pumpPlan(tester, repo);
      expect(find.text('Bắt đầu'), findsNothing);
      final unavailable = find.text('Chưa hỗ trợ');
      await tester.ensureVisible(unavailable);
      await tester.tap(unavailable);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.todayPlan);
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      expect(repo.calls, 1);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<(GoRouter, TodayPlanCubit)> pumpPlan(
  WidgetTester tester,
  AdaptiveFakeRepository repo, {
  Size size = const Size(390, 844),
  double scale = 1,
  bool home = false,
  GlobalKey? boundary,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final cubit = TodayPlanCubit(repo);
  addTearDown(cubit.close);
  final router = GoRouter(
    initialLocation: home ? AppRoutes.home : AppRoutes.todayPlan,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (_, _) => const Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: TodayPlanHomeCard(),
            ),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.todayPlan,
        builder: (_, _) => TodayPlanPage(cubit: cubit),
      ),
      GoRoute(
        path: AppRoutes.pronunciationIpaDetail(17),
        builder: (_, _) => const Scaffold(body: Text('IPA destination')),
      ),
    ],
  );
  addTearDown(router.dispose);
  var theme = AppTheme.light();
  if (const bool.fromEnvironment('PLAN_CAPTURE')) {
    final texts = theme.textTheme.apply(fontFamily: 'Roboto');
    theme = theme.copyWith(
      textTheme: texts,
      primaryTextTheme: texts,
      chipTheme: theme.chipTheme.copyWith(labelStyle: texts.labelMedium),
      filledButtonTheme: FilledButtonThemeData(
        style: theme.filledButtonTheme.style?.copyWith(
          textStyle: WidgetStatePropertyAll(texts.labelLarge),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: theme.textButtonTheme.style?.copyWith(
          textStyle: WidgetStatePropertyAll(texts.labelLarge),
        ),
      ),
    );
  }
  await tester.pumpWidget(
    BlocProvider.value(
      value: cubit,
      child: RepaintBoundary(
        key: boundary,
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: router,
          theme: theme,
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: true,
            ),
            child: buildTestNotificationHost(context, child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (router, cubit);
}
