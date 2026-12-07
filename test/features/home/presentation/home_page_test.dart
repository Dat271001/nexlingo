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
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/app/router/app_shell.dart';
import 'package:nexlingo/app/seasonal_home_scope.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';

import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/adaptive_learning_scope.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/home/domain/home_season.dart';
import 'package:nexlingo/features/home/presentation/home_page.dart';
import 'package:nexlingo/features/home/presentation/seasonal/home_personalization_page.dart';
import 'package:nexlingo/features/home/presentation/seasonal/home_season_cubit.dart';
import 'package:nexlingo/features/home/presentation/seasonal/seasonal_artwork.dart';
import 'package:nexlingo/features/home/presentation/seasonal/seasonal_home_header.dart';
import 'package:nexlingo/features/home/presentation/widgets/home_quick_actions.dart';
import 'package:nexlingo/features/notifications/domain/notification_item.dart';
import 'package:nexlingo/features/notifications/presentation/notification_cubit.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/vocabulary_routes.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/widgets/app_avatar.dart';
import 'package:nexlingo/shared/widgets/app_bottom_navigation_bar.dart';
import 'package:nexlingo/shared/widgets/learning_artwork.dart';

import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fakes/fake_app_preferences.dart';
import '../../../helpers/fakes/fake_authentication_repository.dart';
import '../../../helpers/fakes/fake_network_image_cache.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';
import '../../../helpers/flutter_sdk_fonts.dart';
import '../../../helpers/notification_test_support.dart';
import '../../adaptive_learning/adaptive_fixtures.dart';
import '../../notifications/notification_fakes.dart';
import '../../progress/progress_fixtures.dart';
import '../../vocabulary/helpers/vocabulary_fakes.dart';
import '../helpers/pump_home_transitions.dart';

class _Repository extends VocabularyFakeRepository {
  VocabularyStats stats = const VocabularyStats(totalXp: 770, currentStreak: 7);
  VocabularySummary summary = const VocabularySummary(
    total: 40,
    masteredCount: 12,
    dueTodayCount: 5,
  );
  bool failStats = false, failSummary = false;
  int statsCalls = 0, summaryCalls = 0;
  Completer<Result<VocabularyStats>>? pendingStats;
  Completer<Result<VocabularySummary>>? pendingSummary;

  @override
  Future<Result<VocabularyStats>> getStats() async {
    statsCalls++;
    if (pendingStats != null) return pendingStats!.future;
    return failStats
        ? const Result.failure(
            AppFailure(
              code: AppErrorCode.networkUnavailable,
              message: 'fixture',
            ),
          )
        : Result.success(stats);
  }

  @override
  Future<Result<VocabularySummary>> getSummary() async {
    summaryCalls++;
    if (pendingSummary != null) return pendingSummary!.future;
    return failSummary
        ? const Result.failure(
            AppFailure(
              code: AppErrorCode.networkUnavailable,
              message: 'fixture',
            ),
          )
        : Result.success(summary);
  }
}

AdaptiveFakeRepository _reviewOnlyPlan() =>
    AdaptiveFakeRepository()
      ..result = Result.success(fixturePlan(activities: []));

void _raisedHomeTestWidgets(String description, WidgetTesterCallback test) {
  testWidgets(description, (tester) async {
    final previous = debugDisableShadows;
    try {
      if (const bool.fromEnvironment('HOME_CAPTURE')) {
        debugDisableShadows = false;
      }
      await test(tester);
    } finally {
      debugDisableShadows = previous;
    }
  });
}

