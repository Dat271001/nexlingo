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
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/adaptive_learning/data/adaptive_mapper.dart';
import 'package:nexlingo/features/adaptive_learning/data/dto/adaptive_dtos.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/bloc/today_plan_cubit.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/pages/today_plan_page.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/widgets/today_plan_cards.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/widgets/today_plan_home_card.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/minigame_repository.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/learning_artwork.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../app/router/navigation_capture.dart';
import '../../helpers/notification_test_support.dart';
import 'adaptive_fixtures.dart';

void main() {
  setUpNotificationTests();
  setUpAll(loadNavigationCaptureFonts);
  for (final module in [
    'VOCABULARY',
    'PRONUNCIATION',
    'SPEAKING',
    'READING',
    'LISTENING',
    'GRAMMAR',
    'FUTURE',
  ]) {
    testWidgets(
      'plan resolves $module before navigating without vocabulary interstitial',
      (tester) async {
        final assignments = _PlanAssignments()..paginate = module == 'READING';
        final repo = AdaptiveFakeRepository()
          ..result = Result.success(
            fixturePlan(
              activities: [
                activityJson(
                  type: 'ASSIGNMENT',
                  route: 'ASSIGNMENT',
                  payload: {'courseId': 2, 'assignmentId': 3},
                ),
              ],
            ),
          );
        final boundary = GlobalKey();
        final (router, _) = await pumpPlan(
          tester,
          repo,
          assignmentRepository: assignments,
          boundary: boundary,
        );
        final action = find.byKey(const Key('activityAction-ipa-17'));
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        final size = tester.getSize(action);
        await tester.tap(action);
        await tester.pump();
        await tester.tap(action, warnIfMissed: false);
        await tester.pump();
        expect(assignments.calls, assignments.paginate ? [0, 1] : [0]);
        expect(router.state.uri.path, AppRoutes.todayPlan);
        expect(tester.getSize(action), size);
        expect(
          find.descendant(
            of: action,
            matching: find.byType(CircularProgressIndicator),
          ),
          findsOneWidget,
        );
        if (module == 'READING') {
          await captureNavigation(
            tester,
            boundary,
            'today-plan-resolving-assignment',
          );
        }
        final createdAt = DateTime(2026, 10, 19, 9);
        assignments.pending.complete(
          Result.success(
            VocabPage(
              items: [
                WordAssignment(
                  id: 3,
                  courseId: 2,
                  title: 'Assigned lesson',
                  moduleType: module,
                  refId: 81,
                  createdAt: createdAt,
                ),
              ],
              page: assignments.paginate ? 1 : 0,
              totalPages: 1,
              totalElements: 1,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(router.state.uri.path, switch (module) {
          'PRONUNCIATION' => '/practice/pronunciation/assignment/81',
          'SPEAKING' => '/practice/speaking',
          'READING' ||
          'LISTENING' ||
          'GRAMMAR' => '/practice/exercises/start/81',
          _ => '/learning/assignments/2/3',
        });
        if ({
          'PRONUNCIATION',
          'SPEAKING',
          'READING',
          'LISTENING',
          'GRAMMAR',
        }.contains(module)) {
          expect(router.state.uri.queryParameters['courseId'], '2');
          expect(router.state.uri.queryParameters['assignmentId'], '3');
        }
        if ({'READING', 'LISTENING', 'GRAMMAR'}.contains(module)) {
          expect(
            router.state.uri.queryParameters['skill'],
            module.toLowerCase(),
          );
          expect(
            router.state.uri.queryParameters['createdAt'],
            createdAt.toIso8601String(),
          );
        }
        router.pop();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppRoutes.todayPlan);
        expect(router.canPop(), isFalse);
        expect(repo.calls, 2);
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final missing in [false, true]) {
    testWidgets(
      'assignment resolution failure remains on plan and releases CTA: missing=$missing',
      (tester) async {
        final assignments = _PlanAssignments();
        final repo = AdaptiveFakeRepository()
          ..result = Result.success(
            fixturePlan(
              activities: [
                activityJson(
                  type: 'ASSIGNMENT',
                  route: 'ASSIGNMENT',
                  payload: {'courseId': 2, 'assignmentId': 3},
                ),
              ],
            ),
          );
        final (router, _) = await pumpPlan(
          tester,
          repo,
          assignmentRepository: assignments,
        );
        final action = find.byKey(const Key('activityAction-ipa-17'));
        await tester.ensureVisible(action);
        await tester.tap(action);
        await tester.pump();
        assignments.pending.complete(
          missing
              ? const Result.success(
                  VocabPage(
                    items: <WordAssignment>[],
                    page: 0,
                    totalPages: 1,
                    totalElements: 0,
                  ),
                )
              : const Result.failure(
                  AppFailure(
                    code: AppErrorCode.networkUnavailable,
                    message: 'offline',
                  ),
                ),
        );
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppRoutes.todayPlan);
        expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
        expect(tester.widget<FilledButton>(action).onPressed, isNotNull);
        expect(
          find.descendant(
            of: action,
            matching: find.byType(CircularProgressIndicator),
          ),
          findsNothing,
        );
      },
    );
  }
  for (final (status, percent, units, total, visible) in [
    ('TODO', 0.0, 0, 1, false),
    ('IN_PROGRESS', 8.33, 1, 12, true),
    ('COMPLETED', 100.0, 2, 2, true),
    ('TODO', null, 0, 1, false),
    ('IN_PROGRESS', 50.0, null, null, true),
    ('REMOVED', 20.0, 1, 5, false),
    ('UNKNOWN', 20.0, 1, 5, false),
  ]) {
    testWidgets('activity progress visibility $status/$percent/$total', (
      tester,
    ) async {
      final item = activityJson(status: status)
        ..['progressPercent'] = percent
        ..['completedUnits'] = units
        ..['totalUnits'] = total;
      await pumpPlan(
        tester,
        AdaptiveFakeRepository()
          ..result = Result.success(fixturePlan(activities: [item])),
        size: const Size(320, 844),
        scale: 1.6,
      );
      final card = find.byType(TodayPlanActivityCard);
      final bar = find.descendant(
        of: card,
        matching: find.byType(LinearProgressIndicator),
      );
      expect(bar, visible ? findsOneWidget : findsNothing);
      final l = AppLocalizations.of(tester.element(card));
      if (visible) {
        expect(
          tester.widget<LinearProgressIndicator>(bar).value,
          percent! / 100,
        );
        expect(
          find.descendant(
            of: card,
            matching: find.text(l.todayPlanPercent(percent.round())),
          ),
          findsOneWidget,
        );
        if (units != null && total != null) {
          expect(
            find.descendant(
              of: card,
              matching: find.text(l.todayPlanUnits(units, total)),
            ),
            findsOneWidget,
          );
        }
      }
      final action = find.descendant(
        of: card,
        matching: find.byType(FilledButton),
      );
      expect(
        tester.widget<FilledButton>(action).onPressed != null,
        status == 'TODO' || status == 'IN_PROGRESS',
      );
      await tester.ensureVisible(action);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Home previews backend next activity and opens plan details', (
    tester,
  ) async {
    final json = planJson(
      activities: [
        activityJson(status: 'TODO')
          ..['recommendationId'] = 'first'
          ..['title'] = 'First lesson',
        activityJson(status: 'TODO')
          ..['recommendationId'] = 'next'
          ..['title'] = 'Recommended lesson',
      ],
    )..['nextRecommendationId'] = 'next';
    final repo = AdaptiveFakeRepository()
      ..result = Result.success(mapTodayPlan(TodayPlanDto.fromJson(json)));
    final (router, _) = await pumpPlan(tester, repo, home: true);
    final description = find.byKey(const Key('homePlanDescription'));
    final l = AppLocalizations.of(tester.element(description));
    expect(find.text(l.homeTodayPlanQuestion), findsOneWidget);
    expect(
      tester.widget<Text>(description).data,
      l.homeTodayPlanPreview('Recommended lesson'),
    );
    expect(find.text(l.homeBegin), findsOneWidget);
    expect(find.byKey(const Key('homePlanTopics')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('homePlanTopics'))).data,
      l.homeQuickPronunciation,
    );
    await tester.tap(find.byKey(const Key('homePlanAction')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.todayPlan);
  });

  for (final (done, budget, estimate, expected) in [
    (5, 15, 13, '5 / 15 phút'),
    (null, 15, 13, 'Mục tiêu 15 phút'),
    (5, null, 13, '5 phút đã hoàn thành'),
    (null, null, 13, 'Kế hoạch khoảng 13 phút'),
    (null, null, null, null),
  ]) {
    testWidgets('one plan duration for $done/$budget/$estimate', (
      tester,
    ) async {
      final json = planJson()
        ..['completedMinutes'] = done
        ..['budgetMinutes'] = budget
        ..['estimatedMinutes'] = estimate;
      final repo = AdaptiveFakeRepository()
        ..result = Result.success(mapTodayPlan(TodayPlanDto.fromJson(json)));
      final (router, _) = await pumpPlan(tester, repo, home: true);
      final homeMinutes = find.byKey(const Key('homePlanMinutes'));
      if (expected == null) {
        expect(homeMinutes, findsNothing);
      } else {
        expect(tester.widget<Text>(homeMinutes).data, expected);
      }
      await tester.tap(find.byKey(const Key('homePlanAction')));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.todayPlan);
      final detailMinutes = find.byKey(const Key('todayPlanTotalMinutes'));
      if (expected == null) {
        expect(detailMinutes, findsNothing);
      } else {
        expect(tester.widget<Text>(detailMinutes).data, expected);
        expect(find.text(expected), findsOneWidget);
      }
      expect(find.byType(Chip), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets(
    'Home first-load failure shows placeholders and disables Start until refreshed',
    (tester) async {
      final pending = Completer<Result<TodayPlan>>();
      final repo = AdaptiveFakeRepository()..onLoad = () => pending.future;
      final (_, cubit) = await pumpPlan(tester, repo, home: true);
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
        findsNothing,
      );
      final l = AppLocalizations.of(tester.element(card));
      expect(
        find.descendant(of: action, matching: find.text(l.homeBegin)),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(action).onPressed, isNull);
      expect(
        tester.widget<Text>(find.byKey(const Key('homePlanDescription'))).data,
        '--',
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('homePlanMinutes'))).data,
        '--',
      );
      expect(find.text(l.errorNetworkConnection), findsOneWidget);
      expect(find.text(l.todayPlanError), findsNothing);
      await tester.tap(action);
      expect(repo.calls, 1);
      repo.onLoad = null;
      await tester.tap(find.byKey(const Key('appNotificationCloseButton')));
      await tester.pumpAndSettle();
      await cubit.refresh();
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
    expect(find.text('Xem lại'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.byKey(const Key('homePlanProgress')),
          )
          .value,
      1,
    );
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
        expect(find.text('5 / 20 phút'), findsOneWidget);
        expect(find.text('5 phút đã hoàn thành'), findsNothing);
        expect(find.text('Kế hoạch khoảng 18 phút'), findsNothing);
        expect(find.text('20 phút'), findsNothing);
        expect(find.textContaining('2 / 3'), findsNothing);
        expect(find.textContaining('XP'), findsNothing);
        expect(find.byKey(const ValueKey('ipa-17')), findsOneWidget);
        expect(find.text('Phát âm'), findsWidgets);
        final header = find.byKey(const Key('todayPlanPinnedHeader'));
        final headerRect = tester.getRect(header);
        for (final (key, label) in [
          ('ipa-17', 'Bắt đầu'),
          ('progress', 'Tiếp tục'),
          ('done', 'Đã xong'),
        ]) {
          final card = find.byKey(ValueKey(key));
          final cardSurface = find.descendant(
            of: card,
            matching: find.byType(TodayPlanActivityCard),
          );
          await tester.scrollUntilVisible(card, 250);
          await tester.pumpAndSettle();
          expect(cardSurface, findsOneWidget);
          expect(
            find.descendant(of: card, matching: find.text(label)),
            findsOneWidget,
          );
          expect(tester.getRect(header), headerRect);
          expect(header.hitTestable(), findsOneWidget);
          final action = find.descendant(
            of: card,
            matching: find.byType(FilledButton),
          );
          expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
          final button = tester.widget<FilledButton>(action);
          expect(button.style!.minimumSize!.resolve({})!.height, 32);
          expect(button.onPressed == null, key == 'done');
          final title = find.byKey(ValueKey('activityTitle-$key'));
          final art = find.descendant(
            of: card,
            matching: find.byType(LearningArt),
          );
          expect(
            tester.getRect(title).right,
            lessThan(tester.getRect(art).left),
          );
          expect(
            tester.getRect(art).right,
            lessThan(tester.getRect(cardSurface).right),
          );
          if (key == 'progress' && scale == 1) {
            final progress = find.descendant(
              of: card,
              matching: find.byType(PlanProgress),
            );
            expect(
              tester.getRect(action).top,
              greaterThanOrEqualTo(tester.getRect(progress).bottom),
            );
            expect(
              tester.getRect(cardSurface).bottom -
                  tester.getRect(action).bottom,
              allOf(greaterThanOrEqualTo(16), lessThanOrEqualTo(18)),
            );
          }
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
              'build/today-plan-refinement/plan-${width.toInt()}-$scale.png',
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
      expect(find.text(title), findsNothing);
      expect(find.byKey(const Key('homeHeroTitle')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('homeHeroTitle'))).data,
        AppLocalizations.of(
          tester.element(find.byKey(const Key('homeHeroTitle'))),
        ).homeTodayPlanQuestion,
      );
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
      await tester.tap(find.text('Hôm nay học gì?'));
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
      expect(find.text('Xem lại'), findsOneWidget);
      await tester.tap(find.byKey(const Key('homePlanAction')));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.todayPlan);
      expect(repo.calls, 2);
    },
  );
  testWidgets(
    'overdue Assignment opens its detail without local deadline blocking',
    (tester) async {
      final repo = AdaptiveFakeRepository()
        ..result = Result.success(
          fixturePlan(
            activities: [
              activityJson(
                type: 'ASSIGNMENT',
                route: 'ASSIGNMENT',
                payload: {'courseId': 2, 'assignmentId': 3},
                status: 'TODO',
                reason: 'ASSIGNMENT_OVERDUE',
              ),
            ],
          ),
        );
      final (router, _) = await pumpPlan(tester, repo);
      final card = find.byType(TodayPlanActivityCard);
      final l = AppLocalizations.of(tester.element(card));
      expect(find.byKey(const Key('todayPlanOverdueBadge')), findsOneWidget);
      expect(find.text(l.todayPlanReasonOverdue), findsNothing);
      expect(find.text(l.todayPlanUnavailableLabel), findsNothing);
      final button = find.descendant(
        of: card,
        matching: find.byType(FilledButton),
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/learning/assignments/2/3');
      expect(find.text('Assignment destination'), findsOneWidget);
      expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
      expect(repo.calls, 1);
      router.pop();
      await tester.pumpAndSettle();
      expect(repo.calls, 2);
    },
  );
  for (final completedFlag in [false, true]) {
    testWidgets(
      'completed activity has green action and border without extra check $completedFlag',
      (tester) async {
        final item = activityJson(status: completedFlag ? 'TODO' : 'COMPLETED');
        if (completedFlag) item['isCompleted'] = true;
        await pumpPlan(
          tester,
          AdaptiveFakeRepository()
            ..result = Result.success(fixturePlan(activities: [item])),
          size: const Size(320, 844),
          scale: 1.6,
        );
        final card = find.byType(TodayPlanActivityCard);
        final context = tester.element(card);
        final button = tester.widget<FilledButton>(
          find.descendant(of: card, matching: find.byType(FilledButton)),
        );
        expect(button.onPressed, isNull);
        expect(
          button.style!.foregroundColor!.resolve({WidgetState.disabled}),
          context.appColors.success,
        );
        expect(
          find.descendant(
            of: card,
            matching: find.text(AppLocalizations.of(context).todayPlanDone),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: card,
            matching: find.byIcon(Icons.check_circle_outline),
          ),
          findsNothing,
        );
        expect(
          tester
              .widget<NexLingoCard>(
                find.descendant(of: card, matching: find.byType(NexLingoCard)),
              )
              .border!
              .color,
          context.appColors.success.withValues(alpha: .6),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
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
  MinigameRepository? assignmentRepository,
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
        builder: (_, _) => TodayPlanPage(
          cubit: cubit,
          assignmentRepository: assignmentRepository,
        ),
      ),
      GoRoute(
        path: AppRoutes.pronunciationIpaDetail(17),
        builder: (_, _) => const Scaffold(body: Text('IPA destination')),
      ),
      GoRoute(
        path: '/learning/assignments/2/3',
        builder: (_, _) => const Scaffold(body: Text('Assignment destination')),
      ),
      for (final path in [
        '/practice/pronunciation/ipa/81',
        '/practice/speaking',
        '/practice/exercises/start/81',
      ])
        GoRoute(
          path: path,
          builder: (_, _) =>
              const Scaffold(body: Text('Direct practice destination')),
        ),
    ],
  );
  addTearDown(router.dispose);
  var theme = navigationCaptureTheme(AppTheme.light());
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

final class _PlanAssignments extends Fake implements MinigameRepository {
  final pending = Completer<Result<VocabPage<WordAssignment>>>();
  final calls = <int>[];
  bool paginate = false;
  @override
  Future<Result<VocabPage<WordAssignment>>> courseAssignments(
    int courseId, {
    int page = 0,
  }) {
    calls.add(page);
    if (paginate && page == 0) {
      return Future.value(
        const Result.success(
          VocabPage(
            items: <WordAssignment>[],
            page: 0,
            totalPages: 2,
            totalElements: 1,
          ),
        ),
      );
    }
    return pending.future;
  }
}