void main() {
  setUpNotificationTests();
  testWidgets('Home is usable during plan loading and defers its badge read', (
    tester,
  ) async {
    final pending = Completer<Result<TodayPlan>>();
    final adaptive = AdaptiveFakeRepository()..onLoad = () => pending.future;
    final notifications = FakeNotificationRepository()..count = 0;
    final badge = NotificationCubit(notifications)
      ..bindAccount('u1', deferInitialCount: true);
    addTearDown(badge.close);
    final router = await _pump(
      tester,
      adaptive: adaptive,
      notifications: badge,
      settle: false,
    );
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byKey(const Key('homeHeroSurface')), findsOneWidget);
    expect(adaptive.calls, 1);
    expect(notifications.calls, isEmpty);
    final scroll = find.byKey(const Key('homeScroll'));
    await tester.drag(scroll, const Offset(0, -120));
    await tester.pump();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
    expect(
      tester
          .state<ScrollableState>(
            find
                .descendant(of: scroll, matching: find.byType(Scrollable))
                .first,
          )
          .position
          .pixels,
      greaterThan(0),
    );
    pending.complete(Result.success(fixturePlan()));
    await pumpHomeTransitions(tester);
    expect(notifications.calls, ['count:u1']);
    expect(adaptive.calls, 1);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Home never opens or consumes a backend league result', (
    tester,
  ) async {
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
    final badge = NotificationCubit(repo)
      ..bindAccount('u1', deferInitialCount: true);
    addTearDown(badge.close);
    await _pump(tester, notifications: badge);
    await pumpHomeTransitions(tester);
    expect(find.text(item.message), findsNothing);
    expect(repo.calls, ['count:u1']);
    final seen = (await SharedPreferences.getInstance()).getInt(
      'league.notice.u1',
    );
    expect(seen, isNull);
  });
  testWidgets(
    'Home keeps artwork and actions visible with field-only loading',
    (tester) async {
      final progress = ProgressFake()..pendingSummary = Completer();
      final boundary = GlobalKey();
      await _pump(
        tester,
        showCoursesPromo: true,
        progress: progress,
        showContinueLearning: false,
        settle: false,
        boundary: boundary,
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const Key('homeOverviewLoading')), findsNothing);
      expect(find.byKey(const Key('homeClassroomFieldsLoading')), findsNothing);
      expect(find.byKey(const Key('homeMetricLoading-streak')), findsOneWidget);
      expect(
        find.byKey(const Key('homeMetricLoading-minutes')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('homeClassroomCard')), findsOneWidget);
      expect(find.byKey(const Key('homeSuggestions')), findsOneWidget);
      expect(find.byKey(const Key('homeHeroSurface')), findsOneWidget);
      expect(find.byKey(const Key('homeMetricArt-streak')), findsOneWidget);
      await _capture(tester, boundary, 'home-field-only-loading');
      progress.pendingSummary!.complete(Result.success(progress.overview));
      await pumpHomeTransitions(tester);
      expect(find.byKey(const Key('homeOverviewLoading')), findsNothing);
      expect(find.byKey(const Key('homeClassroomCard')), findsOneWidget);
      expect(find.byKey(const Key('homeSuggestions')), findsOneWidget);
      expect(find.byKey(const Key('homeQuick-games')), findsNothing);
      final refresh = tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await tester.pump();
      expect(find.byKey(const Key('homeOverviewLoading')), findsNothing);
      await refresh;
      await pumpHomeTransitions(tester);
      expect(tester.takeException(), isNull);
    },
  );
  for (final (width, scale, dark) in [
    (390.0, 1.0, false),
    (320.0, 2.0, false),
    (390.0, 1.6, true),
    (768.0, 1.0, false),
  ]) {
    testWidgets(
      'banner carousel spans viewport and preserves selection $width/$scale/$dark',
      (tester) async {
        final boundary = GlobalKey();
        final router = await _pump(
          tester,
          size: Size(width, 900),
          scale: scale,
          dark: dark,
          showContinueLearning: false,
          boundary: boundary,
          locale: const Locale('vi'),
        );
        final carousel = find.byKey(const Key('homeSuggestions'));
        final rect = tester.getRect(carousel);
        expect(
          rect.left,
          closeTo(
            tester.getTopLeft(find.byIcon(Icons.lightbulb_outline_rounded)).dx,
            .1,
          ),
        );
        expect(rect.right, width);
        if (width == 390 && scale == 1) {
          expect(rect.height, lessThan(235));
          expect(
            tester.widget<PageView>(carousel).controller!.viewportFraction,
            closeTo(width * .84 / rect.width, .001),
          );
          final centre = tester.widget<Transform>(
            find.byKey(const Key('homeBannerScale-homeQuick-speaking')),
          );
          final side = tester.widget<Transform>(
            find.byKey(const Key('homeBannerScale-homeQuick-pronunciation')),
          );
          expect(centre.transform.storage[5], closeTo(1, .001));
          expect(side.transform.storage[5], closeTo(.86, .001));
        }
        expect(
          tester.widget<PageView>(carousel).controller!.page! % 3,
          closeTo(1, .001),
        );
        if (width == 390 && scale == 1) {
          await tester.ensureVisible(carousel);
          await pumpHomeTransitions(tester);
          for (final direction in [-1, 1]) {
            for (var step = 1; step <= 6; step++) {
              await tester.drag(carousel, Offset(direction * width * .6, 0));
              await pumpHomeTransitions(tester);
              expect(
                tester.widget<PageView>(carousel).controller!.page! % 3,
                closeTo((1 - direction * step) % 3, .001),
              );
              expect(tester.takeException(), isNull);
            }
          }
          expect(
            find.byKey(const Key('homeBannerDot-homeRecommendationAction')),
            findsNothing,
          );
        }
        await tester.ensureVisible(carousel);
        await pumpHomeTransitions(tester);
        await tester.drag(carousel, Offset(-width * .6, 0));
        await pumpHomeTransitions(tester);
        expect(
          tester.widget<PageView>(carousel).controller!.page! % 3,
          closeTo(2, .001),
        );
        for (final key in _suggestionKeys) {
          await _selectSuggestion(tester, key);
          await tester.ensureVisible(find.byKey(Key(key)));
          await pumpHomeTransitions(tester);
          expect(tester.getSize(carousel).height, closeTo(rect.height, .01));
          _expectReadableText(tester, find.byKey(Key(key)));
          await _capture(tester, boundary, 'banner-$key-$width-$scale-$dark');
        }
        await _tap(tester, 'homeQuick-speaking');
        expect(router.state.uri.path, AppRoutes.speaking);
        router.pop();
        await pumpHomeTransitions(tester);
        expect(
          tester.widget<PageView>(carousel).controller!.page! % 3,
          closeTo(1, .001),
        );
        await _tap(tester, 'homeExploreMore');
        expect(router.state.uri.path, AppRoutes.practice);
        expect(
          tester
              .widget<AppBottomNavigationBar>(
                find.byType(AppBottomNavigationBar),
              )
              .selectedIndex,
          2,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final withClasses in [false, true]) {
    testWidgets(
      'Home hides Continue but keeps classes and suggestions classes=$withClasses',
      (tester) async {
        final boundary = GlobalKey();
        expect(
          HomePage(
            repository: _Repository(),
            progressRepository: ProgressFake(),
          ).showContinueLearning,
          isFalse,
        );
        final router = await _pump(
          tester,
          showContinueLearning: false,
          showCoursesPromo: withClasses,
          locale: const Locale('vi'),
          boundary: boundary,
        );
        for (final key in [
          'homeContinueSection',
          'homeContinueCard',
          'homeContinueAction',
          'homeFocusLoading',
        ]) {
          expect(find.byKey(Key(key)), findsNothing);
        }
        expect(find.byKey(const Key('homePlanAction')), findsOneWidget);
        expect(find.byKey(const Key('homeSuggestionsTitle')), findsOneWidget);
        final rhythm = tester.getRect(
          find.byKey(const Key('homeJourneyMetrics')),
        );
        final next = tester.getRect(
          find.byKey(
            Key(withClasses ? 'homeClassroomsSection' : 'homeSuggestionsTitle'),
          ),
        );
        expect(
          next.top - rhythm.bottom,
          lessThanOrEqualTo(withClasses ? 24 : 36),
        );
        await tester.ensureVisible(
          find.byKey(const Key('homeSuggestionsTitle')),
        );
        await pumpHomeTransitions(tester);
        await _capture(tester, boundary, 'home-without-continue-$withClasses');
        await _tap(tester, 'homeRecommendationAction');
        expect(router.state.uri.path, AppRoutes.vocabularyReview);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('Home keeps Continue hidden while loading and after completion', (
    tester,
  ) async {
    final repo = _Repository()..pendingSummary = Completer();
    await _pump(tester, repo: repo, showContinueLearning: false, settle: false);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('homeContinueSection')), findsNothing);
    expect(find.byKey(const Key('homeFocusLoading')), findsNothing);
    repo.pendingSummary!.complete(Result.success(repo.summary));
    await pumpHomeTransitions(tester);
    expect(find.byKey(const Key('homeContinueCard')), findsNothing);
    expect(find.byKey(const Key('homeSuggestionsTitle')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  for (final language in ['en', 'vi']) {
    for (final dark in [false, true]) {
      testWidgets('offline Home placeholders 320/1.6/$language dark=$dark', (
        tester,
      ) async {
        final adaptive = AdaptiveFakeRepository()
          ..result = const Result.failure(
            AppFailure(
              code: AppErrorCode.networkUnavailable,
              message: 'offline',
            ),
          );
        final repo = _Repository()..failSummary = true;
        final progress = ProgressFake()
          ..summaryFailure = const AppFailure(
            code: AppErrorCode.networkUnavailable,
            message: 'offline',
          );
        final boundary = GlobalKey();
        final router = await _pump(
          tester,
          repo: repo,
          progress: progress,
          adaptive: adaptive,
          boundary: boundary,
          size: const Size(320, 720),
          scale: 1.6,
          locale: Locale(language),
          dark: dark,
          realFont: true,
        );
        final card = find.byKey(const Key('homeHeroSurface'));
        final l = AppLocalizations.of(tester.element(card));
        expect(find.text(l.errorNetworkConnection), findsOneWidget);
        expect(find.text(l.todayPlanError), findsNothing);
        expect(find.text(l.homeReviewError), findsNothing);
        expect(
          find.descendant(of: card, matching: find.text('--')),
          findsNWidgets(2),
        );
        expect(
          find.descendant(of: card, matching: find.text(l.tryAgain)),
          findsNothing,
        );
        final action = find.byKey(const Key('homePlanAction'));
        expect(tester.widget<FilledButton>(action).onPressed, isNull);
        await tester.ensureVisible(card);
        await pumpHomeTransitions(tester);
        _expectReadableText(tester, card);
        await _capture(tester, boundary, 'offline-$language-$dark');
        await tester.pump(const Duration(seconds: 5));
        await pumpHomeTransitions(tester);
        await _capture(tester, boundary, 'offline-card-$language-$dark');
        expect(router.state.uri.path, AppRoutes.home);

        adaptive.result = Result.success(fixturePlan());
        repo.failSummary = false;
        progress.summaryFailure = null;
        await tester
            .widget<RefreshIndicator>(find.byType(RefreshIndicator))
            .onRefresh();
        await pumpHomeTransitions(tester);
        expect(tester.widget<FilledButton>(action).onPressed, isNotNull);
        expect(adaptive.calls, 2);
        expect(tester.takeException(), isNull);
      });
    }
  }
  _raisedHomeTestWidgets(
    'classes follow Continue with matching headings and View all',
    (tester) async {
      final boundary = GlobalKey();
      final router = await _pump(
        tester,
        boundary: boundary,
        showCoursesPromo: true,
        locale: const Locale('vi'),
      );
      final continuation = find.byKey(const Key('homeContinueSection'));
      final classes = find.byKey(const Key('homeClassroomsTitle'));
      final suggestions = find.byKey(const Key('homeSuggestionsTitle'));
      expect(
        tester.getTopLeft(classes).dy,
        greaterThan(tester.getBottomLeft(continuation).dy),
      );
      expect(
        tester.getTopLeft(suggestions).dy,
        greaterThan(tester.getBottomLeft(classes).dy),
      );
      final all = find.byKey(const Key('homeClassroomsSeeAll'));
      await tester.ensureVisible(all);
      await tester.pumpAndSettle();
      await _capture(tester, boundary, 'home-classes-below-continue');
      expect(find.text('Khám phá các khóa học'), findsOneWidget);
      expect(find.text('Khám phá ngay'), findsOneWidget);
      await tester.tap(all);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/classrooms');
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('homeClassroomsTitle')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  for (final (type, route, payload, artwork) in [
    (
      'VOCABULARY_REVIEW',
      'VOCABULARY_REVIEW',
      <String, dynamic>{'mode': 'DUE'},
      LearningArtwork.flashcards,
    ),
    (
      'VOCABULARY_TOPIC',
      'VOCABULARY_TOPIC',
      <String, dynamic>{'topicId': 1},
      LearningArtwork.flashcards,
    ),
    (
      'PRONUNCIATION',
      'IPA_PHONEME',
      <String, dynamic>{'phonemeId': 17},
      LearningArtwork.pronunciation,
    ),
    (
      'SPEAKING',
      'SPEAKING_SESSION',
      <String, dynamic>{'scenarioId': 3},
      LearningArtwork.conversation,
    ),
    (
      'ASSIGNMENT',
      'ASSIGNMENT',
      <String, dynamic>{'courseId': 1, 'assignmentId': 4},
      LearningArtwork.assignment,
    ),
    (
      'ROADMAP_MODULE',
      'ROADMAP_MODULE',
      <String, dynamic>{
        'moduleKey': 'IPA:IPA_VOWELS_BASIC',
        'moduleType': 'IPA_PRONUNCIATION',
      },
      LearningArtwork.roadmap,
    ),
  ]) {
    for (final (width, scale) in [(390.0, 1.0), (320.0, 2.0)]) {
      testWidgets(
        'continuation artwork and text-only button: $type/$width/$scale',
        (tester) async {
          final adaptive = AdaptiveFakeRepository()
            ..result = Result.success(
              fixturePlan(
                activities: [
                  activityJson(
                    type: type,
                    route: route,
                    payload: payload,
                    skill: switch (type) {
                      'VOCABULARY_REVIEW' || 'VOCABULARY_TOPIC' => 'VOCABULARY',
                      'SPEAKING' => 'SPEAKING',
                      'ASSIGNMENT' => 'WRITING',
                      'ROADMAP_MODULE' => 'UNKNOWN',
                      _ => 'PRONUNCIATION',
                    },
                  ),
                ],
              ),
            );
          await _pump(
            tester,
            adaptive: adaptive,
            size: Size(width, 844),
            scale: scale,
          );
          final illustration = find.byKey(const Key('homeContinueArtwork'));
          expect(tester.widget<LearningArt>(illustration).artwork, artwork);
          final action = find.byKey(const Key('homeContinueAction'));
          expect(
            find.descendant(of: action, matching: find.byType(Icon)),
            findsNothing,
          );
          final l = AppLocalizations.of(tester.element(find.byType(HomePage)));
          expect(
            find.descendant(of: action, matching: find.text(l.continueToNext)),
            findsOneWidget,
          );
          await tester.ensureVisible(action);
          await pumpHomeTransitions(tester);
          final card = tester.getRect(
            find.byKey(const Key('homeContinueCard')),
          );
          expect(
            tester.getRect(illustration).left,
            greaterThanOrEqualTo(card.left),
          );
          expect(tester.getRect(action).right, lessThanOrEqualTo(card.right));
          expect(tester.getRect(action).bottom, lessThanOrEqualTo(card.bottom));
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  for (final status in [
    'IN_PROGRESS',
    'COMPLETED',
    'REMOVED',
    'TODO',
    'UNKNOWN',
  ]) {
    testWidgets('focus prioritizes only an actionable activity: $status', (
      tester,
    ) async {
      final adaptive = AdaptiveFakeRepository()
        ..result = Result.success(
          fixturePlan(activities: [activityJson(status: status)]),
        );
      final repo = _Repository();
      final router = await _pump(tester, repo: repo, adaptive: adaptive);
      if (status == 'IN_PROGRESS' || status == 'TODO') {
        expect(find.text('Review 5 words today'), findsNothing);
      } else {
        expect(find.text('Review 5 words today'), findsOneWidget);
      }
      await _tap(tester, 'homeContinueAction');
      expect(
        router.state.uri.path,
        status == 'IN_PROGRESS' || status == 'TODO'
            ? AppRoutes.pronunciationIpaDetail(17)
            : AppRoutes.vocabularyReview,
      );
      expect(repo.reviews, isEmpty);
      expect(repo.games, isEmpty);
    });
  }
  for (final (resume, next, assignmentDone, expected) in [
    (true, 'assignment', false, AppRoutes.pronunciationList),
    (false, 'assignment', false, '/learning/assignments/1/4'),
    (false, 'missing', false, AppRoutes.pronunciationIpaDetail(17)),
    (false, 'assignment', true, AppRoutes.pronunciationIpaDetail(17)),
  ]) {
    testWidgets(
      'zero review selects remaining work: $resume/$next/$assignmentDone',
      (tester) async {
        final activities = fixturePlan(
          activities: [
            activityJson(status: 'TODO'),
            {
              ...activityJson(
                type: 'ASSIGNMENT',
                route: 'ASSIGNMENT',
                payload: {'courseId': 1, 'assignmentId': 4},
                status: 'TODO',
              ),
              'recommendationId': 'assignment',
              'title': 'Office vocabulary',
              'isCompleted': assignmentDone,
            },
            activityJson(
              type: 'ROADMAP_MODULE',
              route: 'ROADMAP_MODULE',
              payload: {
                'moduleKey': 'IPA:IPA_VOWELS_BASIC',
                'moduleType': 'IPA_PRONUNCIATION',
              },
              status: resume ? 'IN_PROGRESS' : 'COMPLETED',
            )..['recommendationId'] = 'roadmap-ipa',
            activityJson(
              type: 'VOCABULARY_REVIEW',
              route: 'VOCABULARY_REVIEW',
              payload: {'mode': 'DUE'},
              status: 'COMPLETED',
            )..['recommendationId'] = 'review',
          ],
        ).activities;
        final adaptive = AdaptiveFakeRepository()
          ..result = Result.success(
            TodayPlan(
              date: DateTime(2026, 10, 21),
              timezone: 'Asia/Ho_Chi_Minh',
              isCompleted: false,
              nextRecommendationId: next,
              activities: activities,
            ),
          );
        final repo = _Repository()
          ..summary = const VocabularySummary(dueTodayCount: 0);
        final router = await _pump(tester, repo: repo, adaptive: adaptive);
        expect(find.text('No words due for review'), findsNothing);
        expect(find.text("Today's plan completed"), findsNothing);
        final l = AppLocalizations.of(tester.element(find.byType(HomePage)));
        expect(
          find.descendant(
            of: find.byKey(const Key('homeContinueAction')),
            matching: find.text(resume ? l.continueToNext : l.homeBegin),
          ),
          findsOneWidget,
        );
        await _tap(tester, 'homeContinueAction');
        expect(router.state.uri.path, expected);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('unsupported remaining work opens plan instead of review-empty', (
    tester,
  ) async {
    final adaptive = AdaptiveFakeRepository()
      ..result = Result.success(
        fixturePlan(activities: [activityJson(route: 'UNSUPPORTED')]),
      );
    final repo = _Repository()
      ..summary = const VocabularySummary(dueTodayCount: 0);
    final router = await _pump(tester, repo: repo, adaptive: adaptive);
    expect(find.text('No words due for review'), findsNothing);
    await _tap(tester, 'homeContinueAction');
    expect(router.state.uri.path, AppRoutes.todayPlan);
  });
  testWidgets('failed plan with zero review does not claim nothing remains', (
    tester,
  ) async {
    final adaptive = AdaptiveFakeRepository()
      ..result = const Result.failure(
        AppFailure(code: AppErrorCode.networkUnavailable, message: 'fixture'),
      );
    final repo = _Repository()
      ..summary = const VocabularySummary(dueTodayCount: 0);
    final router = await _pump(tester, repo: repo, adaptive: adaptive);
    expect(find.text('No words due for review'), findsNothing);
    await _tap(tester, 'homeContinueAction');
    expect(router.state.uri.path, AppRoutes.todayPlan);
  });
  testWidgets('unsupported in-progress activity falls back to due review', (
    tester,
  ) async {
    final adaptive = AdaptiveFakeRepository()
      ..result = Result.success(
        fixturePlan(activities: [activityJson(route: 'UNSUPPORTED')]),
      );
    await _pump(tester, adaptive: adaptive);
    expect(find.text('Review 5 words today'), findsOneWidget);
    expect(find.byKey(const Key('homeContinueCard')), findsOneWidget);
  });
  testWidgets('completed plan never resumes a stale in-progress activity', (
    tester,
  ) async {
    final adaptive = AdaptiveFakeRepository()
      ..result = Result.success(fixturePlan(completed: true));
    final router = await _pump(tester, adaptive: adaptive);
    await _tap(tester, 'homeContinueAction');
    expect(router.state.uri.path, AppRoutes.vocabularyReview);
  });
  for (final due in <int?>[0, null]) {
    testWidgets(
      'completed plan only celebrates with confirmed empty review: $due',
      (tester) async {
        final repo = _Repository()
          ..summary = VocabularySummary(dueTodayCount: due);
        final adaptive = AdaptiveFakeRepository()
          ..result = Result.success(fixturePlan(completed: true));
        final router = await _pump(tester, repo: repo, adaptive: adaptive);
        expect(find.byKey(const Key('homeContinueCard')), findsOneWidget);
        expect(find.byKey(const Key('homeContinueArtwork')), findsOneWidget);
        expect(
          find.text("Today's plan completed"),
          due == 0 ? findsOneWidget : findsNothing,
        );
        await _tap(tester, 'homeContinueAction');
        expect(
          router.state.uri.path,
          due == 0 ? AppRoutes.vocabularyWords : AppRoutes.todayPlan,
        );
      },
    );
  }

  testWidgets('focus becomes an illustrated empty state after review', (
    tester,
  ) async {
    final repo = _Repository();
    final router = await _pump(tester, repo: repo, adaptive: _reviewOnlyPlan());
    await _tap(tester, 'homeContinueAction');
    repo.summary = const VocabularySummary(dueTodayCount: 0);
    router.pop();
    await pumpHomeTransitions(tester);
    expect(find.byKey(const Key('homeContinueCard')), findsOneWidget);
    expect(find.byKey(const Key('homeContinueSection')), findsOneWidget);
    expect(find.text('No words due for review'), findsOneWidget);
    expect(find.byKey(const Key('homeContinueArtwork')), findsOneWidget);
    expect(find.byKey(const Key('homePlanAction')), findsOneWidget);
  });
  testWidgets(
    'seasonal entry scrolls, cancels and applies without data reads or scroll resets',
    (tester) async {
      final repo = _Repository();
      final plan = AdaptiveFakeRepository();
      final router = await _pump(tester, repo: repo, adaptive: plan);
      final home = tester.state(find.byType(HomePage));
      final hero = find.byKey(const Key('homeScenicHeader'));
      final icon = find.byKey(const Key('homePersonalizeAction'));
      final initial = tester.getRect(icon);
      expect(initial.width, greaterThanOrEqualTo(48));
      expect(initial.height, greaterThanOrEqualTo(48));
      final scroll = tester.state<ScrollableState>(
        find.descendant(
          of: find.byKey(const Key('homeScroll')),
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          ),
        ),
      );
      scroll.position.jumpTo(20);
      await tester.pump();
      expect(tester.getRect(icon).top, closeTo(initial.top - 20, .01));
      final savedOffset = scroll.position.pixels;
      final originalHero = tester.getSize(hero);
      for (final apply in [false, true]) {
        await tester.tap(icon);
        await pumpHomeTransitions(tester);
        expect(find.byType(HomePersonalizationPage), findsOneWidget);
        await tester.tap(find.byKey(const Key('chooseSeason-winter')));
        await pumpHomeTransitions(tester);
        await tester.tap(
          find.byKey(
            Key(apply ? 'applyHomeSeason' : 'homePersonalizationBack'),
          ),
        );
        await pumpHomeTransitions(tester);
        expect(router.state.uri.path, AppRoutes.home);
        expect(tester.state(find.byType(HomePage)), same(home));
        expect(scroll.position.pixels, closeTo(savedOffset, .01));
        expect(tester.getSize(hero), originalHero);
        expect(
          tester
              .widget<SeasonalHomeHeader>(find.byType(SeasonalHomeHeader))
              .artwork,
          'assets/images/seasons/${apply ? 'winter' : 'summer'}.jpg',
        );
        expect(plan.calls, 1);
        expect(repo.summaryCalls, 1);
        expect(repo.statsCalls, 0);
      }
      await tester.dragFrom(tester.getCenter(hero), const Offset(-150, 0));
      await pumpHomeTransitions(tester);
      expect(
        tester
            .widget<SeasonalHomeHeader>(find.byType(SeasonalHomeHeader))
            .artwork,
        'assets/images/seasons/winter.jpg',
      );
      await _tap(tester, 'homeContinueAction');
      router.pop();
      await pumpHomeTransitions(tester);
      expect(repo.summaryCalls, 2);
      expect(repo.statsCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'all Home seasons preserve backend values and have no image load errors',
    (tester) async {
      final plan = AdaptiveFakeRepository();
      final boundary = GlobalKey();
      await _pump(
        tester,
        adaptive: plan,
        boundary: boundary,
        locale: const Locale('vi'),
      );
      final cubit = tester
          .element(find.byType(HomePage))
          .read<HomeSeasonCubit>();
      final rect = tester.getRect(find.byKey(const Key('homeHeroSurface')));
      for (final season in HomeSeason.values) {
        await tester.runAsync(() async {
          await cubit.apply(season);
        });
        await pumpHomeTransitions(tester);
        expect(tester.getRect(find.byKey(const Key('homeHeroSurface'))), rect);
        _expectFloatingPlan(tester);
        final art = tester.widget<Image>(
          find.byKey(ValueKey('assets/images/seasons/${season.name}.jpg')),
        );
        expect(art.excludeFromSemantics, isTrue);
        expect(art.image, isA<ResizeImage>());
        expect(find.text('5 / 20 phút'), findsOneWidget);
        expect(
          tester
              .widget<LinearProgressIndicator>(
                find.byKey(const Key('homePlanProgress')),
              )
              .value,
          closeTo(.2778, .0001),
        );
        await _capture(tester, boundary, 'season-${season.name}-home');
        expect(tester.takeException(), isNull);
      }
      expect(plan.calls, 1);
    },
  );
  for (final (width, scale, locale, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 1.6, 'vi', false),
    (720.0, 1.6, 'en', true),
  ]) {
    testWidgets(
      'Home cold load preserves plan and rhythm frames $width/$scale',
      (tester) async {
        final progress = ProgressFake()..pendingSummary = Completer();
        final repo = _Repository()..pendingSummary = Completer();
        final pendingPlan = Completer<Result<TodayPlan>>();
        final adaptive = AdaptiveFakeRepository()
          ..onLoad = () => pendingPlan.future;
        await _pump(
          tester,
          repo: repo,
          progress: progress,
          adaptive: adaptive,
          settle: false,
          size: Size(width, 844),
          scale: scale,
          locale: Locale(locale),
          dark: dark,
        );
        final hero = find.byKey(const Key('homeHeroSurface'));
        final heroWidth = tester.getSize(hero).width;
        final metrics = find.byKey(const Key('homeJourneyMetrics'));
        final metricWidth = tester.getSize(metrics).width;
        expect(
          find.byKey(const Key('homeMetricLoading-streak')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('homeContinueAction')), findsNothing);
        expect(find.byKey(const Key('homeSuggestionsLoading')), findsNothing);
        expect(find.byKey(const Key('homeSuggestions')), findsOneWidget);
        progress.pendingSummary!.complete(
          const Result.success(
            LearningProgressSummary(streak: 7, todayMinutes: 24),
          ),
        );
        repo.pendingSummary!.complete(Result.success(repo.summary));
        await tester.pump();
        await tester.pump();
        expect(
          find.byKey(const Key('homeMetricValue-minutes')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('homeMetricLoading-minutes')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('homePlanProgressLoading')),
          findsOneWidget,
        );
        pendingPlan.complete(adaptive.result);
        await pumpHomeTransitions(tester);
        expect(find.byKey(const Key('homeOverviewLoading')), findsNothing);
        expect(find.byKey(const Key('homeContinueCard')), findsOneWidget);
        expect(tester.getSize(hero).width, heroWidth);
        expect(tester.getSize(metrics).width, metricWidth);
        expect(find.byKey(const Key('homeMasteryProgress')), findsNothing);
        expect(progress.summaryCalls, 1);
        expect(progress.profileCalls, 0);
        expect(progress.historyCalls, isEmpty);
        expect(progress.milestoneCalls, 0);
        expect(repo.statsCalls, 0);
        expect(repo.summaryCalls, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final language in ['en', 'vi']) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'Journey balances two app-wide rhythm cards at $language/$scale',
        (tester) async {
          final boundary = GlobalKey();
          await _pump(
            tester,
            locale: Locale(language),
            size: Size(scale == 1 ? 390 : 320, 844),
            scale: scale,
            boundary: boundary,
          );
          final metrics = _homeMetrics();
          await tester.ensureVisible(metrics.last);
          await pumpHomeTransitions(tester);
          expect(metrics, findsNWidgets(2));
          final group = find.byKey(const Key('homeJourneyMetrics'));
          final surfaces = tester
              .widgetList<NexLingoCard>(
                find.descendant(of: group, matching: find.byType(NexLingoCard)),
              )
              .toList();
          expect(surfaces, hasLength(2));
          expect(surfaces.map((card) => card.color).toSet(), hasLength(2));
          expect(
            find.descendant(
              of: group,
              matching: find.byKey(const Key('homeMetricArt-minutes')),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: group,
              matching: find.byKey(const Key('homeMetricArt-streak')),
            ),
            findsOneWidget,
          );
          final first = tester.getRect(metrics.first);
          final last = tester.getRect(metrics.last);
          for (final id in ['streak', 'minutes']) {
            final art = tester.getRect(find.byKey(Key('homeMetricArt-$id')));
            final value = tester.getRect(
              find.byKey(Key('homeMetricValue-$id')),
            );
            expect(art.right, lessThan(value.left));
            final card = tester.getRect(find.byKey(Key('homeMetric-$id')));
            if (scale == 1) {
              final label = tester.getRect(
                find.byKey(Key('homeMetricLabel-$id')),
              );
              expect(value.left, closeTo(label.left, .01));
              expect(value.bottom, lessThanOrEqualTo(label.top));
              expect(
                art.center.dy,
                closeTo((value.top + label.bottom) / 2, .01),
              );
            } else {
              expect(art.center.dy, closeTo(value.center.dy, .01));
              expect(
                (art.left + value.right) / 2,
                closeTo(card.center.dx, .01),
              );
            }
          }
          expect(first.width, closeTo(last.width, .01));
          expect(first.top, last.top);
          expect(first.right, lessThan(last.left));
          _expectStatsTextFits(tester);
          await _capture(tester, boundary, 'journey-$language-$scale');
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  testWidgets(
    'compact Home header follows identity updates without fetching avatars',
    (tester) async {
      final cache = installNetworkImageCache();
      late SessionBloc session;
      await _pump(
        tester,
        onSession: (value) => session = value,
        user: const AuthenticatedUser(
          id: 'u',
          fullName: 'Mina',
          email: '',
          avatarUrl: 'https://images.example.test/avatar-v1.png',
        ),
      );
      expect(find.byType(AppAvatar), findsNothing);
      expect(find.text('Mina'), findsOneWidget);
      final name = tester.widget<Text>(find.byKey(const Key('homeUserName')));
      expect(name.maxLines, 1);
      expect(
        name.style?.fontSize,
        AppTheme.light().textTheme.titleSmall?.fontSize,
      );
      session.add(
        const SessionUserUpdated(
          AuthenticatedUser(
            id: 'u',
            fullName: 'Alex',
            email: '',
            avatarUrl: 'https://images.example.test/avatar-v2.png',
          ),
        ),
      );
      await pumpHomeTransitions(tester);
      expect(find.byType(AppAvatar), findsNothing);
      expect(find.text('Alex'), findsOneWidget);
      expect(cache.requests, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  for (final (width, height) in [
    (320.0, 568.0),
    (360.0, 780.0),
    (390.0, 844.0),
    (430.0, 932.0),
    (600.0, 960.0),
    (1024.0, 768.0),
  ]) {
    for (final scale in [1.0, 1.3, 1.6, 2.0]) {
      testWidgets(
        'daily-plan Home $width/$scale retains content and usable CTA',
        (tester) async {
          final boundary = GlobalKey();
          final repo = _Repository();
          final router = await _pump(
            tester,
            repo: repo,
            size: Size(width, height),
            scale: scale,
            boundary: boundary,
            reducedMotion: false,
            dark: width == 430,
          );
          expect(find.byType(NexLingoMascot), findsNothing);
          final home = tester.element(find.byType(HomePage));
          final title = tester.getRect(find.byKey(const Key('homeHeroTitle')));
          final action = tester.getRect(
            find.byKey(const Key('homePlanAction')),
          );
          expect(title.overlaps(action), isFalse);
          _expectReadableText(tester, find.byKey(const Key('homeHeroSurface')));
          if (width == 360 && scale == 1) {
            await _tap(tester, 'appShellNavItem-2');
            await _tap(tester, 'appShellNavItem-0');
            expect(tester.element(find.byType(HomePage)), same(home));
          }
          repo.stats = const VocabularyStats(totalXp: 771, currentStreak: 7);
          await tester
              .widget<RefreshIndicator>(find.byType(RefreshIndicator))
              .onRefresh();
          await pumpHomeTransitions(tester);
          expect(find.text('771\nVocabulary XP'), findsNothing);
          expect(tester.element(find.byType(HomePage)), same(home));
          await _capture(
            tester,
            boundary,
            'daily-plan-${width.toInt()}-$scale',
          );
          await tester.ensureVisible(find.byKey(const Key('homeHeroSurface')));
          await pumpHomeTransitions(tester);
          await _capture(
            tester,
            boundary,
            'daily-plan-${width.toInt()}-$scale-card',
          );
          await _tap(tester, 'homePlanAction');
          expect(find.text(AppRoutes.todayPlan), findsOneWidget);
          router.pop();
          await pumpHomeTransitions(tester);
          expect(tester.element(find.byType(HomePage)), same(home));
          expect(repo.reviews, isEmpty);
          expect(repo.games, isEmpty);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  setUpAll(() async {
    final configFile = File('.dart_tool/package_config.json');
    final config =
        jsonDecode(configFile.readAsStringSync()) as Map<String, dynamic>;
    final packages = (config['packages'] as List).cast<Map<String, dynamic>>();
    final fonts = flutterMaterialFontsUri(
      configFile.absolute.uri,
      packages.firstWhere((p) => p['name'] == 'flutter')['rootUri'] as String,
    );
    final roboto = FontLoader('Roboto');
    for (final name in [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
    ]) {
      roboto.addFont(
        Future.value(
          ByteData.sublistView(
            File.fromUri(fonts.resolve(name)).readAsBytesSync(),
          ),
        ),
      );
    }
    await roboto.load();
    await (FontLoader('MaterialIcons')..addFont(
          Future.value(
            ByteData.sublistView(
              File.fromUri(
                fonts.resolve('MaterialIcons-Regular.otf'),
              ).readAsBytesSync(),
            ),
          ),
        ))
        .load();
  });

  testWidgets(
    'Home uses real identity and progress on an opaque white canvas',
    (tester) async {
      final repo = _Repository();
      await _pump(tester, repo: repo);
      expect(find.byKey(const Key('homeGreetingText')), findsOneWidget);
      expect(find.text('Mina Tran'), findsOneWidget);
      expect(find.byKey(const Key('homeProfileAction')), findsNothing);
      expect(find.byKey(const Key('homeUpgradeAction')), findsOneWidget);
      expect(find.text('770\nVocabulary XP'), findsNothing);
      expect(find.text('Day streak'), findsOneWidget);
      expect(find.text('Review 5 words today'), findsNothing);
      expect(repo.statsCalls, 0);
      expect(repo.summaryCalls, 1);
      expect(repo.searches, isEmpty);
      expect(repo.games, isEmpty);
      final theme = Theme.of(tester.element(find.byType(HomePage)));
      expect(theme.scaffoldBackgroundColor, Colors.white);
      expect(find.byType(NexLingoMascot), findsNothing);
      expect(find.byKey(const Key('homeMasteryProgress')), findsNothing);
      final hero = tester.widget<NexLingoCard>(
        find.byKey(const Key('homeHeroSurface')),
      );
      expect(
        hero.color,
        Color.alphaBlend(
          theme.colorScheme.primary.withValues(alpha: .13),
          theme.colorScheme.surface,
        ),
      );
      final planButton = tester.widget<FilledButton>(
        find.byKey(const Key('homePlanAction')),
      );
      expect(
        planButton.style!.backgroundColor!.resolve({}),
        theme.colorScheme.primary,
      );
      expect(
        planButton.style!.foregroundColor!.resolve({}),
        theme.colorScheme.onPrimary,
      );
      expect(
        find.byKey(const ValueKey('assets/images/seasons/summer.jpg')),
        findsOneWidget,
      );
      final foreground = tester
          .widget<Text>(find.byKey(const Key('homeHeroTitle')))
          .style!
          .color!;
      final backdrop =
          tester
                  .widget<DecoratedBox>(
                    find.byKey(const Key('homePlanBackdrop')),
                  )
                  .decoration
              as BoxDecoration;
      expect(backdrop.image, isNotNull);
      expect(backdrop.image!.image, isA<ResizeImage>());
      expect(
        (backdrop.image!.image as ResizeImage).imageProvider,
        const AssetImage('assets/images/home_study_nook.png'),
      );
      expect(backdrop.image!.fit, BoxFit.fitWidth);
      for (final color in [backdrop.color!]) {
        final luminances = [
          color.computeLuminance(),
          foreground.computeLuminance(),
        ]..sort();
        expect(
          (luminances.last + .05) / (luminances.first + .05),
          greaterThanOrEqualTo(4.5),
          reason: 'Daily plan fallback surface retains AA text contrast.',
        );
      }
      expect(find.textContaining('Premium'), findsNothing);
      expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isFalse);
      final notification = tester.widget<IconButton>(
        find.byKey(const Key('homeNotifications')),
      );
      expect(notification.onPressed, isNotNull);
      expect(notification.tooltip, 'Notifications');
      expect(
        tester
            .widget<Text>(find.byKey(const Key('homeMetricValue-streak')))
            .data,
        '7',
      );
      expect(
        tester
            .widget<Text>(find.byKey(const Key('homeMetricValue-minutes')))
            .data,
        '24',
      );
    },
  );

  for (final value in <int?>[null, 0, 7, 999999]) {
    testWidgets('rhythm renders missing and returned values honestly: $value', (
      tester,
    ) async {
      final progress = ProgressFake()
        ..overview = LearningProgressSummary(
          streak: value,
          todayMinutes: value,
        );
      final repo = _Repository();
      await _pump(tester, repo: repo, progress: progress);
      final expected = value == null
          ? '\u2014'
          : value == 999999
          ? '1M'
          : '$value';
      for (final id in ['streak', 'minutes']) {
        expect(
          tester.widget<Text>(find.byKey(Key('homeMetricValue-$id'))).data,
          expected,
        );
      }
      expect(repo.statsCalls, 0);
      expect(progress.summaryCalls, 1);
      expect(_homeMetrics(), findsNWidgets(2));
      expect(find.byKey(const Key('homeMasteryProgress')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (name, completed, empty) in [
    ('completed', true, false),
    ('empty', false, true),
  ]) {
    for (final (width, scale, language, dark) in [
      (390.0, 1.0, 'vi', false),
      (320.0, 2.0, 'vi', false),
      (430.0, 1.6, 'en', true),
    ]) {
      testWidgets('refined plan $name fits $width/$scale/$language', (
        tester,
      ) async {
        final plan = AdaptiveFakeRepository()
          ..result = Result.success(
            TodayPlan(
              date: DateTime(2026, 10, 13),
              timezone: 'Asia/Ho_Chi_Minh',
              isCompleted: completed,
              activities: empty ? [] : fixturePlan().activities,
              budgetMinutes: 20,
              completedMinutes: completed ? 20 : 0,
              progressPercent: completed ? 100 : 0,
            ),
          );
        final boundary = GlobalKey();
        final router = await _pump(
          tester,
          adaptive: plan,
          size: Size(width, 844),
          scale: scale,
          locale: Locale(language),
          dark: dark,
          realFont: true,
          boundary: boundary,
        );
        final surface = find.byKey(const Key('homeHeroSurface'));
        _expectFloatingPlan(tester);
        final card = tester.widget<NexLingoCard>(surface);
        expect(card.borderRadius, BorderRadius.circular(AppRadius.x2Large));
        expect(card.level, NexLingoCardLevel.featured);
        final backdrop = tester.widget<DecoratedBox>(
          find.byKey(const Key('homePlanBackdrop')),
        );
        expect(
          (backdrop.decoration as BoxDecoration).image?.image,
          isA<ResizeImage>(),
        );
        expect(
          find.descendant(of: surface, matching: find.byType(NexLingoCard)),
          findsNothing,
        );
        final l = AppLocalizations.of(tester.element(surface));
        expect(
          find.text(
            completed ? l.todayPlanCompletedBody : l.todayPlanEmptyBody,
          ),
          findsOneWidget,
        );
        _expectReadableText(tester, surface);
        final action = find.byKey(const Key('homePlanAction'));
        expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
        if (scale == 1) {
          expect(tester.getSize(surface).height, lessThanOrEqualTo(240));
        }
        await tester.ensureVisible(surface);
        await pumpHomeTransitions(tester);
        await _capture(
          tester,
          boundary,
          'refined-plan-$name-$width-$scale-$language',
        );
        await _tap(tester, 'homePlanAction');
        expect(router.state.uri.path, AppRoutes.todayPlan);
        expect(plan.calls, 1);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('empty and inconsistent summary never create progress percent', (
    tester,
  ) async {
    for (final summary in [
      const VocabularySummary(total: 0, masteredCount: 0, dueTodayCount: 0),
      const VocabularySummary(total: 2, masteredCount: 3),
    ]) {
      await _pump(tester, repo: _Repository()..summary = summary);
      expect(find.byKey(const Key('homeMasteryProgress')), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('long names and compact returned numbers fit narrow Home', (
    tester,
  ) async {
    await _pump(
      tester,
      size: const Size(320, 568),
      scale: 1.6,
      user: const AuthenticatedUser(
        id: 'long-name',
        fullName: 'Alexanderthelongestname Nguyen Minh Anh',
        email: 'long@example.test',
      ),
      progress: ProgressFake()
        ..overview = const LearningProgressSummary(
          streak: 1234,
          todayMinutes: 9999999,
        ),
    );
    await tester.ensureVisible(find.text('10M'));
    await pumpHomeTransitions(tester);
    expect(find.text('10M').hitTestable(), findsOneWidget);
    _expectStatsTextFits(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('header uses compact real name without avatar or email', (
    tester,
  ) async {
    for (final (name, email) in [
      ('Mina Tran', 'learner@example.test'),
      ('', 'learner@example.test'),
      ('', ''),
    ]) {
      await _pump(
        tester,
        user: AuthenticatedUser(id: 'u', fullName: name, email: email),
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('homeUserName'))).data,
        name.isEmpty ? 'NexLingo' : name,
      );
      if (email.isNotEmpty) expect(find.text(email), findsNothing);
      expect(find.byKey(const Key('homeGreetingText')), findsOneWidget);
      expect(find.byKey(const Key('homeAvatar')), findsNothing);
      expect(find.byKey(const Key('homeUpgradeAction')), findsOneWidget);
    }
  });

  testWidgets('cold Home shows rhythm before review settles', (tester) async {
    final repo = _Repository()..pendingSummary = Completer();
    await _pump(tester, repo: repo, settle: false);
    expect(find.byKey(const Key('homeMetricValue-streak')), findsOneWidget);
    expect(find.byKey(const Key('homeSuggestions')), findsOneWidget);
    expect(find.byKey(const Key('homeSuggestionsLoading')), findsNothing);
    expect(find.byKey(const Key('homePracticeAction')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    repo.pendingSummary!.complete(Result.success(repo.summary));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('rhythm retry commits a complete Home refresh', (tester) async {
    final progress = ProgressFake()..summaryFailure = progressNetworkFailure;
    final repo = _Repository();
    await _pump(
      tester,
      repo: repo,
      progress: progress,
      adaptive: _reviewOnlyPlan(),
    );
    expect(find.text('Review 5 words today'), findsOneWidget);
    progress.summaryFailure = null;
    expect(find.byKey(const Key('appNotificationActionButton')), findsNothing);
    await tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh();
    await tester.pumpAndSettle();
    expect(progress.summaryCalls, 2);
    expect(repo.summaryCalls, 2);
    expect(repo.statsCalls, 0);
  });

  testWidgets(
    'summary error has no banner action and page refresh restores review',
    (tester) async {
      final repo = _Repository()..failSummary = true;
      await _pump(tester, repo: repo, adaptive: _reviewOnlyPlan());
      expect(find.byKey(const Key('homeContinueCard')), findsOneWidget);
      expect(find.text('No words due for review'), findsNothing);
      expect(find.text("Today's plan completed"), findsNothing);
      expect(find.text('770\nVocabulary XP'), findsNothing);
      expect(find.byKey(const Key('homeMasteryProgress')), findsNothing);
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      repo.failSummary = false;
      expect(
        find.byKey(const Key('appNotificationActionButton')),
        findsNothing,
      );
      await tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await tester.pumpAndSettle();
      expect(repo.summaryCalls, 2);
      expect(repo.statsCalls, 0);
      await _tap(tester, 'homeContinueAction');
      expect(find.text(AppRoutes.vocabularyReview), findsOneWidget);
    },
  );

  for (final (key, path) in [
    ('homePlanAction', AppRoutes.todayPlan),
    ('homeRecommendationAction', AppRoutes.vocabularyReview),
    ('homeQuick-pronunciation', AppRoutes.pronunciationList),
    ('homeQuick-speaking', AppRoutes.speaking),
    ('homeUpgradeAction', AppRoutes.premium),
    ('appShellNavItem-3', AppRoutes.progress),
    ('appShellNavItem-1', AppRoutes.roadmap),
    ('homeContinueAction', AppRoutes.pronunciationIpaDetail(17)),
  ]) {
    testWidgets('$key navigates to $path', (tester) async {
      await _pump(tester);
      await _tap(tester, key);
      expect(find.text(path), findsOneWidget);
    });
  }

  testWidgets('zero and unknown due counts retain a truthful contextual card', (
    tester,
  ) async {
    for (final due in <int?>[0, null]) {
      final repo = _Repository()
        ..summary = VocabularySummary(dueTodayCount: due);
      final router = await _pump(
        tester,
        repo: repo,
        adaptive: _reviewOnlyPlan(),
      );
      expect(find.byKey(const Key('homeContinueSection')), findsOneWidget);
      expect(find.byKey(const Key('homeContinueCard')), findsOneWidget);
      expect(find.byKey(const Key('homeContinueArtwork')), findsOneWidget);
      expect(find.text("Today's plan completed"), findsNothing);
      expect(
        find.text('No words due for review'),
        due == 0 ? findsOneWidget : findsNothing,
      );
      if (due == 0) {
        final action = find.byKey(const Key('homeContinueAction'));
        expect(
          find.descendant(of: action, matching: find.text('Discover')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: action, matching: find.byType(Icon)),
          findsNothing,
        );
      }
      expect(find.byKey(const Key('homeSuggestions')), findsOneWidget);
      await _tap(tester, 'homeContinueAction');
      expect(
        router.state.uri.path,
        due == 0 ? AppRoutes.vocabularyWords : AppRoutes.todayPlan,
      );
    }
  });

  testWidgets(
    'three quick cards stay equal and open catalog without due words',
    (tester) async {
      final repo = _Repository()
        ..summary = const VocabularySummary(dueTodayCount: 0);
      final router = await _pump(tester, repo: repo, scale: 1.6);
      expect(find.byKey(const Key('homePracticeAction')), findsNothing);
      expect(find.text('Recommended for you'), findsOneWidget);
      expect(
        tester.getRect(find.byKey(const Key('homeSuggestionsTitle'))).bottom,
        lessThan(tester.getRect(find.byKey(const Key('homeSuggestions'))).top),
      );
      await _selectSuggestion(tester, _suggestionKeys.first);
      final first = tester.getSize(find.byKey(Key(_suggestionKeys.first)));
      for (final key in _suggestionKeys) {
        await _selectSuggestion(tester, key);
        final card = find.byKey(Key(key));
        expect(tester.getSize(card), first);
        await tester.ensureVisible(card);
        await pumpHomeTransitions(tester);
        expect(card.hitTestable(), findsOneWidget);
      }
      await _tap(tester, 'homeRecommendationAction');
      expect(router.state.uri.path, AppRoutes.vocabularyWords);
      expect(repo.reviews, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'return refreshes rhythm, review and shared plan without mutations',
    (tester) async {
      final repo = _Repository();
      final progress = ProgressFake();
      final adaptive = AdaptiveFakeRepository();
      final router = await _pump(
        tester,
        repo: repo,
        progress: progress,
        adaptive: adaptive,
      );
      await _tap(tester, 'homeContinueAction');
      progress.overview = const LearningProgressSummary(
        streak: 8,
        todayMinutes: 30,
      );
      router.pop();
      await pumpHomeTransitions(tester);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('homeMetricValue-minutes')))
            .data,
        '30',
      );
      expect(progress.summaryCalls, 2);
      expect(repo.summaryCalls, 2);
      expect(repo.statsCalls, 0);
      expect(adaptive.calls, 2);
      expect(repo.games, isEmpty);
      expect(repo.reviews, isEmpty);
    },
  );

  testWidgets('refresh retains content and coalesces pending summary reads', (
    tester,
  ) async {
    final repo = _Repository();
    final progress = ProgressFake()
      ..overview = const LearningProgressSummary(streak: 7, todayMinutes: 24);
    await _pump(
      tester,
      repo: repo,
      progress: progress,
      adaptive: _reviewOnlyPlan(),
    );
    progress.pendingSummary = Completer();
    repo.pendingSummary = Completer();
    final refresh = tester.widget<RefreshIndicator>(
      find.byType(RefreshIndicator),
    );
    final first = refresh.onRefresh();
    final second = refresh.onRefresh();
    await tester.pump();
    expect(progress.summaryCalls, 2);
    expect(repo.summaryCalls, 2);
    expect(find.text('Review 5 words today'), findsOneWidget);
    expect(find.byKey(const Key('homeFocusLoading')), findsNothing);
    expect(
      tester
          .widget<Text>(find.byKey(const Key('homeMetricValue-minutes')))
          .data,
      '24',
    );
    progress.pendingSummary!.complete(
      const Result.success(
        LearningProgressSummary(streak: 8, todayMinutes: 45),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(
      tester
          .widget<Text>(find.byKey(const Key('homeMetricValue-minutes')))
          .data,
      '45',
    );
    repo.pendingSummary!.complete(
      const Result.success(VocabularySummary(dueTodayCount: 6)),
    );
    await first;
    await second;
    await pumpHomeTransitions(tester);
    expect(
      tester
          .widget<Text>(find.byKey(const Key('homeMetricValue-minutes')))
          .data,
      '45',
    );
    expect(find.text('Review 6 words today'), findsOneWidget);
  });

  testWidgets('resume reads only when Home is visible', (tester) async {
    final repo = _Repository();
    final router = await _pump(tester, repo: repo);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpHomeTransitions(tester);
    expect(repo.statsCalls, 0);
    await _tap(tester, 'homeContinueAction');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpHomeTransitions(tester);
    expect(repo.statsCalls, 0);
    router.go(AppRoutes.home);
    await pumpHomeTransitions(tester);
    expect(repo.summaryCalls, 3);
  });

  testWidgets('account-keyed Home ignores previous account delayed stats', (
    tester,
  ) async {
    final oldStats = Completer<Result<LearningProgressSummary>>();
    final progress = ProgressFake()..pendingSummary = oldStats;
    late SessionBloc session;
    await _pump(
      tester,
      progress: progress,
      settle: false,
      onSession: (value) => session = value,
    );
    final oldSeason = tester
        .element(find.byType(HomePage))
        .read<HomeSeasonCubit>();
    await tester.runAsync(() async {
      await oldSeason.load();
      await oldSeason.apply(HomeSeason.winter);
    });
    await pumpHomeTransitions(tester);
    const nextUser = AuthenticatedUser(
      id: 'u2',
      fullName: 'Next Learner',
      email: 'next@example.test',
    );
    final cache = SharedPreferencesAccountSetupCache(
      await SharedPreferences.getInstance(),
    );
    await _acknowledge(cache, nextUser);
    progress.pendingSummary = null;
    progress.overview = const LearningProgressSummary(
      streak: 3,
      todayMinutes: 123,
    );
    session.add(const SessionAuthenticatedDetected(nextUser));
    await pumpHomeTransitions(tester);
    final nextSeason = tester
        .element(find.byType(HomePage))
        .read<HomeSeasonCubit>();
    await tester.runAsync(nextSeason.load);
    expect(oldSeason.isClosed, isTrue);
    expect(nextSeason.state.season, HomeSeason.summer);
    expect(find.text('Next Learner'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const Key('homeMetricValue-minutes')))
          .data,
      '123',
    );
    oldStats.complete(
      const Result.success(LearningProgressSummary(todayMinutes: 999)),
    );
    await pumpHomeTransitions(tester);
    expect(find.text('999'), findsNothing);
    expect(
      tester
          .widget<Text>(find.byKey(const Key('homeMetricValue-minutes')))
          .data,
      '123',
    );
  });

  testWidgets(
    'compact daily CTA and contextual continuation retain real actions',
    (tester) async {
      final boundary = GlobalKey();
      await _pump(
        tester,
        locale: const Locale('vi'),
        realFont: true,
        boundary: boundary,
      );
      await _capture(tester, boundary, 'home-plan-compact-vi');
      final hero = tester.getRect(find.byKey(const Key('homeHeroSurface')));
      final header = tester.getRect(find.byKey(const Key('homeHeader')));
      expect(hero.right, closeTo(header.right, .01));
      expect(hero.left, closeTo(header.left, .01));
      final cta = tester.getRect(find.byKey(const Key('homePlanAction')));
      final controls = tester.getRect(
        find.byKey(const Key('homePlanControls')),
      );
      final description = tester.getRect(
        find.byKey(const Key('homePlanDescription')),
      );
      final topics = find.byKey(const Key('homePlanTopics'));
      final contentBottom = topics.evaluate().isEmpty
          ? description.bottom
          : tester.getRect(topics).bottom;
      expect(controls.top - contentBottom, inInclusiveRange(8, 24));
      final ring = tester.getRect(find.byKey(const Key('homePlanProgress')));
      final section = tester.getRect(
        find.byKey(const Key('homeContinueSection')),
      );
      expect(hero.height, lessThanOrEqualTo(280));
      final metrics = tester.getRect(
        find.byKey(const Key('homeJourneyMetrics')),
      );
      expect(metrics.top - hero.bottom, closeTo(16, .01));
      expect(section.top - metrics.bottom, closeTo(20, .01));
      expect(ring.left - hero.left, closeTo(16, .01));
      expect(cta.left - ring.right, closeTo(16, .01));
      expect(ring.center.dy, inInclusiveRange(cta.top, cta.bottom));
      expect(find.text('5 / 20 phút'), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byKey(const Key('homePlanProgress')),
            )
            .value,
        closeTo(.2778, .0001),
      );
      expect(find.text('2/3'), findsNothing);
      expect(cta.width, lessThan(hero.width * .5));
      expect(hero.right - cta.right, closeTo(16, .01));
      final colors = Theme.of(
        tester.element(find.byType(HomePage)),
      ).colorScheme;
      final style = tester
          .widget<FilledButton>(find.byKey(const Key('homePlanAction')))
          .style!;
      expect(style.backgroundColor!.resolve({}), colors.primary);
      expect(style.foregroundColor!.resolve({}), colors.onPrimary);
      expect(style.minimumSize!.resolve({})!.height, 32);
      expect(cta.height, greaterThanOrEqualTo(48));
      final action = find.byKey(const Key('homeContinueAction'));
      await tester.ensureVisible(action);
      await pumpHomeTransitions(tester);
      expect(action.hitTestable(), findsOneWidget);
      expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
      expect(find.byKey(const Key('homeSearchAction')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final width in [360.0, 390.0]) {
    testWidgets('review card keeps artwork, copy and action inline at $width', (
      tester,
    ) async {
      await _pump(
        tester,
        size: Size(width, 844),
        locale: const Locale('vi'),
        adaptive: _reviewOnlyPlan(),
      );
      final action = find.byKey(const Key('homeContinueAction'));
      await tester.ensureVisible(action);
      await pumpHomeTransitions(tester);
      final card = tester.getRect(find.byKey(const Key('homeContinueCard')));
      final artwork = tester.getRect(
        find.byKey(const Key('homeContinueArtwork')),
      );
      final title = tester.getRect(find.byKey(const Key('homeContinueTitle')));
      final button = tester.getRect(action);
      expect(artwork.right, lessThan(title.left));
      expect(title.right, lessThan(button.left));
      expect(button.center.dy, closeTo(card.center.dy, 1));
      expect(button.right, lessThan(card.right));
      expect(button.height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'review action stays within card with large text on small screen',
    (tester) async {
      await _pump(
        tester,
        size: const Size(320, 844),
        scale: 2,
        locale: const Locale('vi'),
        adaptive: _reviewOnlyPlan(),
      );
      final action = find.byKey(const Key('homeContinueAction'));
      await tester.ensureVisible(action);
      await pumpHomeTransitions(tester);
      final card = tester.getRect(find.byKey(const Key('homeContinueCard')));
      final title = tester.getRect(find.byKey(const Key('homeContinueTitle')));
      final button = tester.getRect(action);
      expect(button.top, greaterThan(title.bottom));
      expect(button.right, lessThan(card.right));
      expect(button.bottom, lessThan(card.bottom));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'full-bleed header starts behind status bar; controls respect safe area',
    (tester) async {
      const insets = FakeViewPadding(top: 44, bottom: 34);
      tester.view.padding = insets;
      tester.view.viewPadding = insets;
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      final boundary = GlobalKey();
      await _pump(tester, boundary: boundary);
      expect(tester.getRect(find.byKey(const Key('homeScroll'))).top, 0);
      expect(
        tester.getRect(find.byKey(const Key('homeHeader'))).top,
        greaterThanOrEqualTo(44),
      );
      final scene = tester.getRect(find.byKey(const Key('homeScenicHeader')));
      expect(scene.topLeft, Offset.zero);
      expect(scene.width, 390);
      expect(
        tester.getRect(find.byKey(const Key('homeHeroSurface'))).top,
        lessThan(scene.bottom),
      );
      _expectFloatingPlan(tester);
      final notification = find.byKey(const Key('homeNotifications'));
      final bellStyle = IconButtonTheme.of(tester.element(notification)).style!;
      expect(bellStyle.backgroundColor!.resolve({}), AppColors.white);
      expect(bellStyle.foregroundColor!.resolve({}), AppColors.primaryDark);
      expect(bellStyle.shape!.resolve({}), isA<CircleBorder>());
      final bellSurface = tester.getRect(
        find
            .descendant(of: notification, matching: find.byType(Material))
            .first,
      );
      final proSurface = tester.getRect(
        find
            .descendant(
              of: find.byKey(const Key('homeUpgradeAction')),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(bellSurface.height, AppMetrics.homeCompactButtonHeight);
      expect(bellSurface.height, proSurface.height);
      expect(bellSurface.width, bellSurface.height);
      expect(bellSurface.center.dy, proSurface.center.dy);
      expect(notification.hitTestable(), findsOneWidget);
      expect(
        tester.getSize(notification).shortestSide,
        greaterThanOrEqualTo(44),
      );
      expect(tester.takeException(), isNull);
      await _capture(tester, boundary, 'home-bell-compact');
    },
  );

  testWidgets('review action semantics identify a named button', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await _pump(tester, adaptive: _reviewOnlyPlan());
      await tester.ensureVisible(find.byKey(const Key('homeContinueAction')));
      await pumpHomeTransitions(tester);
      final data = tester
          .getSemantics(find.byKey(const Key('homeContinueAction')))
          .getSemanticsData();
      expect(data.label, contains('Review now'));
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.flagsCollection.isFocused, isNot(ui.Tristate.none));
      expect(data.hasAction(ui.SemanticsAction.tap), isTrue);
      expect(data.hasAction(ui.SemanticsAction.focus), isTrue);
    } finally {
      semantics.dispose();
    }
  });

  for (final (top, side, dpr) in [
    (24.0, 0.0, 1.0),
    (44.0, 0.0, 2.0),
    (59.0, 18.0, 3.0),
  ]) {
    testWidgets('seasonal status region follows scroll and cutouts $top/$dpr', (
      tester,
    ) async {
      final insets = FakeViewPadding(
        top: top * dpr,
        left: side * dpr,
        right: side * dpr,
        bottom: 24 * dpr,
      );
      tester.view.padding = insets;
      tester.view.viewPadding = insets;
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      final boundary = GlobalKey();
      final router = await _pump(
        tester,
        size: const Size(390, 650),
        dpr: dpr,
        dark: true,
        boundary: boundary,
        locale: const Locale('vi'),
      );
      final scene = find.byKey(const Key('homeScenicHeader'));
      final rect = tester.getRect(scene);
      expect(rect.topLeft, Offset.zero);
      expect(rect.width, 390);
      final identity = tester.getRect(find.byKey(const Key('homeHeader')));
      expect(identity.top, greaterThanOrEqualTo(top));
      expect(identity.left, greaterThanOrEqualTo(side));
      expect(identity.right, lessThanOrEqualTo(390 - side));
      _expectFloatingPlan(tester);
      final image = find.descendant(of: scene, matching: find.byType(Image));
      expect(tester.getRect(image), rect);
      expect(
        (tester.widget<Image>(image).image as ResizeImage).width,
        lessThanOrEqualTo(1536),
      );
      SystemUiOverlayStyle? statusStyle() => tester
          .binding
          .renderViews
          .first
          .debugLayer!
          .find<SystemUiOverlayStyle>(Offset(195 * dpr, top * dpr / 2));
      expect(statusStyle()?.statusBarColor, Colors.transparent);
      expect(statusStyle()?.statusBarIconBrightness, Brightness.dark);
      final nav = find.byType(AppBottomNavigationBar);
      final navRect = tester.getRect(nav);
      await _capture(tester, boundary, 'season-cutout-$top-$dpr');
      final scroll = tester.state<ScrollableState>(
        find.descendant(
          of: find.byKey(const Key('homeScroll')),
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          ),
        ),
      );
      // The status region follows layout; scenery extends under the plan card.
      final header = find.byType(SeasonalHomeHeader);
      final pastHeader = tester.getRect(header).bottom + 1;
      expect(scroll.position.maxScrollExtent, greaterThanOrEqualTo(pastHeader));
      scroll.position.jumpTo(pastHeader);
      await pumpHomeTransitions(tester);
      expect(tester.getRect(header).bottom, lessThanOrEqualTo(0));
      expect(
        find.byKey(const Key('homePersonalizeAction')).hitTestable(),
        findsNothing,
      );
      expect(statusStyle()?.statusBarIconBrightness, Brightness.light);
      expect(tester.getRect(nav), navRect);
      scroll.position.jumpTo(0);
      await pumpHomeTransitions(tester);
      expect(statusStyle()?.statusBarIconBrightness, Brightness.dark);
      await tester.tap(find.byKey(const Key('homePersonalizeAction')));
      await pumpHomeTransitions(tester);
      expect(router.state.uri.path, AppRoutes.homePersonalization);
      expect(find.byType(HomePage), findsNothing);
      expect(statusStyle()?.systemNavigationBarColor, Colors.transparent);
      expect(statusStyle()?.statusBarIconBrightness, Brightness.light);
      await tester.tap(find.byKey(const Key('homePersonalizationBack')));
      await pumpHomeTransitions(tester);
      expect(router.state.uri.path, AppRoutes.home);
      expect(statusStyle()?.systemNavigationBarColor, Colors.transparent);
      expect(scroll.position.pixels, 0);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (width, height) in [
    (320.0, 568.0),
    (360.0, 780.0),
    (390.0, 844.0),
    (430.0, 932.0),
    (600.0, 960.0),
    (1024.0, 768.0),
  ]) {
    for (final scale in [1.0, 1.3, 1.6, 2.0]) {
      for (final language in ['en', 'vi']) {
        testWidgets(
          'rendered Home $width/$scale/$language scroll and text fit',
          (tester) async {
            final key = GlobalKey();
            await _pump(
              tester,
              size: Size(width, height),
              scale: scale,
              locale: Locale(language),
              boundary: key,
              dark: width == 430,
            );
            final suffix = '${width.toInt()}-$scale-$language';
            final viewport = tester.getRect(
              find.byKey(const Key('homeScroll')),
            );
            final header = tester.getRect(find.byKey(const Key('homeHeader')));
            final notification = tester.getRect(
              find.byKey(const Key('homeNotifications')),
            );
            expect(notification.right, lessThanOrEqualTo(header.right));
            expect(notification.size.shortestSide, greaterThanOrEqualTo(48));
            expect(viewport.top, 0);
            final scenery = tester.getRect(
              find.byKey(const Key('homeScenicHeader')),
            );
            expect(scenery.topLeft, Offset.zero);
            expect(scenery.width, width);
            expect(header.bottom, lessThan(scenery.bottom));
            final palette = tester.getRect(
              find.byKey(const Key('homePersonalizeAction')),
            );
            final navigation = find.byType(AppBottomNavigationBar);
            final navigationRect = tester.getRect(navigation);
            final upgrade = tester.getRect(
              find.byKey(const Key('homeUpgradeAction')),
            );
            expect(upgrade.right, lessThanOrEqualTo(notification.left));
            expect(upgrade.center.dy, closeTo(notification.center.dy, .01));
            final hero = tester.getRect(
              find.byKey(const Key('homeHeroSurface')),
            );
            _expectFloatingPlan(tester);
            final fade = tester.getRect(
              find.byKey(const Key('homeScenicTransition')),
            );
            final continuation = tester.getRect(
              find.byKey(const Key('homeContinueCard')),
            );
            final suggestions = tester.getRect(
              find.byKey(const Key('homeSuggestions')),
            );
            expect(continuation.top, greaterThan(hero.bottom));
            expect(suggestions.top, greaterThan(continuation.bottom));
            await _capture(tester, key, '$suffix-top');
            for (final action in [
              'homePlanAction',
              'homeContinueAction',
              ..._suggestionKeys,
              'homeUpgradeAction',
            ]) {
              await _selectSuggestion(tester, action);
              final target = find.byKey(ValueKey(action));
              await tester.ensureVisible(target);
              await pumpHomeTransitions(tester);
              expect(
                target.hitTestable(),
                findsOneWidget,
                reason: '$suffix: $action reachable',
              );
              expect(
                tester.getSize(target).shortestSide,
                greaterThanOrEqualTo(48),
              );
            }
            for (final surface in [
              'homeHeroSurface',
              'homeContinueCard',
              ..._suggestionKeys,
            ]) {
              await _selectSuggestion(tester, surface);
              _expectReadableText(tester, find.byKey(ValueKey(surface)));
            }
            expect(_homeMetrics(), findsNWidgets(2));
            _expectStatsTextFits(tester);
            final scroll = tester.state<ScrollableState>(
              find.descendant(
                of: find.byKey(const Key('homeScroll')),
                matching: find.byWidgetPredicate(
                  (w) =>
                      w is Scrollable && w.axisDirection == AxisDirection.down,
                ),
              ),
            );
            scroll.position.jumpTo(scroll.position.maxScrollExtent);
            await pumpHomeTransitions(tester);
            expect(scroll.position.extentAfter, lessThan(1));
            expect(
              tester.getRect(find.byKey(const Key('homeHeader'))),
              rectMoreOrLessEquals(
                header.shift(Offset(0, -scroll.position.pixels)),
                epsilon: .01,
              ),
            );
            expect(tester.getRect(navigation), navigationRect);
            expect(
              tester.getRect(find.byKey(const Key('homeHeroSurface'))),
              rectMoreOrLessEquals(
                hero.shift(Offset(0, -scroll.position.pixels)),
                epsilon: .01,
              ),
            );
            expect(
              tester.getRect(find.byKey(const Key('homeScenicTransition'))),
              rectMoreOrLessEquals(
                fade.shift(Offset(0, -scroll.position.pixels)),
                epsilon: .01,
              ),
            );
            if (scroll.position.pixels >= header.bottom) {
              expect(
                find.byKey(const Key('homeNotifications')).hitTestable(),
                findsNothing,
              );
              expect(
                find.byKey(const Key('homeUpgradeAction')).hitTestable(),
                findsNothing,
              );
            }
            expect(
              tester.getRect(find.byKey(const Key('homePersonalizeAction'))),
              rectMoreOrLessEquals(
                palette.shift(Offset(0, -scroll.position.pixels)),
                epsilon: .01,
              ),
            );
            if (scroll.position.pixels >= scenery.height) {
              expect(
                find.byKey(const Key('homePersonalizeAction')).hitTestable(),
                findsNothing,
              );
            }
            expect(
              tester.getRect(find.byKey(const Key('homeScroll'))),
              viewport,
            );
            await _capture(tester, key, '$suffix-bottom');
            final lastMetricText = find
                .descendant(
                  of: _homeMetrics().last,
                  matching: find.byType(RichText),
                )
                .last;
            await tester.ensureVisible(lastMetricText);
            await pumpHomeTransitions(tester);
            expect(lastMetricText.hitTestable(), findsOneWidget);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets('dark large-text Home remains usable', (tester) async {
    final key = GlobalKey();
    await _pump(tester, dark: true, scale: 1.6, boundary: key);
    await _capture(tester, key, 'dark-top');
    await tester.ensureVisible(find.byKey(const Key('homeContinueAction')));
    await pumpHomeTransitions(tester);
    await _capture(tester, key, 'dark-recommendation');
    expect(tester.takeException(), isNull);
  });
}

const _suggestionKeys = [
  'homeRecommendationAction',
  'homeQuick-speaking',
  'homeQuick-pronunciation',
];

void _expectFloatingPlan(WidgetTester tester) {
  final header = tester.getRect(find.byType(SeasonalHomeHeader));
  final scene = tester.getRect(find.byKey(const Key('homeScenicHeader')));
  final plan = tester.getRect(find.byKey(const Key('homeHeroSurface')));
  final palette = tester.getRect(
    find.byKey(const Key('homePersonalizeAction')),
  );
  final stats = tester.getRect(find.byKey(const Key('homeJourneyMetrics')));
  final transition = find.byKey(const Key('homeScenicTransition'));
  final fade = tester.getRect(transition);
  expect(scene.bottom - plan.top, inInclusiveRange(64, 96));
  expect(plan.top, closeTo(header.bottom, .01));
  expect(plan.top - palette.bottom, closeTo(12, .01));
  expect(plan.overlaps(palette), isFalse);
  expect(palette.size.shortestSide, greaterThanOrEqualTo(48));
  final ambient = tester
      .widget<SeasonalArtwork>(find.byType(SeasonalArtwork))
      .ambientRegion
      .shift(scene.topLeft);
  final identity = tester.getRect(find.byKey(const Key('homeHeader')));
  expect(ambient.top - identity.bottom, closeTo(8, .01));
  expect(palette.top - ambient.bottom, closeTo(8, .01));
  final cta = tester.getRect(find.byKey(const Key('homePlanAction')));
  expect(cta.left - plan.left, greaterThanOrEqualTo(16));
  expect(plan.right - cta.right, closeTo(16, .01));
  expect(stats.top - plan.bottom, closeTo(16, .01));
  expect(stats.left, closeTo(plan.left, .01));
  expect(stats.right, closeTo(plan.right, .01));
  expect(fade.bottom, closeTo(scene.bottom, .01));
  expect(fade.left, scene.left);
  expect(fade.right, scene.right);
  expect(fade.top, lessThan(plan.top));
  final gradient =
      (tester.widget<DecoratedBox>(transition).decoration as BoxDecoration)
              .gradient!
          as LinearGradient;
  expect(gradient.begin, Alignment.topCenter);
  expect(gradient.end, Alignment.bottomCenter);
  expect(gradient.colors.first.a, 0);
  expect(
    gradient.colors.last,
    Theme.of(tester.element(find.byType(HomePage))).scaffoldBackgroundColor,
  );
  for (var i = 1; i < gradient.colors.length; i++) {
    expect(gradient.colors[i].a, greaterThan(gradient.colors[i - 1].a));
  }
  expect(
    find.descendant(
      of: find.byKey(const Key('homeScroll')),
      matching: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    ),
    findsOneWidget,
  );
  expect(find.byType(BackdropFilter), findsNothing);
}

void _expectReadableText(WidgetTester tester, Finder surface) {
  for (final element
      in find
          .descendant(of: surface, matching: find.byType(RichText))
          .evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    expect(
      paragraph.didExceedMaxLines,
      isFalse,
      reason: '${paragraph.text.toPlainText()} must remain readable',
    );
    expect(
      paragraph.size.width,
      lessThanOrEqualTo(tester.getSize(surface).width),
    );
  }
}

Finder _homeMetrics() => find.byWidgetPredicate(
  (widget) =>
      widget.key is ValueKey<String> &&
      (widget.key! as ValueKey<String>).value.startsWith('homeMetric-'),
);

void _expectStatsTextFits(WidgetTester tester) {
  for (final metric in _homeMetrics().evaluate()) {
    for (final element
        in find
            .descendant(
              of: find.byWidget(metric.widget),
              matching: find.byType(RichText),
            )
            .evaluate()) {
      final paragraph = element.renderObject! as RenderParagraph;
      expect(
        paragraph.didExceedMaxLines,
        isFalse,
        reason:
            '${metric.widget.key}: ${paragraph.text.toPlainText()} must remain fully readable',
      );
      expect(
        paragraph.size.height,
        lessThanOrEqualTo(tester.getSize(find.byWidget(metric.widget)).height),
      );
    }
  }
}

Future<void> _tap(WidgetTester tester, String key) async {
  await _selectSuggestion(tester, key);
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await pumpHomeTransitions(tester);
  await tester.tap(finder);
  await pumpHomeTransitions(tester);
}

Future<void> _selectSuggestion(WidgetTester tester, String key) async {
  if (!_suggestionKeys.contains(key)) return;
  final pager = find.descendant(
    of: find.byType(HomeQuickActions),
    matching: find.byType(PageView),
  );
  await tester.ensureVisible(pager);
  final controller = tester.widget<PageView>(pager).controller!;
  final current = controller.page!.round();
  controller.jumpToPage(
    current - current % _suggestionKeys.length + _suggestionKeys.indexOf(key),
  );
  await pumpHomeTransitions(tester);
}

Future<GoRouter> _pump(
  WidgetTester tester, {
  _Repository? repo,
  ProgressFake? progress,
  AdaptiveFakeRepository? adaptive,
  NotificationCubit? notifications,
  bool showCoursesPromo = false,
  Size size = const Size(390, 844),
  double dpr = 1,
  double scale = 1,
  Locale locale = const Locale('en'),
  bool dark = false,
  bool settle = true,
  // Retain coverage of the reversible Continue flow; shipping visibility is
  // separately exercised with showContinueLearning: false below.
  bool showContinueLearning = true,
  bool reducedMotion = true,
  bool realFont = false,
  GlobalKey? boundary,
  ValueChanged<SessionBloc>? onSession,
  AuthenticatedUser user = const AuthenticatedUser(
    id: 'u1',
    fullName: 'Mina Tran',
    email: 'mina@example.test',
  ),
}) async {
  await tester.pumpWidget(const SizedBox());
  tester.view.physicalSize = size * dpr;
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({});
  final cache = SharedPreferencesAccountSetupCache(
    await SharedPreferences.getInstance(),
  );
  await _acknowledge(cache, user);
  final auth = FakeAuthenticationRepository();
  final session = SessionBloc(
    appPreferences: FakeAppPreferences(),
    restoreSession: RestoreSessionUseCase(auth),
    deleteAccount: DeleteAccountUseCase(auth),
    logout: LogoutUseCase(auth),
    accountSetupResolver: AccountSetupResolver(
      repository: FakeOnboardingRepository(),
      cache: cache,
    ),
    sessionExpirationNotifier: SessionExpirationNotifier(),
  )..add(SessionAuthenticatedDetected(user));
  onSession?.call(session);
  addTearDown(session.close);
  final repository = repo ?? _Repository();
  final rhythm =
      progress ??
      (ProgressFake()
        ..overview = const LearningProgressSummary(
          streak: 7,
          todayMinutes: 24,
        ));
  if (getIt.isRegistered<VocabularyRepository>()) {
    await getIt.unregister<VocabularyRepository>();
  }
  getIt.registerSingleton<VocabularyRepository>(repository);
  addTearDown(() async {
    if (getIt.isRegistered<VocabularyRepository>()) {
      await getIt.unregister<VocabularyRepository>();
    }
  });
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    observers: [vocabularyRouteObserver],
    routes: [
      GoRoute(
        path: AppRoutes.homePersonalization,
        builder: (_, _) => const HomePersonalizationPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, state, shell) => AppShell(
          navigationShell: shell,
          showNavigation: AppRoutes.tabRootPaths.contains(
            shell.shellRouteContext.match.matches.last.matchedLocation,
          ),
          onBranchChanging: () async => null,
        ),
        branches: [
          for (final path in [
            AppRoutes.home,
            AppRoutes.roadmap,
            AppRoutes.practice,
            AppRoutes.progress,
            AppRoutes.profile,
          ])
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: path,
                  builder: (_, _) => path == AppRoutes.home
                      ? VocabularyEntry(
                          builder: (repo) => HomePage(
                            showContinueLearning: showContinueLearning,
                            repository: repo,
                            progressRepository: rhythm,
                            showCoursesPromo: showCoursesPromo,
                          ),
                        )
                      : Scaffold(body: Text(path)),
                ),
              ],
            ),
        ],
      ),
      for (final path in {
        '/classrooms',
        AppRoutes.todayPlan,
        AppRoutes.learning,
        AppRoutes.vocabularyWords,
        AppRoutes.pronunciationList,
        AppRoutes.pronunciationIpaDetail(17),
        '/learning/assignments/1/4',
        AppRoutes.speaking,
        AppRoutes.vocabularyGames,
        AppRoutes.vocabularyReview,
        AppRoutes.vocabularyProgress,
        AppRoutes.vocabularyGameHistory,
        AppRoutes.premium,
      })
        GoRoute(
          path: path,
          builder: (_, _) => Scaffold(body: Text(path)),
        ),
    ],
  );
  addTearDown(router.dispose);
  var theme = dark ? AppTheme.dark() : AppTheme.light();
  if (realFont || const bool.fromEnvironment('HOME_CAPTURE')) {
    final texts = theme.textTheme.apply(fontFamily: 'Roboto');
    theme = theme.copyWith(
      textTheme: texts,
      primaryTextTheme: texts,
      navigationRailTheme: theme.navigationRailTheme.copyWith(
        selectedLabelTextStyle: theme.navigationRailTheme.selectedLabelTextStyle
            ?.copyWith(fontFamily: 'Roboto'),
        unselectedLabelTextStyle: theme
            .navigationRailTheme
            .unselectedLabelTextStyle
            ?.copyWith(fontFamily: 'Roboto'),
      ),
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
    BlocProvider<SessionBloc>.value(
      value: session,
      child: SeasonalHomeScope(
        child: AdaptiveLearningScope(
          repository:
              adaptive ??
              (AdaptiveFakeRepository()
                ..result = Result.success(
                  fixturePlan(activities: [activityJson(status: 'TODO')]),
                )),
          child: RepaintBoundary(
            key: boundary,
            child: MaterialApp.router(
              debugShowCheckedModeBanner: false,
              routerConfig: router,
              theme: theme,
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(scale),
                  disableAnimations: reducedMotion,
                ),
                child: notifications == null
                    ? buildTestNotificationHost(context, child)
                    : BlocProvider.value(
                        value: notifications,
                        child: buildTestNotificationHost(context, child),
                      ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  if (settle) {
    await pumpHomeTransitions(tester);
    final seasons = tester
        .element(find.byType(HomePage))
        .read<HomeSeasonCubit>();
    await tester.runAsync(seasons.load);
    await pumpHomeTransitions(tester);
  } else {
    await tester.pump();
  }
  return router;
}

Future<void> _acknowledge(AccountSetupCache cache, AuthenticatedUser user) =>
    cache.write(
      AccountSetupCache.accountKeyFor(user)!,
      AccountSetupSnapshot(
        backendOnboardingCompleted: true,
        placementCompleted: true,
        goalCompleted: true,
        settingsCompleted: true,
        completionAcknowledged: true,
        cachedAt: DateTime.now().toUtc(),
      ),
    );

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  if (!const bool.fromEnvironment('HOME_CAPTURE')) return;
  // Asset decoding runs outside the fake clock; settling frames alone does not
  // guarantee that fallback/illustration pixels exist in a captured frame.
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pump();
  await tester.runAsync(() async {
    final image =
        await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary)
            .toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = Directory(
      const String.fromEnvironment(
        'HOME_CAPTURE_DIR',
        defaultValue: 'artifacts/ui-review/home-ui-ux-2026-09-17/rendered',
      ),
    )..createSync(recursive: true);
    File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}
