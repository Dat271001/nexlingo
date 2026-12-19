import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_page.dart';
import 'package:nexlingo/app/account_setup/account_setup_recovery_view.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/app/app_dependencies.dart';
import 'package:nexlingo/app/authentication_flow.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/notification_scope.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/app/seasonal_home_scope.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/session_snapshot.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/constants/storage_keys.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
import 'package:nexlingo/core/preferences/app_preferences.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/learner_profile.dart';
import 'package:nexlingo/features/adaptive_learning/domain/repositories/adaptive_learning_repository.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/adaptive_learning_scope.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/pages/today_plan_page.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/widgets/today_plan_cards.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';
import 'package:nexlingo/features/ai_tutor/presentation/pages/tutor_workspace.dart';
import 'package:nexlingo/features/app_onboarding/presentation/app_onboarding_page.dart';
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/data_sources/system_oauth_browser.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';
import 'package:nexlingo/features/authentication/data/dto/email_otp_dtos.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:nexlingo/features/authentication/domain/repositories/oauth_browser.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/change_password_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/exchange_oauth_code_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/forgot_password_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/chat/presentation/chat_scope.dart';
import 'package:nexlingo/features/classroom/domain/repositories/classroom_repository.dart';
import 'package:nexlingo/features/classroom/presentation/pages/classroom_pages.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_pages.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_scope.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/home/presentation/home_page.dart';
import 'package:nexlingo/features/home/presentation/seasonal/home_personalization_page.dart';
import 'package:nexlingo/features/home/presentation/seasonal/home_season_cubit.dart';
import 'package:nexlingo/features/notifications/application/fcm_service.dart';
import 'package:nexlingo/features/notifications/domain/notification_target.dart';
import 'package:nexlingo/features/notifications/domain/push_gateway.dart';
import 'package:nexlingo/features/notifications/presentation/notification_page.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_generation_status.dart';
import 'package:nexlingo/features/onboarding/domain/entities/roadmap_progress.dart';
import 'package:nexlingo/features/practice/presentation/practice_page.dart';
import 'package:nexlingo/features/profile/presentation/profile_page.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_bookmark.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_example_word.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_mastery.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_minimal_pair.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_result.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_rule.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/roadmap/presentation/roadmap_page.dart';
import 'package:nexlingo/features/skill_practice/data/skill_exercise_mapper.dart';
import 'package:nexlingo/features/skill_practice/domain/skill_exercise_repository.dart';
import 'package:nexlingo/features/skill_practice/presentation/exercise_presentation.dart';
import 'package:nexlingo/features/speaking/data/storage/speaking_recovery_storage.dart';
import 'package:nexlingo/features/speaking/domain/repositories/custom_scenario_repository.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_repository.dart';
import 'package:nexlingo/features/speaking/presentation/pages/scenario_editor_page.dart';
import 'package:nexlingo/features/speaking/presentation/pages/speaking_page.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/cached_vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/game_feedback_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/minigame_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/review_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/review_session_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/round_catalog_pages.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/round_words_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_home_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_list_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_progress_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/word_round_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:nexlingo/shared/widgets/app_bottom_navigation_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';
import 'package:nexlingo/shared/widgets/nexlingo_loader.dart';
import 'package:nexlingo/shared/widgets/nexlingo_selection_option.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/adaptive_learning/adaptive_fixtures.dart';
import '../../features/ai_tutor/tutor_fakes.dart';
import '../../features/chat/chat_fakes.dart';
import '../../features/classroom/classroom_fixtures.dart';
import '../../features/final_assessment/final_assessment_fixtures.dart';
import '../../features/notifications/notification_fakes.dart';
import '../../features/progress/progress_fixtures.dart';
import '../../features/skill_practice/fixtures.dart'
    show ExerciseFake, resultJson;
import '../../features/speaking/custom_scenario_fakes.dart';
import '../../features/speaking/speaking_fakes.dart';
import '../../features/vocabulary/helpers/game_feedback_fake.dart';
import '../../features/vocabulary/helpers/vocabulary_fakes.dart';
import '../../features/vocabulary/review_v2_fixtures.dart';
import '../../features/vocabulary/round_fixtures.dart';
import '../../helpers/fakes/fake_app_preferences.dart';
import '../../helpers/fakes/fake_authentication_repository.dart';
import '../../helpers/fakes/fake_onboarding_repository.dart';
import '../../helpers/fakes/fake_placement_test_repository.dart';
import '../../helpers/fakes/fake_token_storage.dart';
import 'navigation_capture.dart';

const String _routerLoginEmail = 'learner@example.test';
const String _routerLoginPassword = 'English1';

void main() {
  testWidgets(
    'startup and a silent branch switch do not construct audio services',
    (tester) async {
      var players = 0, recorders = 0;
      final deps = await _createDependencies(
        createPlayback: () {
          players++;
          return _StubAudioPlaybackRepository();
        },
        createRecording: () {
          recorders++;
          return const _StubAudioRecordingRepository();
        },
      );
      addTearDown(() => _closeDependencies(deps));
      await deps.stopActivePlayback();
      expect((players, recorders), (0, 0));
      expect(deps.audioPlaybackRepository, same(deps.audioPlaybackRepository));
      expect((players, recorders), (1, 0));
      expect(
        deps.audioRecordingRepository,
        same(deps.audioRecordingRepository),
      );
      await deps.stopActivePlayback();
      expect((players, recorders), (1, 1));
    },
  );
  testWidgets('exercise question opens Tutor and Back keeps the result', (
    tester,
  ) async {
    final exercises = ExerciseFake()
      ..completed = SkillExerciseMapper.result(
        resultJson()..['skill'] = 'GRAMMAR',
      );
    final realtime = FakeTutorRealtime();
    addTearDown(realtime.close);
    getIt.pushNewScope(
      init: (scope) {
        scope.registerSingleton<SkillExerciseRepository>(exercises);
        scope.registerSingleton<TutorRepository>(FakeTutorRepository());
        scope.registerSingleton<TutorRealtime>(realtime);
      },
    );
    addTearDown(getIt.popScope);
    final deps = await _createDependencies();
    addTearDown(() => _closeDependencies(deps));
    deps.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    await tester.pump();
    await tester.pump();
    final router = createAppRouter(deps);
    addTearDown(router.dispose);
    router.go(AppRoutes.practice);
    await tester.pumpWidget(_RouterTestApp(dependencies: deps, router: router));
    await tester.pumpAndSettle();
    final result = exercises.completed;
    final location = ExerciseLocations.result(result.attemptId);
    unawaited(router.push<void>(location));
    await tester.pumpAndSettle();
    final selected = result.items.last.item.id;
    final question = find.byKey(ValueKey('result-question-$selected'));
    await tester.ensureVisible(question);
    await tester.tap(question);
    await tester.pumpAndSettle();
    final ask = find.byKey(const Key('askTutorAboutQuestion'));
    await tester.ensureVisible(ask);
    await tester.tap(ask);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final tutor = tester.widget<TutorWorkspace>(find.byType(TutorWorkspace));
    expect(tutor.questionContext?.itemId, selected);
    expect(tutor.questionContext?.attemptId, result.attemptId);
    expect(find.byKey(const Key('tutorComposer')), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, location);
    expect(ask, findsOneWidget);
    await tester.tap(ask);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TutorWorkspace>(find.byType(TutorWorkspace))
          .questionContext
          ?.itemId,
      selected,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, location);
    expect(exercises.resultReads, 1);
  });

  for (final material in [false, true]) {
    testWidgets(
      'classroom notification material=$material opens directly and Back returns to inbox',
      (tester) async {
        getIt.registerSingleton<ClassroomRepository>(ClassroomFake());
        addTearDown(() => getIt.unregister<ClassroomRepository>());
        final deps = await _createDependencies();
        addTearDown(() => _closeDependencies(deps));
        deps.sessionBloc.add(
          const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
        );
        await tester.pump();
        await tester.pump();
        final router = createAppRouter(deps);
        addTearDown(router.dispose);
        router.go(AppRoutes.home);
        final repo = FakeNotificationRepository()
          ..items = [
            notification(
              1,
              target: NotificationTarget(
                material
                    ? NotificationRoute.material
                    : NotificationRoute.course,
                10,
                materialId: material ? 7 : null,
              ),
            ),
          ];
        final gateway = FakePushGateway();
        addTearDown(gateway.close);
        await tester.pumpWidget(
          NotificationScope(
            repository: repo,
            service: FcmService(gateway, repo),
            session: deps.sessionBloc,
            router: router,
            child: _RouterTestApp(dependencies: deps, router: router),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('homeNotifications')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Practice reminder 1'));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/classrooms/10');
        expect(find.byType(ClassroomDetailPage), findsOneWidget);
        expect(find.byType(AppBottomNavigationBar), findsNothing);
        if (material) expect(find.text(materialFixture.title), findsOneWidget);
        router.pop();
        await tester.pumpAndSettle();
        expect(find.byType(NotificationPage), findsOneWidget);
        router.pop();
        await tester.pumpAndSettle();
        expect(find.byType(HomePage), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
  for (final entry in ['inbox target', 'inbox legacy', 'push']) {
    testWidgets('Roadmap notification $entry selects its own tab', (
      tester,
    ) async {
      final deps = await _createDependencies();
      addTearDown(() => _closeDependencies(deps));
      deps.sessionBloc.add(
        const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
      );
      await tester.pump();
      await tester.pump();
      final router = createAppRouter(deps);
      addTearDown(router.dispose);
      router.go(AppRoutes.home);
      const target = NotificationTarget(NotificationRoute.roadmap, null);
      final repo = FakeNotificationRepository()
        ..items = [
          notification(
            1,
            target: entry == 'inbox legacy' ? null : target,
            refUrl: entry == 'inbox legacy' ? AppRoutes.roadmap : null,
          ),
        ];
      final gateway = FakePushGateway();
      addTearDown(gateway.close);
      await tester.pumpWidget(
        NotificationScope(
          repository: repo,
          service: FcmService(gateway, repo),
          session: deps.sessionBloc,
          router: router,
          child: _RouterTestApp(dependencies: deps, router: router),
        ),
      );
      await tester.pumpAndSettle();
      if (entry == 'push') {
        gateway.taps.add(const PushNotice(id: 'roadmap', target: target));
      } else {
        await tester.tap(find.byKey(const Key('homeNotifications')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Practice reminder 1'));
      }
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.roadmap);
      expect(find.byType(RoadmapPage), findsOneWidget);
      expect(
        tester
            .widget<AppBottomNavigationBar>(find.byType(AppBottomNavigationBar))
            .selectedIndex,
        1,
      );
      tester
          .widget<AppBottomNavigationBar>(find.byType(AppBottomNavigationBar))
          .onSelected(0);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.home);
      expect(find.byType(HomePage), findsOneWidget);
      expect(find.byType(NotificationPage), findsNothing);
      tester
          .widget<AppBottomNavigationBar>(find.byType(AppBottomNavigationBar))
          .onSelected(1);
      await tester.pumpAndSettle();
      expect(find.byType(RoadmapPage, skipOffstage: false), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets(
    'notification cold tap and Home bell reuse shell routes with normal Back',
    (tester) async {
      final deps = await _createDependencies();
      addTearDown(() => _closeDependencies(deps));
      deps.sessionBloc.add(
        const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
      );
      await tester.pump();
      await tester.pump();
      final router = createAppRouter(deps);
      addTearDown(router.dispose);
      router.go(AppRoutes.home);
      final repo = FakeNotificationRepository()
        ..items = [notification(1, refUrl: AppRoutes.vocabularyTopic(1))];
      final gateway = FakePushGateway()..initial = const PushNotice(id: 'cold');
      final service = FcmService(gateway, repo);
      addTearDown(gateway.close);
      await tester.pumpWidget(
        NotificationScope(
          repository: repo,
          service: service,
          session: deps.sessionBloc,
          router: router,
          child: _RouterTestApp(dependencies: deps, router: router),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NotificationPage), findsOneWidget);
      expect(find.byType(AppBottomNavigationBar), findsNothing);
      gateway.taps.add(const PushNotice(id: 'cold'));
      gateway.taps.add(const PushNotice(id: 'same-inbox-new-message'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Practice reminder 1'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.vocabularyTopic(1));
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(NotificationPage), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(HomePage), findsOneWidget);
      await tester.tap(find.byKey(const Key('homeNotifications')));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationPage), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  _roadmapNavigationTests();
  _finalAssessmentNavigationTests();
  _navigationTests();
  setUp(() {
    final dispatcher =
        TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
    getIt.registerSingleton<VocabularyRepository>(VocabularyFakeRepository());
    getIt.registerSingleton<ReviewRepository>(ReviewFakeRepository());
    getIt.registerSingleton<MinigameRepository>(RoundFake());
    getIt.registerFactory<GameFeedbackRepository>(GameFeedbackFake.new);
    getIt.registerSingleton<LearningProgressRepository>(ProgressFake());
  });
  tearDown(() async {
    await getIt.unregister<GameFeedbackRepository>();
    if (getIt.isRegistered<LearningProgressRepository>()) {
      await getIt.unregister<LearningProgressRepository>();
    }
    if (getIt.isRegistered<MinigameRepository>()) {
      await getIt.unregister<MinigameRepository>();
    }
    if (getIt.isRegistered<VocabularyRepository>()) {
      await getIt.unregister<VocabularyRepository>();
    }
    if (getIt.isRegistered<ReviewRepository>()) {
      await getIt.unregister<ReviewRepository>();
    }
  });
  for (final cold in [false, true]) {
    for (final next in [
      'COMPLETED',
      'GOAL_SURVEY',
      'PLACEMENT_TEST',
      'ROADMAP_GENERATING',
    ]) {
      testWidgets(
        'Google callback cold=$cold routes $next using the shared auth/status coordinator',
        (tester) async {
          final storage = FakeTokenStorage();
          final remote = _RouterAuthenticationRemoteDataSource()
            ..oauthNextStep = next;
          final repository = AuthenticationRepositoryImpl(
            remoteDataSource: remote,
            tokenManager: TokenManager(storage),
          );
          const callback =
              'englishapp://oauth2/redirect?code=550e8400-e29b-41d4-a716-446655440000';
          var openCount = 0;
          late final SystemOAuthBrowser browser;
          browser = SystemOAuthBrowser(
            baseUrl: 'https://backend.test',
            launch: (_) async {
              openCount++;
              browser.handleIncomingOAuthUri(Uri.parse(callback));
              browser.handleIncomingOAuthUri(Uri.parse(callback));
              return true;
            },
          )..attach(initialUri: cold ? callback : '/');
          addTearDown(browser.dispose);
          if (cold) {
            tester.binding.platformDispatcher.defaultRouteNameTestValue =
                callback;
            addTearDown(
              tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
            );
          }
          final onboarding = FakeOnboardingRepository(
            status: _status(
              placementTestCompleted: false,
              goalSurveyCompleted: false,
              settingsCompleted: false,
              onboardingCompleted: next == 'COMPLETED',
              nextStep: next,
            ),
          );
          final dependencies = await _createDependencies(
            repository: repository,
            oauthBrowser: browser,
            onboardingRepository: onboarding,
          );
          addTearDown(() => _closeDependencies(dependencies));
          final router = createAppRouter(dependencies);
          addTearDown(router.dispose);
          final destinations = <String>[];
          router.routerDelegate.addListener(() {
            final path = router.routerDelegate.currentConfiguration.uri.path;
            if (path == AppRoutes.home || path == AppRoutes.onboarding) {
              destinations.add(path);
            }
          });
          dependencies.sessionBloc.add(
            cold
                ? const SessionLoginRequested()
                : const SessionRestorationRequested(),
          );
          await tester.pumpWidget(
            _RouterTestApp(dependencies: dependencies, router: router),
          );
          await tester.pumpAndSettle();
          if (!cold) {
            await tester.ensureVisible(
              find.byKey(const Key('loginGoogleButton')),
            );
            await tester.tap(find.byKey(const Key('loginGoogleButton')));
            await tester.pumpAndSettle();
          }
          expect(remote.exchangeCount, 1);
          expect(remote.loginCount, 0);
          expect(remote.meCount, 0);
          expect(onboarding.statusCallCount, next == 'COMPLETED' ? 0 : 1);
          expect(storage.writeCount, 1);
          expect(openCount, cold ? 0 : 1);
          expect(
            router.routeInformationProvider.value.uri.path,
            next == 'COMPLETED' ? AppRoutes.home : AppRoutes.onboarding,
          );
          expect(find.byKey(const Key('loginEmailField')), findsNothing);
          await browser.didPushRouteInformation(
            RouteInformation(uri: Uri.parse(callback)),
          );
          await tester.pumpAndSettle();
          expect(remote.exchangeCount, 1);
          expect(destinations, hasLength(1));
          expect(router.canPop(), false);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        },
      );
    }
  }

  testWidgets('first launch shows App Intro before Login', (tester) async {
    final dependencies = await _createDependencies(
      hasSeenAppIntro: false,
      onboardingRepository: FakeOnboardingRepository(completed: true),
    );
    addTearDown(() => _closeDependencies(dependencies));
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _RouterTestApp(router: router, dependencies: dependencies),
    );
    dependencies.sessionBloc.add(const SessionRestorationRequested());
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, AppRoutes.appIntro);
    expect(find.byKey(const Key('appOnboardingWelcome')), findsOneWidget);
    expect(find.byKey(const Key('appOnboardingStartButton')), findsOneWidget);
    expect(find.byKey(const Key('loginEmailField')), findsNothing);
  });

  for (final skip in [false, true]) {
    testWidgets(
      'App Intro ${skip ? 'Skip' : 'Finish'} goes directly to Login without a loading route',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final readDelay = Completer<void>();
        final storage = FakeTokenStorage()..readDelay = readDelay;
        final dependencies = await _createDependencies(
          locale: const Locale('vi'),
          hasSeenAppIntro: false,
          tokenStorage: storage,
        );
        addTearDown(() => _closeDependencies(dependencies));
        final router = createAppRouter(dependencies);
        addTearDown(router.dispose);
        final captureKey = GlobalKey();
        addTearDown(() {
          if (!readDelay.isCompleted) readDelay.complete();
        });
        await loadNavigationCaptureFonts();
        await tester.pumpWidget(
          RepaintBoundary(
            key: captureKey,
            child: _RouterTestApp(router: router, dependencies: dependencies),
          ),
        );
        dependencies.sessionBloc.add(const SessionRestorationRequested());
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('appOnboardingStartButton')));
        await tester.pumpAndSettle();
        if (!skip) {
          for (var i = 0; i < 2; i++) {
            await tester.tap(find.byKey(const Key('appOnboardingNextButton')));
            await tester.pumpAndSettle();
          }
        }

        final routes = <String>[];
        void recordRoute() {
          final path = router.routerDelegate.currentConfiguration.uri.path;
          if (routes.isEmpty || routes.last != path) routes.add(path);
        }

        router.routerDelegate.addListener(recordRoute);
        addTearDown(() => router.routerDelegate.removeListener(recordRoute));
        final action = find.byKey(
          Key(skip ? 'appOnboardingSkipButton' : 'appOnboardingFinishButton'),
        );
        await tester.tap(action);
        await tester.tap(action);
        await tester.pump();
        await tester.pump();

        expect(dependencies.sessionBloc.state, isA<SessionUnauthenticated>());
        expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
        expect(find.byType(SplashPage), findsNothing);
        expect(find.byType(NexLingoLoader), findsNothing);
        expect(find.byKey(const Key('appOnboardingWelcome')), findsNothing);
        expect(storage.readCount, 0, reason: 'Login never waits for storage');

        readDelay.complete();
        await tester.pump();
        await tester.pump();
        expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('loginEmailField')), findsOneWidget);
        expect(find.byType(SplashPage), findsNothing);
        expect(find.byType(AppOnboardingPage), findsNothing);
        expect(routes.where((path) => path != AppRoutes.appIntro), [
          AppRoutes.login,
        ]);
        expect(router.canPop(), isFalse);
        expect(await router.routerDelegate.popRoute(), isFalse);
        expect(storage.readCount, 0);
        final preferences = await SharedPreferences.getInstance();
        expect(preferences.getBool(StorageKeys.hasSeenAppIntro), isTrue);
        await captureNavigation(
          tester,
          captureKey,
          'intro-${skip ? 'skip' : 'finish'}-login',
        );

        // A fresh startup reads the persisted flag instead of reopening intro.
        dependencies.sessionBloc.add(const SessionRestorationRequested());
        await tester.pumpAndSettle();
        expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
        expect(find.byType(AppOnboardingPage), findsNothing);
        expect(storage.readCount, 1);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets(
    'App Intro opens Login without starting background authenticated routing',
    (tester) async {
      final status = Completer<Result<OnboardingStatus>>();
      final onboarding = FakeOnboardingRepository(statusCompleter: status);
      final storage = FakeTokenStorage()
        ..tokenPair = const TokenPair(
          accessToken: 'access-token',
          refreshToken: 'refresh-token',
        );
      final dependencies = await _createDependencies(
        hasSeenAppIntro: false,
        tokenStorage: storage,
        onboardingRepository: onboarding,
        accountSetupAcknowledged: false,
      );
      addTearDown(() => _closeDependencies(dependencies));
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);
      final completedStatus = _status(
        placementTestCompleted: true,
        goalSurveyCompleted: true,
        settingsCompleted: true,
        onboardingCompleted: true,
        nextStep: 'COMPLETED',
      );
      addTearDown(() {
        if (!status.isCompleted) {
          status.complete(Result.success(completedStatus));
        }
      });
      await tester.pumpWidget(
        _RouterTestApp(router: router, dependencies: dependencies),
      );
      dependencies.sessionBloc.add(const SessionRestorationRequested());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('appOnboardingStartButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('appOnboardingSkipButton')));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
      expect(find.byKey(const Key('appOnboardingSlide-0')), findsNothing);
      expect(find.byKey(const Key('appOnboardingWelcome')), findsNothing);
      expect(find.byKey(const Key('loginEmailField')), findsOneWidget);
      expect(find.byType(SplashPage), findsNothing);
      expect(onboarding.statusCallCount, 0);
      status.complete(Result.success(completedStatus));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
      expect(storage.tokenPair?.accessToken, 'access-token');
      expect(router.canPop(), isFalse);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('App Intro does not expose session restoration failures', (
    tester,
  ) async {
    final repository = FakeAuthenticationRepository(
      restoreSessionResult: const Result.failure(
        AppFailure(code: AppErrorCode.networkUnavailable, message: 'Offline'),
      ),
    );
    final dependencies = await _createDependencies(
      hasSeenAppIntro: false,
      repository: repository,
    );
    addTearDown(() => _closeDependencies(dependencies));
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      _RouterTestApp(router: router, dependencies: dependencies),
    );
    dependencies.sessionBloc.add(const SessionRestorationRequested());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('appOnboardingStartButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('appOnboardingSkipButton')));
    await tester.pumpAndSettle();
    expect(dependencies.sessionBloc.state, isA<SessionUnauthenticated>());
    expect(find.byType(SplashPage), findsNothing);
    expect(find.byType(NexLingoLoader), findsNothing);
    expect(find.byKey(const Key('loginEmailField')), findsOneWidget);
    expect(repository.restoreSessionCallCount, 0);
  });

  testWidgets('splash failure stops loader and keeps retry and logout', (
    tester,
  ) async {
    final repository = FakeAuthenticationRepository(
      restoreSessionResult: const Result.failure(
        AppFailure(code: AppErrorCode.networkUnavailable, message: 'Offline'),
      ),
    );
    final dependencies = await _createDependencies(repository: repository);
    addTearDown(() => _closeDependencies(dependencies));
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      _RouterTestApp(router: router, dependencies: dependencies),
    );
    dependencies.sessionBloc.add(const SessionRestorationRequested());
    await tester.pumpAndSettle();
    expect(dependencies.sessionBloc.state, isA<SessionRestorationFailure>());
    expect(find.byType(NexLingoLoader), findsNothing);
    expect(find.byType(NexLingoWordmark), findsOneWidget);
    expect(tester.binding.transientCallbackCount, 0);
    await tester.tap(find.widgetWithIcon(TextButton, Icons.refresh));
    await tester.pumpAndSettle();
    expect(repository.restoreSessionCallCount, 2);
    await tester.tap(find.widgetWithIcon(TextButton, Icons.logout));
    await tester.pumpAndSettle();
    expect(find.byType(NexLingoDialog), findsOneWidget);
  });

  testWidgets('missing routing stays on splash for one recovery status read', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final boundary = GlobalKey();
    final onboardingRepository = FakeOnboardingRepository(
      statusCompleter: Completer<Result<OnboardingStatus>>(),
    );
    final dependencies = await _createDependencies(
      hasSeenAppIntro: true,
      tokenStorage: FakeTokenStorage()
        ..tokenPair = const TokenPair(
          accessToken: 'access-token',
          refreshToken: 'refresh-token',
        ),
      onboardingRepository: onboardingRepository,
      accountSetupAcknowledged: false,
    );
    addTearDown(() => _closeDependencies(dependencies));
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: _RouterTestApp(router: router, dependencies: dependencies),
      ),
    );
    final resolving = dependencies.sessionBloc.stream.firstWhere(
      (state) => state is SessionOnboardingResolving,
    );
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.splash);
    expect(find.byType(NexLingoLoader), findsNothing);
    expect(
      find.descendant(
        of: find.byType(SplashPage),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );
    await captureNavigation(tester, boundary, 'bootstrap-390');
    expect(find.byKey(const Key('onboardingRecoveryBack')), findsNothing);
    dependencies.sessionBloc.add(const SessionRestorationRequested());
    await resolving;
    await tester.pump();
    await tester.pump();

    expect(router.routeInformationProvider.value.uri.path, AppRoutes.splash);
    expect(find.byType(HomePage), findsNothing);
    expect(find.byKey(const Key('onboardingRecoveryBack')), findsNothing);
    expect(find.byKey(const Key('onboardingRecoverySaved')), findsNothing);

    onboardingRepository.completeStatus(
      _status(
        placementTestCompleted: false,
        goalSurveyCompleted: false,
        settingsCompleted: false,
        onboardingCompleted: false,
        nextStep: 'PLACEMENT_TEST',
      ),
    );
    await tester.pumpAndSettle();

    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.onboarding,
    );
  });

  testWidgets(
    'authoritative completed auth opens Home without reconciliation',
    (tester) async {
      final pending = Completer<Result<OnboardingStatus>>();
      final repository = FakeOnboardingRepository(statusCompleter: pending);
      final user = DemoAuthenticatedUsers.learner;
      final dependencies = await _createDependencies(
        tokenStorage: FakeTokenStorage()
          ..tokenPair = TokenPair(
            accessToken: 'test-access',
            refreshToken: 'test-refresh',
            snapshot: SessionSnapshot(
              userId: user.id,
              fullName: user.fullName,
              email: user.email,
              onboardingCompleted: true,
              updatedAt: DateTime.utc(2026, 9, 26),
            ),
          ),
        onboardingRepository: repository,
        accountSetupAcknowledged: false,
      );
      addTearDown(() => _closeDependencies(dependencies));
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);
      final captureKey = GlobalKey();
      Widget app() => RepaintBoundary(
        key: captureKey,
        child: _RouterTestApp(
          router: router,
          dependencies: dependencies,
          disableAnimations: true,
        ),
      );
      await tester.pumpWidget(app());
      dependencies.sessionBloc.add(const SessionRestorationRequested());
      await tester.pumpAndSettle();
      expect(find.byType(HomePage), findsOneWidget);
      expect(repository.statusCallCount, 0);
      final home = tester.state(find.byType(HomePage));
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(repository.statusCallCount, 0);
      await captureNavigation(tester, captureKey, 'fast-boot-home-pending');
      pending.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.timeout, message: 'private raw error'),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(HomePage)), same(home));
      expect(find.byKey(const Key('accountSetupRecovery')), findsNothing);
      expect(find.textContaining('private raw'), findsNothing);
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
    },
  );

  testWidgets(
    'fresh unknown login stays on Login for one recovery then opens safe hub',
    (tester) async {
      final pending = Completer<Result<OnboardingStatus>>();
      final repository = FakeOnboardingRepository(statusCompleter: pending);
      final dependencies = await _createDependencies(
        onboardingRepository: repository,
      );
      addTearDown(() => _closeDependencies(dependencies));
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);
      final captureKey = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: captureKey,
          child: _RouterTestApp(
            router: router,
            dependencies: dependencies,
            disableAnimations: true,
          ),
        ),
      );
      dependencies.sessionBloc.add(const SessionRestorationRequested());
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
      final user = DemoAuthenticatedUsers.learner;
      dependencies.sessionBloc.add(
        SessionAuthenticatedDetected(
          user,
          snapshot: SessionSnapshot(
            userId: user.id,
            fullName: user.fullName,
            email: user.email,
            onboardingCompleted: false,
            updatedAt: DateTime.now().toUtc(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(repository.statusCallCount, 1);
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
      expect(find.byKey(const Key('accountSetupRecovery')), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await captureNavigation(
        tester,
        captureKey,
        'fast-boot-login-recovery-pending',
      );
      pending.complete(
        Result.success(
          _status(
            placementTestCompleted: false,
            goalSurveyCompleted: false,
            settingsCompleted: false,
            onboardingCompleted: false,
            nextStep: 'PRIVATE_FUTURE_STEP',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('onboardingRecoveryHub')), findsOneWidget);
      expect(find.byKey(const Key('accountSetupRecovery')), findsNothing);
      expect(find.textContaining('PRIVATE_FUTURE_STEP'), findsNothing);
      expect(
        find.byKey(const Key('onboardingHubCheckAgain')).hitTestable(),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 10));
      expect(repository.statusCallCount, 1);
      await captureNavigation(tester, captureKey, 'fast-boot-login-safe-hub');
    },
  );

  // Legacy pronunciation route assertions are retired below.
  testWidgets('Home Pro opens Premium and Back preserves Home scroll', (
    tester,
  ) async {
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      _RouterTestApp(
        router: router,
        dependencies: dependencies,
        disableAnimations: true,
      ),
    );
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    await tester.pumpAndSettle();
    final scroll = tester.state<ScrollableState>(
      find.descendant(
        of: find.byKey(const Key('homeScroll')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      ),
    );
    // Use an interior offset: offstage viewport changes can clamp an edge offset.
    scroll.position.jumpTo(20);
    await tester.pumpAndSettle();
    // PRO moves with the scene and is still reachable at this shallow offset.
    expect(
      find.byKey(const Key('homeUpgradeAction')).hitTestable(),
      findsOneWidget,
    );
    final offset = scroll.position.pixels;
    final viewport = scroll.position.viewportDimension;
    expect(offset, greaterThan(0));
    final home = tester.state(find.byType(HomePage));
    await tester.tap(find.byKey(const Key('homeUpgradeAction')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('premiumScroll')), findsOneWidget);
    expect(router.canPop(), true);
    expect(find.byType(AppBottomNavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(scroll.position.viewportDimension, viewport);
    expect(scroll.position.pixels, closeTo(offset, .01));
    await tester.tap(find.byKey(const Key('billingClose')));
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, AppRoutes.home);
    expect(tester.state(find.byType(HomePage)), same(home));
    expect(scroll.position.pixels, closeTo(offset, .01));
  });

  testWidgets(
    'survey keeps its last question through delayed status, failure and direct placement handoff',
    (tester) async {
      final pending = Completer<Result<OnboardingStatus>>();
      final retry = Completer<Result<OnboardingStatus>>();
      var reads = 0;
      final repository = FakeOnboardingRepository(
        statusLoader: () async {
          reads++;
          if (reads == 2) return pending.future;
          if (reads == 3) return retry.future;
          return Result.success(
            _status(
              placementTestCompleted: false,
              goalSurveyCompleted: false,
              settingsCompleted: false,
              onboardingCompleted: false,
              nextStep: 'GOAL_SURVEY',
            ),
          );
        },
      );
      final dependencies = await _createDependencies(
        hasSeenAppIntro: true,
        tokenStorage: FakeTokenStorage()
          ..tokenPair = const TokenPair(
            accessToken: 'access-token',
            refreshToken: 'refresh-token',
          ),
        onboardingRepository: repository,
        accountSetupAcknowledged: false,
      );
      addTearDown(() => _closeDependencies(dependencies));
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);
      await tester.pumpWidget(
        _RouterTestApp(
          router: router,
          dependencies: dependencies,
          disableAnimations: true,
        ),
      );
      dependencies.sessionBloc.add(const SessionRestorationRequested());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('onboardingGetStarted')));
      await tester.pumpAndSettle();
      for (final (group, value) in [
        ('learningPurpose', 'work'),
        ('focusSkills', 'speaking'),
        ('preferredEnvironment', 'guided'),
        ('previousExperience', 'basic'),
      ]) {
        final option = find.byKey(Key('goalSurveyOption-$group-$value'));
        await tester.ensureVisible(option);
        await tester.tap(option);
        await tester.tap(find.byKey(const Key('goalSurveySubmitButton')));
        await tester.pumpAndSettle();
      }
      final last = find.byKey(
        const Key('goalSurveyOption-dailyStudyMinutes-30'),
      );
      await tester.ensureVisible(last);
      await tester.tap(last);
      await tester.pump();
      final element = tester.element(last);
      final submit = find.byKey(const Key('goalSurveySubmitButton'));
      await tester.tap(submit);
      for (var frame = 0; frame < 3; frame++) {
        await tester.pump();
        expect(tester.element(last), same(element));
        expect(find.byKey(const Key('onboardingGetStarted')), findsNothing);
        expect(find.text('Your goals are saved'), findsNothing);
      }
      expect(reads, 2);
      expect(
        find.descendant(
          of: submit,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(tester.element(last), same(element));
      pending.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.timeout, message: 'private diagnostic'),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.element(last), same(element));
      expect(
        find.byKey(const Key('goalSurveySelected-dailyStudyMinutes-30')),
        findsOneWidget,
      );
      expect(find.text('private diagnostic'), findsNothing);
      await tester.tap(submit);
      await tester.pump();
      await tester.pump();
      expect(reads, 3);
      retry.complete(
        Result.success(
          _status(
            placementTestCompleted: false,
            goalSurveyCompleted: true,
            settingsCompleted: false,
            onboardingCompleted: false,
            nextStep: 'PLACEMENT_TEST',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('placementIntroCard')), findsOneWidget);
      expect(find.byKey(const Key('onboardingGetStarted')), findsNothing);
      expect(find.byKey(const Key('goalSurveyView')), findsNothing);
      expect(find.byType(HomePage), findsNothing);
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.onboarding,
      );
      expect(repository.statusCallCount, 3);
    },
  );

  testWidgets(
    'roadmap retry -> settings -> explicit COMPLETE -> COMPLETED, no guessed Home',
    (tester) async {
      var nextStep = 'ROADMAP_FAILED';
      final repository = FakeOnboardingRepository(
        statusLoader: () async => Result.success(
          _status(
            placementTestCompleted: true,
            goalSurveyCompleted: true,
            settingsCompleted: false,
            onboardingCompleted: false,
            nextStep: nextStep,
            dailyGoalOptions: const [10, 20, 30, 50],
          ),
        ),
        roadmapRetryAction: () async {
          nextStep = 'SETTINGS';
          return const Result.success(null);
        },
        settingsAction: () async {
          nextStep = 'COMPLETE';
          return const Result.success(null);
        },
        completeAction: () async {
          nextStep = 'COMPLETED';
          return const Result.success(null);
        },
      );
      final dependencies = await _createDependencies(
        hasSeenAppIntro: true,
        tokenStorage: FakeTokenStorage()
          ..tokenPair = const TokenPair(
            accessToken: 'access-token',
            refreshToken: 'refresh-token',
          ),
        onboardingRepository: repository,
        accountSetupAcknowledged: false,
      );
      addTearDown(() => _closeDependencies(dependencies));
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);
      await tester.pumpWidget(
        _RouterTestApp(
          router: router,
          dependencies: dependencies,
          disableAnimations: true,
        ),
      );
      dependencies.sessionBloc.add(const SessionRestorationRequested());
      await tester.pumpAndSettle();
      expect(
        find.text('Unable to create your learning plan yet'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
      expect(repository.roadmapRetryCallCount, 0);
      await tester.tap(find.byKey(const Key('onboardingStatusRetryButton')));
      await tester.pumpAndSettle();
      expect(repository.roadmapRetryCallCount, 1);
      expect(find.byKey(const Key('onboardingSettingsView')), findsOneWidget);
      expect(repository.roadmapCallCount, 1);
      await tester.tap(find.byKey(const Key('roadmapContinueButton')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('dailyGoalChip-30')));
      await tester.tap(find.byKey(const Key('dailyGoalChip-30')));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('onboardingRecoveryHub')), findsNothing);
      expect(find.byKey(const Key('roadmapContinueButton')), findsNothing);
      expect(
        tester
            .widget<NexLingoSelectionOption>(
              find.byKey(const Key('dailyGoalChip-30')),
            )
            .selected,
        true,
      );
      expect(
        repository.roadmapCallCount,
        1,
        reason: 'Back retains the form and loaded roadmap',
      );
      await tester.ensureVisible(find.byKey(const Key('settingsSubmitButton')));
      await tester.tap(find.byKey(const Key('settingsSubmitButton')));
      await tester.pumpAndSettle();
      expect(repository.completeCallCount, 0);
      expect(
        find.byKey(const Key('accountSetupCongratulations')),
        findsOneWidget,
      );
      expect(find.byType(HomePage), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('onboardingRecoveryHub')), findsNothing);
      expect(find.byKey(const Key('dailyGoalChip-30')), findsNothing);
      expect(find.byKey(const Key('settingsSubmitButton')), findsNothing);
      expect(repository.completeCallCount, 0);
      await tester.tap(
        find.byKey(const Key('accountSetupStartLearningButton')),
      );
      await tester.pumpAndSettle();
      expect(repository.completeCallCount, 1);
      expect(find.byType(HomePage), findsOneWidget);
      expect(repository.statusCallCount, 4);
      expect(repository.settingsCallCount, 1);
      expect(router.canPop(), false);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
      expect(find.byType(AccountSetupPage), findsNothing);
      expect(
        (dependencies.placementTestRepository as FakePlacementTestRepository)
            .startCallCount,
        0,
      );
    },
  );

  testWidgets(
    'roadmap polling keeps Back forward-only and follows nextStep after READY',
    (tester) async {
      var ready = false;
      final pending = Completer<Result<RoadmapGenerationStatus>>();
      final repository = FakeOnboardingRepository(
        statusLoader: () async => Result.success(
          _status(
            placementTestCompleted: true,
            goalSurveyCompleted: true,
            settingsCompleted: ready,
            onboardingCompleted: ready,
            nextStep: ready ? 'COMPLETE' : 'ROADMAP_GENERATING',
          ),
        ),
        roadmapStatusLoader: () => pending.future,
      );
      final dependencies = await _createDependencies(
        hasSeenAppIntro: true,
        tokenStorage: FakeTokenStorage()
          ..tokenPair = const TokenPair(
            accessToken: 'access-token',
            refreshToken: 'refresh-token',
          ),
        onboardingRepository: repository,
        accountSetupAcknowledged: false,
      );
      addTearDown(() => _closeDependencies(dependencies));
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);
      await tester.pumpWidget(
        _RouterTestApp(
          router: router,
          dependencies: dependencies,
          disableAnimations: true,
        ),
      );
      dependencies.sessionBloc.add(const SessionRestorationRequested());
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.onboarding,
      );
      expect(
        find.byKey(const Key('onboardingRoadmapProgress')),
        findsOneWidget,
      );
      final owner = tester.state(find.byType(AccountSetupRecoveryView));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(repository.statusCallCount, 1);
      expect(repository.roadmapStatusCallCount, 1);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(AccountSetupRecoveryView)), same(owner));
      expect(find.byKey(const Key('placementCefrLevelText')), findsNothing);
      ready = true;
      pending.complete(
        const Result.success(
          RoadmapGenerationStatus(kind: RoadmapGenerationKind.ready),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('accountSetupCongratulations')),
        findsOneWidget,
      );
      expect(find.byType(HomePage), findsNothing);
      expect(repository.roadmapCallCount, 1);
      expect(repository.statusCallCount, 2);
      expect(repository.completeCallCount, 0);
      await tester.pump(const Duration(seconds: 15));
      expect(repository.roadmapStatusCallCount, 1);
      final placement =
          dependencies.placementTestRepository as FakePlacementTestRepository;
      expect(placement.startCallCount, 0);
      expect(placement.submitCallCount, 0);
      expect(placement.skipCallCount, 0);
    },
  );

  testWidgets(
    'restored PLACEMENT_TEST starts once and opens question without status refetch',
    (tester) async {
      final storage = FakeTokenStorage()
        ..tokenPair = const TokenPair(
          accessToken: 'access-token',
          refreshToken: 'refresh-token',
        );
      final onboardingRepository = FakeOnboardingRepository(
        status: _status(
          placementTestCompleted: false,
          goalSurveyCompleted: true,
          settingsCompleted: false,
          onboardingCompleted: false,
          nextStep: 'PLACEMENT_TEST',
          activePlacementSessionId: 91,
        ),
      );
      final dependencies = await _createDependencies(
        hasSeenAppIntro: true,
        tokenStorage: storage,
        onboardingRepository: onboardingRepository,
        accountSetupAcknowledged: false,
      );
      addTearDown(() => _closeDependencies(dependencies));
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _RouterTestApp(router: router, dependencies: dependencies),
      );
      dependencies.sessionBloc.add(const SessionRestorationRequested());
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.onboarding,
      );
      expect(
        find.byKey(const Key('onboardingStatusRetryButton')),
        findsNothing,
      );
      expect(find.byKey(const Key('placementIntroCard')), findsNothing);
      expect(find.byKey(const Key('placementQuestionPrompt')), findsOneWidget);
      expect(onboardingRepository.statusCallCount, 1);
      final placement =
          dependencies.placementTestRepository as FakePlacementTestRepository;
      expect(placement.startCallCount, 1);
      expect(placement.submitCallCount, 0);
      expect(placement.skipCallCount, 0);
      await tester.pumpWidget(
        _RouterTestApp(router: router, dependencies: dependencies),
      );
      await tester.pumpAndSettle();
      expect(placement.startCallCount, 1);
    },
  );

  testWidgets(
    'GOAL_SURVEY opens survey even before placement and never starts a test',
    (tester) async {
      final storage = FakeTokenStorage()
        ..tokenPair = const TokenPair(
          accessToken: 'access-token',
          refreshToken: 'refresh-token',
        );
      final onboardingRepository = FakeOnboardingRepository(
        status: _status(
          placementTestCompleted: false,
          goalSurveyCompleted: false,
          settingsCompleted: false,
          onboardingCompleted: false,
          nextStep: 'GOAL_SURVEY',
        ),
      );
      final dependencies = await _createDependencies(
        hasSeenAppIntro: true,
        tokenStorage: storage,
        onboardingRepository: onboardingRepository,
        accountSetupAcknowledged: false,
      );
      addTearDown(() => _closeDependencies(dependencies));
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _RouterTestApp(router: router, dependencies: dependencies),
      );
      dependencies.sessionBloc.add(const SessionRestorationRequested());
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.onboarding,
      );
      expect(find.byKey(const Key('goalSurveyView')), findsOneWidget);
      expect(find.byKey(const Key('placementIntroCard')), findsNothing);
      expect(find.byKey(const Key('placementStartSurveyButton')), findsNothing);
      expect(
        find.byKey(const Key('onboardingStatusRetryButton')),
        findsNothing,
      );
      expect(find.byKey(const Key('placementQuestionPrompt')), findsNothing);
      expect(onboardingRepository.statusCallCount, 1);
    },
  );

  testWidgets(
    'completed placement bootstrap goes Home without placement or Start Learning',
    (tester) async {
      final storage = FakeTokenStorage()
        ..tokenPair = const TokenPair(
          accessToken: 'access-token',
          refreshToken: 'refresh-token',
        );
      final onboardingRepository = FakeOnboardingRepository(completed: true);
      final dependencies = await _createDependencies(
        hasSeenAppIntro: true,
        tokenStorage: storage,
        onboardingRepository: onboardingRepository,
        accountSetupAcknowledged: false,
      );
      addTearDown(() => _closeDependencies(dependencies));
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _RouterTestApp(router: router, dependencies: dependencies),
      );
      dependencies.sessionBloc.add(const SessionRestorationRequested());
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
      expect(find.byType(HomePage), findsOneWidget);
      expect(
        find.byKey(const Key('accountSetupCongratulations')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('accountSetupStartLearningButton')),
        findsNothing,
      );
      expect(find.byKey(const Key('placementIntroCard')), findsNothing);
      expect(onboardingRepository.completeCallCount, 0);
    },
  );

  testWidgets('App Intro preserves stored tokens for the next normal startup', (
    tester,
  ) async {
    final storage = FakeTokenStorage()
      ..tokenPair = const TokenPair(
        accessToken: 'access-token',
        refreshToken: 'refresh-token',
      );
    final dependencies = await _createDependencies(
      hasSeenAppIntro: false,
      tokenStorage: storage,
      onboardingRepository: FakeOnboardingRepository(completed: true),
    );
    addTearDown(() => _closeDependencies(dependencies));
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _RouterTestApp(router: router, dependencies: dependencies),
    );
    dependencies.sessionBloc.add(const SessionRestorationRequested());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('appOnboardingStartButton')));
    await tester.pumpAndSettle();

    expect(storage.tokenPair?.accessToken, 'access-token');
    expect(find.byKey(const Key('appOnboardingSlide-0')), findsOneWidget);

    await tester.tap(find.byKey(const Key('appOnboardingSkipButton')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(storage.tokenPair?.accessToken, 'access-token');
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
    expect(storage.readCount, 0);
    dependencies.sessionBloc.add(const SessionRestorationRequested());
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
  });

  testWidgets('Login submits through real auth flow and reaches Home shell', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final storage = FakeTokenStorage();
    final remoteDataSource = _RouterAuthenticationRemoteDataSource();
    final repository = AuthenticationRepositoryImpl(
      remoteDataSource: remoteDataSource,
      tokenManager: TokenManager(storage),
    );
    final onboardingRepository = FakeOnboardingRepository();
    final accountSetupCache = SharedPreferencesAccountSetupCache(preferences);
    await accountSetupCache.write(
      'id:42',
      AccountSetupSnapshot(
        backendOnboardingCompleted: true,
        placementCompleted: true,
        goalCompleted: true,
        settingsCompleted: true,
        completionAcknowledged: true,
        cachedAt: DateTime.utc(2026, 8, 30),
      ),
    );
    final themeCubit = ThemeCubit(ThemeModeStorage(preferences));
    final localeCubit = LocaleCubit(LocaleStorage(preferences));
    final sessionBloc = SessionBloc(
      appPreferences: FakeAppPreferences(),
      restoreSession: RestoreSessionUseCase(repository),
      deleteAccount: DeleteAccountUseCase(repository),
      logout: LogoutUseCase(repository),
      accountSetupResolver: AccountSetupResolver(
        repository: onboardingRepository,
        cache: accountSetupCache,
      ),
      sessionExpirationNotifier: SessionExpirationNotifier(),
    );
    addTearDown(sessionBloc.close);
    addTearDown(themeCubit.close);
    addTearDown(localeCubit.close);
    final dependencies = AppDependencies(
      sessionBloc: sessionBloc,
      themeCubit: themeCubit,
      localeCubit: localeCubit,
      loginUseCase: LoginUseCase(repository),
      registerUseCase: RegisterUseCase(repository),
      changePasswordUseCase: ChangePasswordUseCase(repository),
      logoutUseCase: LogoutUseCase(repository),
      restoreSessionUseCase: RestoreSessionUseCase(repository),
      onboardingRepository: onboardingRepository,
      goalSurveyRepository: const _StubGoalSurveyRepository(),
      placementTestRepository: FakePlacementTestRepository(),
      createPlayback: _StubAudioPlaybackRepository.new,
      createRecording: _StubAudioRecordingRepository.new,
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _RouterTestApp(dependencies: dependencies, router: router),
    );
    sessionBloc.add(const SessionRestorationRequested());
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
    expect(find.byKey(const Key('loginEmailField')), findsOneWidget);
    expect(find.byKey(const Key('loginPasswordField')), findsOneWidget);
    expect(find.byKey(const Key('loginDemoCredentialHint')), findsNothing);
    expect(find.byKey(const Key('useDemoCredentialsButton')), findsNothing);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('loginEmailField')))
          .controller
          ?.text,
      isEmpty,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('loginPasswordField')))
          .controller
          ?.text,
      isEmpty,
    );

    await tester.enterText(
      find.byKey(const Key('loginEmailField')),
      _routerLoginEmail,
    );
    await tester.enterText(
      find.byKey(const Key('loginPasswordField')),
      _routerLoginPassword,
    );
    await tester.ensureVisible(find.byKey(const Key('loginSubmitButton')));
    await tester.tap(find.byKey(const Key('loginSubmitButton')));
    await tester.pumpAndSettle();

    expect(remoteDataSource.loginCount, 1);
    expect(remoteDataSource.meCount, 0);
    expect(onboardingRepository.statusCallCount, 0);
    expect(storage.writeCount, 1);
    expect(sessionBloc.state, isA<SessionAuthenticated>());
    final state = sessionBloc.state as SessionAuthenticated;
    expect(state.user.email, _routerLoginEmail);
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
  });

  testWidgets('AppShell uses localized navigation labels', (tester) async {
    final dependencies = await _createDependencies(locale: const Locale('vi'));
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );

    await tester.pumpWidget(_RouterTestApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    const labels = ['Trang chủ', 'Lộ trình', 'Luyện tập', 'Tiến độ', 'Hồ sơ'];
    for (var index = 0; index < labels.length; index++) {
      expect(
        find.descendant(
          of: find.byKey(Key('appShellNavItem-$index')),
          matching: find.text(labels[index]),
        ),
        findsOneWidget,
      );
    }
    expect(find.text('Home'), findsNothing);
  });

  testWidgets(
    'Register verifies OTP and resolves the authenticated destination',
    (tester) async {
      final dependencies = await _createDependencies();
      addTearDown(() => _closeDependencies(dependencies));
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _RouterTestApp(dependencies: dependencies, router: router),
      );
      dependencies.sessionBloc.add(const SessionRestorationRequested());
      await tester.pumpAndSettle();
      router.go(AppRoutes.register);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('registerFullNameField')),
        'Test Learner',
      );
      await tester.enterText(
        find.byKey(const Key('registerEmailField')),
        'new-learner@example.test',
      );
      await tester.enterText(
        find.byKey(const Key('registerPasswordField')),
        'Password1!',
      );
      await tester.enterText(
        find.byKey(const Key('registerConfirmPasswordField')),
        'Password1!',
      );
      await tester.ensureVisible(find.text('Create account'));
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.register,
      );
      expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
      expect(find.textContaining('Registration successful.'), findsNothing);
      expect(find.byKey(const Key('authOtpField')), findsOneWidget);
      expect(find.byKey(const Key('registerSubmitButton')), findsNothing);
      expect(dependencies.sessionBloc.state, isA<SessionUnauthenticated>());
      await tester.enterText(find.byKey(const Key('authOtpField')), '123456');
      await tester.ensureVisible(find.byKey(const Key('authOtpVerify')));
      await tester.tap(find.byKey(const Key('authOtpVerify')));
      await tester.pumpAndSettle();
      expect(
        dependencies.sessionBloc.state,
        isNot(isA<SessionUnauthenticated>()),
      );
      expect(router.state.uri.path, isNot(AppRoutes.register));
      expect(router.state.uri.path, isNot(AppRoutes.login));
      expect(find.byKey(const Key('authOtpField')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('verified registration automatically enters backend setup', (
    tester,
  ) async {
    final repository =
        FakeAuthenticationRepository(
            restoreSessionResult: const Result.success(null),
            registerResult: const Result.success(null),
            loginResult: Result.success(
              AuthSession(
                user: DemoAuthenticatedUsers.learner,
                tokenPair: TokenPair(
                  accessToken: 'new-access',
                  refreshToken: 'new-refresh',
                  snapshot: SessionSnapshot(
                    userId: DemoAuthenticatedUsers.learner.id,
                    email: DemoAuthenticatedUsers.learner.email,
                    fullName: DemoAuthenticatedUsers.learner.fullName,
                    onboardingCompleted: false,
                    updatedAt: DateTime.now().toUtc(),
                  ),
                ),
              ),
            ),
          )
          ..verifyRegistrationResult = const Result.success(
            FakeAuthenticationRepository.registrationSession,
          );
    final onboarding = FakeOnboardingRepository(
      status: _status(
        placementTestCompleted: false,
        goalSurveyCompleted: false,
        settingsCompleted: false,
        onboardingCompleted: false,
        nextStep: 'GOAL_SURVEY',
      ),
    );
    final deps = await _createDependencies(
      repository: repository,
      onboardingRepository: onboarding,
    );
    addTearDown(() => _closeDependencies(deps));
    final router = createAppRouter(deps);
    addTearDown(router.dispose);
    await tester.pumpWidget(_RouterTestApp(dependencies: deps, router: router));
    deps.sessionBloc.add(const SessionRestorationRequested());
    await tester.pumpAndSettle();
    router.go(AppRoutes.register);
    await tester.pumpAndSettle();
    for (final entry in {
      'registerFullNameField': 'Demo Learner',
      'registerEmailField': DemoAuthenticatedUsers.learner.email,
      'registerPasswordField': 'Password1!',
      'registerConfirmPasswordField': 'Password1!',
    }.entries) {
      await tester.enterText(find.byKey(Key(entry.key)), entry.value);
    }
    await tester.ensureVisible(find.byKey(const Key('registerSubmitButton')));
    await tester.tap(find.byKey(const Key('registerSubmitButton')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.register);
    expect(onboarding.statusCallCount, 0);
    await tester.enterText(find.byKey(const Key('authOtpField')), '012345');
    await tester.ensureVisible(find.byKey(const Key('authOtpVerify')));
    await tester.tap(find.byKey(const Key('authOtpVerify')));
    await tester.pumpAndSettle();
    expect(repository.loginCallCount, 0);
    expect(router.state.uri.path, AppRoutes.onboarding);
    expect(onboarding.statusCallCount, 1);
    expect(repository.verifyRegistrationCalls, 1);
    expect(find.byType(HomePage), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'Forgot password verifies OTP, resets and returns to the original Login',
    (tester) async {
      final repository =
          FakeAuthenticationRepository(
              restoreSessionResult: const Result.success(null),
            )
            ..verifyResetResult = const Result.success(
              PasswordResetGrant(token: 'reset-token', expiresInSeconds: 600),
            );
      final dependencies = await _createDependencies(repository: repository);
      addTearDown(() => _closeDependencies(dependencies));
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);
      await tester.pumpWidget(
        _RouterTestApp(dependencies: dependencies, router: router),
      );
      dependencies.sessionBloc.add(const SessionRestorationRequested());
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('loginEmailField')),
        'learner@example.test',
      );
      await tester.ensureVisible(
        find.byKey(const Key('loginForgotPasswordButton')),
      );
      final forgotButton = tester.widget<TextButton>(
        find.byKey(const Key('loginForgotPasswordButton')),
      );
      expect(
        forgotButton.style!.backgroundColor!.resolve({}),
        Colors.transparent,
      );
      expect(forgotButton.style!.side!.resolve({}), BorderSide.none);
      expect(forgotButton.style!.elevation!.resolve({}), 0);
      await tester.tap(find.byKey(const Key('loginForgotPasswordButton')));
      await tester.pumpAndSettle();
      final recoveryRoute = GoRouterState.of(
        tester.element(find.byKey(const Key('forgotPasswordEmailField'))),
      );
      expect(recoveryRoute.uri.path, AppRoutes.forgotPassword);
      expect(recoveryRoute.uri.query, isEmpty);
      await tester.ensureVisible(
        find.byKey(const Key('forgotPasswordSubmitButton')),
      );
      await tester.tap(find.byKey(const Key('forgotPasswordSubmitButton')));
      await tester.pumpAndSettle();
      expect(repository.forgotPasswordCallCount, 1);
      expect(repository.lastForgotPasswordEmail, 'learner@example.test');
      expect(find.byKey(const Key('authOtpField')), findsOneWidget);
      expect(dependencies.sessionBloc.state, isA<SessionUnauthenticated>());
      await tester.enterText(find.byKey(const Key('authOtpField')), '012345');
      await tester.ensureVisible(find.byKey(const Key('authOtpVerify')));
      await tester.tap(find.byKey(const Key('authOtpVerify')));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.forgotPassword);
      expect(router.state.uri.query, isEmpty);
      await tester.enterText(
        find.byKey(const Key('resetPasswordField')),
        'Password2!',
      );
      await tester.enterText(
        find.byKey(const Key('resetConfirmPasswordField')),
        'Password2!',
      );
      await tester.ensureVisible(find.byKey(const Key('resetPasswordSubmit')));
      await tester.tap(find.byKey(const Key('resetPasswordSubmit')));
      await tester.pumpAndSettle();
      expect(repository.resetPasswordCalls, 1);
      expect(repository.verifyResetCalls, 1);
      expect(repository.loginCallCount, 0);
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('loginEmailField')))
            .controller
            ?.text,
        'learner@example.test',
      );
    },
  );

  testWidgets('/verify-otp is not reachable as a production auth route', (
    tester,
  ) async {
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _RouterTestApp(dependencies: dependencies, router: router),
    );
    dependencies.sessionBloc.add(const SessionRestorationRequested());
    await tester.pumpAndSettle();

    router.go('/verify-otp?challengeId=challenge-1');
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
    expect(find.text('Verify your email'), findsNothing);
  });

  testWidgets('unauthenticated Change Password access redirects to Login', (
    tester,
  ) async {
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _RouterTestApp(dependencies: dependencies, router: router),
    );
    dependencies.sessionBloc.add(const SessionRestorationRequested());
    await tester.pumpAndSettle();

    router.go(AppRoutes.changePassword);
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
    expect(find.text('Change password'), findsNothing);
  });

  testWidgets('Profile information requires an authenticated session', (
    tester,
  ) async {
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      _RouterTestApp(dependencies: dependencies, router: router),
    );
    dependencies.sessionBloc.add(const SessionRestorationRequested());
    await tester.pumpAndSettle();
    router.go(AppRoutes.profileInformation);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.login);
    expect(find.byKey(const Key('profileInformationPage')), findsNothing);
    expect(find.byKey(const Key('loginEmailField')), findsOneWidget);
  });

  testWidgets('Speaking entry preserves the existing Login guard', (
    tester,
  ) async {
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      _RouterTestApp(dependencies: dependencies, router: router),
    );
    dependencies.sessionBloc.add(const SessionRestorationRequested());
    await tester.pumpAndSettle();
    router.go(AppRoutes.speaking);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
    expect(find.byKey(const Key('speakingStart')), findsNothing);
  });

  testWidgets('Settings action opens Change Password route', (tester) async {
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      _RouterTestApp(dependencies: dependencies, router: router),
    );
    router.go(AppRoutes.settings);
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('settingsChangePasswordAction')),
    );
    await tester.tap(find.byKey(const Key('settingsChangePasswordAction')));
    await tester.pumpAndSettle();

    expect(router.canPop(), isTrue);
    expect(find.text('Change password'), findsWidgets);
    expect(find.byKey(const Key('changePasswordSubmitButton')), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
  });

  testWidgets(
    'successful Change Password returns to Settings without changing session',
    (tester) async {
      final repository = FakeAuthenticationRepository(
        changePasswordResult: const Result<void>.success(null),
      );
      final dependencies = await _createDependencies(repository: repository);
      addTearDown(() => _closeDependencies(dependencies));
      dependencies.sessionBloc.add(
        const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
      );
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _RouterTestApp(dependencies: dependencies, router: router),
      );
      router.go(AppRoutes.settings);
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const Key('settingsChangePasswordAction')),
      );
      await tester.tap(find.byKey(const Key('settingsChangePasswordAction')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('changePasswordCurrentPasswordField')),
        'Current1!',
      );
      await tester.enterText(
        find.byKey(const Key('changePasswordNewPasswordField')),
        'Password1!',
      );
      await tester.enterText(
        find.byKey(const Key('changePasswordConfirmPasswordField')),
        'Password1!',
      );
      await tester.tap(find.byKey(const Key('changePasswordSubmitButton')));
      await tester.pumpAndSettle();

      expect(repository.changePasswordCallCount, 1);
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.settings,
      );
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      expect(find.text('Password updated.'), findsOneWidget);
      expect(dependencies.sessionBloc.state, isA<SessionAuthenticated>());
    },
  );

  testWidgets('Practice hub opens the vocabulary learning hub', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      _RouterTestApp(router: router, dependencies: dependencies),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('appShellNavItem-2')));
    await tester.pumpAndSettle();
    final practice = tester.element(find.byType(PracticePage));
    await tester.ensureVisible(find.byKey(const Key('practiceVocabulary')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('practiceVocabulary')));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, AppRoutes.learning);
    expect(find.byType(VocabularyHomePage), findsOneWidget);
    expect(find.text('Vocabulary'), findsWidgets);
    expect(find.text('Coming soon'), findsNothing);
    expect(find.byType(AppBottomNavigationBar), findsNothing);
    expect(router.canPop(), isTrue);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.practice);
    expect(tester.element(find.byType(PracticePage)), same(practice));
    expect(
      tester
          .widget<AppBottomNavigationBar>(find.byType(AppBottomNavigationBar))
          .selectedIndex,
      2,
    );
    final repository =
        getIt<VocabularyRepository>() as VocabularyFakeRepository;
    expect(repository.reviews, isEmpty);
    expect(repository.games, isEmpty);
  });

  testWidgets('AppShell keeps the same bottom bar and branch on rotation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: dependencies.sessionBloc,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    router.go(AppRoutes.home);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byKey(const Key('appShellBottomBar')), findsOneWidget);
    expect(find.byKey(const Key('appShellCenterNavCircle')), findsNothing);
    for (var index = 0; index < 5; index += 1) {
      expect(
        find.descendant(
          of: find.byKey(const Key('appShellBottomBar')),
          matching: find.byKey(Key('appShellNavItem-$index')),
        ),
        findsOneWidget,
      );
    }

    await tester.tap(find.byKey(const Key('appShellNavItem-2')));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.practice);

    final activePracticeLabel = DefaultTextStyle.of(
      tester.element(
        find.descendant(
          of: find.byKey(const Key('appShellNavItem-2')),
          matching: find.text('Practice'),
        ),
      ),
    );
    expect(activePracticeLabel.style.color, AppColors.primary);
    expect(activePracticeLabel.style.fontWeight, FontWeight.w600);

    final shell = tester.element(find.byType(StatefulNavigationShell));
    for (final size in [const Size(844, 390), const Size(390, 844)]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byType(AppBottomNavigationBar), findsOneWidget);
      expect(
        tester
            .widget<AppBottomNavigationBar>(find.byType(AppBottomNavigationBar))
            .selectedIndex,
        2,
      );
      expect(tester.element(find.byType(StatefulNavigationShell)), same(shell));
      expect(router.state.uri.path, AppRoutes.practice);
      expect(tester.takeException(), isNull);
    }

    await tester.tap(find.byKey(const Key('appShellNavItem-0')));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
  });

  testWidgets(
    'mobile AppShell exposes navigation traversal order by shell index',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final dependencies = await _createDependencies();
        addTearDown(() => _closeDependencies(dependencies));
        dependencies.sessionBloc.add(
          const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
        );
        final router = createAppRouter(dependencies);
        addTearDown(router.dispose);

        await tester.pumpWidget(
          BlocProvider<SessionBloc>.value(
            value: dependencies.sessionBloc,
            child: MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        router.go(AppRoutes.home);
        await tester.pumpAndSettle();

        final navKeys = List<Key>.generate(
          5,
          (index) => Key('appShellNavItem-$index'),
        );

        final orderedTraversalGroup = find.ancestor(
          of: find.byKey(navKeys.first),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is FocusTraversalGroup &&
                widget.policy is OrderedTraversalPolicy,
            description: 'ordered FocusTraversalGroup',
          ),
        );
        expect(orderedTraversalGroup, findsOneWidget);

        final semanticsSortOrders = navKeys
            .map((key) => _semanticsSortOrderFor(tester, key))
            .toList();
        final focusTraversalOrders = navKeys
            .map((key) => _focusTraversalOrderFor(tester, key))
            .toList();

        expect(semanticsSortOrders, <double>[0, 1, 2, 3, 4]);
        expect(focusTraversalOrders, <double>[0, 1, 2, 3, 4]);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('unknown routes render localized not-found page', (tester) async {
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);

    await tester.pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: dependencies.sessionBloc,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    router.go('/missing-route');
    await tester.pumpAndSettle();

    expect(find.text('Page not found'), findsWidgets);
    expect(find.text('The page you requested does not exist.'), findsOneWidget);
  });

  testWidgets('/practice/pronunciation renders new Pronunciation Home', (
    tester,
  ) async {
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: dependencies.sessionBloc,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    router.go(AppRoutes.pronunciationList);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('pronunciationHomeScreen')), findsOneWidget);
    expect(
      find.byKey(const Key('pronunciationExerciseListScreen')),
      findsNothing,
    );
  });

  for (final (action, destination) in [
    ('pronunciation', find.byKey(const Key('pronunciationHomeScreen'))),
    ('vocabulary', find.byType(VocabularyListPage)),
    ('games', find.byType(RoundCatalogPage)),
    ('speaking', find.byType(SpeakingPage)),
  ]) {
    testWidgets('Home $action action opens real destination and returns', (
      tester,
    ) async {
      if (action == 'vocabulary') {
        await getIt.unregister<VocabularyRepository>();
        getIt.registerSingleton<VocabularyRepository>(
          _NoDueVocabularyRepository(),
        );
      }
      final dependencies = await _createDependencies();
      final speaking = SpeakingFakeRepository();
      if (action == 'speaking') {
        await _registerSpeakingRecovery(tester);
        getIt.registerSingleton<SpeakingRepository>(speaking);
        getIt.registerSingleton<CustomScenarioRepository>(
          CustomScenarioFakeRepository(),
        );
        getIt.registerSingleton<PermissionRepository>(
          const _UnusedPermissionRepository(),
        );
        addTearDown(() async {
          await getIt.unregister<SpeakingRepository>();
          await getIt.unregister<CustomScenarioRepository>();
          await getIt.unregister<PermissionRepository>();
        });
      }
      addTearDown(() => _closeDependencies(dependencies));
      dependencies.sessionBloc.add(
        const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
      );
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        BlocProvider<SessionBloc>.value(
          value: dependencies.sessionBloc,
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      router.go(AppRoutes.home);
      await tester.pumpAndSettle();

      final home = tester.element(find.byType(HomePage));
      final practice = find.byKey(const Key('appShellNavItem-2'));
      await tester.ensureVisible(practice);
      await tester.tap(practice);
      await tester.pumpAndSettle();
      final entry = find.byKey(
        Key(switch (action) {
          'vocabulary' => 'practiceWords',
          'pronunciation' => 'practicePronunciation',
          'speaking' => 'practiceSpeakingCta',
          _ => 'practiceVocabulary',
        }),
      );
      final practiceScroll = find.descendant(
        of: find.byKey(const PageStorageKey('practiceOverview')),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(entry, 180, scrollable: practiceScroll);
      await tester.pumpAndSettle();
      await tester.tap(entry);
      await tester.pumpAndSettle();
      if (action == 'games') {
        final games = find.byKey(const Key('learnGames'));
        final learningScroll = find.descendant(
          of: find.byKey(const PageStorageKey('learnOverview')),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(games, 180, scrollable: learningScroll);
        await tester.tap(games);
        await tester.pumpAndSettle();
      }

      expect(destination, findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byType(AppBottomNavigationBar), findsNothing);
      expect(speaking.starts, isEmpty);
      expect(speaking.uploads, isEmpty);
      await tester.pageBack();
      await tester.pumpAndSettle();
      if (action == 'games') {
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
      expect(router.state.uri.path, AppRoutes.practice);
      router.go(AppRoutes.home);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.home);
      expect(tester.element(find.byType(HomePage)), same(home));
      expect(
        tester
            .widget<AppBottomNavigationBar>(find.byType(AppBottomNavigationBar))
            .selectedIndex,
        0,
      );
      expect(find.byKey(const Key('homeSuggestions')), findsOneWidget);
    });
  }

  testWidgets('/practice/pronunciation/ipa renders IPA Library', (
    tester,
  ) async {
    await _registerIpaLibraryRouteFake();
    addTearDown(_unregisterIpaLibraryRouteFake);
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: dependencies.sessionBloc,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    router.go(AppRoutes.pronunciationIpaLibrary);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ipaLibraryScreen')), findsOneWidget);
    expect(find.byKey(const Key('pronunciationExerciseList')), findsNothing);
  });

  testWidgets('/practice/pronunciation/bookmarks renders IPA Bookmarks', (
    tester,
  ) async {
    final repository = await _registerIpaLibraryRouteFake();
    addTearDown(_unregisterIpaLibraryRouteFake);
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: dependencies.sessionBloc,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    router.go(AppRoutes.pronunciationBookmarks);
    await tester.pumpAndSettle();

    expect(repository.bookmarksCalls, 1);
    expect(find.byKey(const Key('ipaBookmarksEmpty')), findsOneWidget);
    expect(find.text('Coming soon'), findsNothing);
  });

  testWidgets('/practice/pronunciation/rules renders rules list', (
    tester,
  ) async {
    final repository = await _registerIpaLibraryRouteFake(
      _FakeIpaLibraryPronunciationLearningRepository(
        rules: <PronunciationRule>[_routerRule(id: 70)],
      ),
    );
    addTearDown(_unregisterIpaLibraryRouteFake);
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: dependencies.sessionBloc,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    router.go(AppRoutes.pronunciationRules);
    await tester.pumpAndSettle();

    expect(repository.rulesCalls, hasLength(1));
    expect(find.byKey(const Key('pronunciationRulesScreen')), findsOneWidget);
    expect(find.text('Coming soon'), findsNothing);
  });

  testWidgets('/practice/pronunciation/minimal-pairs renders Minimal Pairs', (
    tester,
  ) async {
    final repository = await _registerIpaLibraryRouteFake(
      _FakeIpaLibraryPronunciationLearningRepository(
        minimalPairs: <IpaMinimalPair>[_routerMinimalPair(id: 80)],
      ),
    );
    addTearDown(_unregisterIpaLibraryRouteFake);
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: dependencies.sessionBloc,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    router.go(AppRoutes.pronunciationMinimalPairs);
    await tester.pumpAndSettle();

    expect(repository.minimalPairsCalls, 1);
    expect(find.byKey(const Key('minimalPairsScreen')), findsOneWidget);
    expect(find.text('Seal versus zeal'), findsOneWidget);
    expect(find.text('Coming soon'), findsNothing);
  });

  testWidgets('/practice/pronunciation/mastery renders IPA Mastery', (
    tester,
  ) async {
    final repository = await _registerIpaLibraryRouteFake(
      _FakeIpaLibraryPronunciationLearningRepository(mastery: _routerMastery()),
    );
    addTearDown(_unregisterIpaLibraryRouteFake);
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: dependencies.sessionBloc,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    router.go(AppRoutes.pronunciationMastery);
    await tester.pumpAndSettle();

    expect(repository.masteryCalls, 1);
    expect(find.byKey(const Key('ipaMasteryScreen')), findsOneWidget);
    expect(find.text('Mastery'), findsWidgets);
    expect(find.text('Coming soon'), findsNothing);
  });

  testWidgets('/practice/pronunciation/rules/:ruleId renders rule detail', (
    tester,
  ) async {
    final repository = await _registerIpaLibraryRouteFake(
      _FakeIpaLibraryPronunciationLearningRepository(
        ruleDetail: _routerRuleDetail(id: 70),
      ),
    );
    addTearDown(_unregisterIpaLibraryRouteFake);
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: dependencies.sessionBloc,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    router.go(AppRoutes.pronunciationRuleDetail(70));
    await tester.pumpAndSettle();

    expect(repository.ruleDetailCalls, <int>[70]);
    expect(
      find.byKey(const Key('pronunciationRuleDetailScreen')),
      findsOneWidget,
    );
    expect(find.text('Coming soon'), findsNothing);
  });

  testWidgets(
    'invalid pronunciation rule detail route id does not call repository',
    (tester) async {
      final repository = await _registerIpaLibraryRouteFake();
      addTearDown(_unregisterIpaLibraryRouteFake);
      final dependencies = await _createDependencies();
      addTearDown(() => _closeDependencies(dependencies));
      dependencies.sessionBloc.add(
        const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
      );
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        BlocProvider<SessionBloc>.value(
          value: dependencies.sessionBloc,
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      router.go('/practice/pronunciation/rules/not-a-number');
      await tester.pumpAndSettle();

      expect(repository.ruleDetailCalls, isEmpty);
      expect(
        find.byKey(const Key('pronunciationRuleDetailInvalidRoute')),
        findsOneWidget,
      );
    },
  );

  testWidgets('/practice/pronunciation/ipa/:phonemeId renders IPA Detail', (
    tester,
  ) async {
    final repository = await _registerIpaLibraryRouteFake(
      _FakeIpaLibraryPronunciationLearningRepository(
        detail: _routerIpaDetail(id: 101),
      ),
    );
    addTearDown(_unregisterIpaLibraryRouteFake);
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: dependencies.sessionBloc,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    router.go(AppRoutes.pronunciationIpaDetail(101));
    await tester.pumpAndSettle();

    expect(repository.detailCalls, <int>[101]);
    expect(find.byKey(const Key('ipaDetailScreen')), findsOneWidget);
    expect(find.byKey(const Key('ipaDetailInvalidRoute')), findsNothing);
  });

  testWidgets('invalid IPA Detail route id does not call repository', (
    tester,
  ) async {
    final repository = await _registerIpaLibraryRouteFake();
    addTearDown(_unregisterIpaLibraryRouteFake);
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: dependencies.sessionBloc,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    router.go('/practice/pronunciation/ipa/not-a-number');
    await tester.pumpAndSettle();

    expect(repository.detailCalls, isEmpty);
    expect(repository.historyCalls, isEmpty);
    expect(find.byKey(const Key('ipaDetailInvalidRoute')), findsOneWidget);
  });

  testWidgets(
    '/practice/pronunciation/ipa/:phonemeId/history renders IPA History',
    (tester) async {
      final repository = await _registerIpaLibraryRouteFake();
      addTearDown(_unregisterIpaLibraryRouteFake);
      final dependencies = await _createDependencies();
      addTearDown(() => _closeDependencies(dependencies));
      dependencies.sessionBloc.add(
        const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
      );
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        BlocProvider<SessionBloc>.value(
          value: dependencies.sessionBloc,
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      router.go(AppRoutes.pronunciationIpaHistory(101));
      await tester.pumpAndSettle();

      // A direct history URL now has its detail page beneath it. Both pages
      // read history through the repository; this fake does not cache reads.
      expect(repository.detailCalls, <int>[101]);
      expect(repository.historyCalls, <int>[101, 101]);
      expect(find.byKey(const Key('ipaHistoryEmpty')), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('ipaDetailScreen')), findsOneWidget);
      expect(router.state.uri.path, AppRoutes.pronunciationIpaDetail(101));
    },
  );

  testWidgets(
    '/practice/pronunciation/ipa/:phonemeId/history/:practiceId renders IPA History Detail',
    (tester) async {
      final repository = await _registerIpaLibraryRouteFake();
      addTearDown(_unregisterIpaLibraryRouteFake);
      final dependencies = await _createDependencies();
      addTearDown(() => _closeDependencies(dependencies));
      dependencies.sessionBloc.add(
        const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
      );
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        BlocProvider<SessionBloc>.value(
          value: dependencies.sessionBloc,
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      router.go(AppRoutes.pronunciationIpaHistoryDetail(101, 52));
      await tester.pumpAndSettle();

      expect(repository.historyDetailCalls, <int>[52]);
      expect(find.byKey(const Key('ipaHistoryDetailLoaded')), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.pronunciationIpaHistory(101));
    },
  );

  testWidgets('invalid IPA History route id does not call repository', (
    tester,
  ) async {
    final repository = await _registerIpaLibraryRouteFake();
    addTearDown(_unregisterIpaLibraryRouteFake);
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: dependencies.sessionBloc,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    router.go('/practice/pronunciation/ipa/not-a-number/history');
    await tester.pumpAndSettle();

    expect(repository.historyCalls, isEmpty);
    expect(find.byKey(const Key('ipaHistoryInvalidRoute')), findsOneWidget);
  });

  testWidgets('old global pronunciation history route is unsupported', (
    tester,
  ) async {
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: dependencies.sessionBloc,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    router.go('/practice/pronunciation/history');
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('pronunciationUnsupportedRouteState')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('ipaHistoryLoaded')), findsNothing);
  });

  testWidgets(
    'legacy dialogue route does not instantiate old dialogue screen',
    (tester) async {
      final dependencies = await _createDependencies();
      addTearDown(() => _closeDependencies(dependencies));
      dependencies.sessionBloc.add(
        const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
      );
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _RouterTestApp(dependencies: dependencies, router: router),
      );
      router.go('/practice/pronunciation/dialogues');
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        '/practice/pronunciation/dialogues',
      );
      expect(
        find.byKey(const Key('pronunciationUnsupportedRouteState')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'legacy global history route does not instantiate old global history',
    (tester) async {
      final dependencies = await _createDependencies();
      addTearDown(() => _closeDependencies(dependencies));
      dependencies.sessionBloc.add(
        const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
      );
      final router = createAppRouter(dependencies);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _RouterTestApp(dependencies: dependencies, router: router),
      );
      router.go('/practice/pronunciation/history');
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        '/practice/pronunciation/history',
      );
      expect(
        find.byKey(const Key('pronunciationUnsupportedRouteState')),
        findsOneWidget,
      );
    },
  );
}

void _navigationTests() {
  setUpAll(loadNavigationCaptureFonts);

  Future<(GoRouter, AppDependencies)> open(
    WidgetTester tester, {
    GlobalKey? boundary,
    Locale locale = const Locale('en'),
    AuthenticationRepository? repository,
    FakeOnboardingRepository? onboardingRepository,
    AdaptiveFakeRepository? adaptiveRepository,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final dependencies = await _createDependencies(
      locale: locale,
      repository: repository,
      onboardingRepository: onboardingRepository,
    );
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: _RouterTestApp(
          dependencies: dependencies,
          router: router,
          adaptiveRepository: adaptiveRepository,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (router, dependencies);
  }

  void selected(WidgetTester tester, int index) {
    expect(
      tester
          .widget<AppBottomNavigationBar>(find.byType(AppBottomNavigationBar))
          .selectedIndex,
      index,
    );
  }

  void hidden(WidgetTester tester) {
    expect(find.byType(AppBottomNavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
  }

  testWidgets('Today Plan session expiry removes protected navigation safely', (
    tester,
  ) async {
    final (router, dependencies) = await open(tester);
    final entry = find.byKey(const Key('homePlanAction'));
    await tester.ensureVisible(entry);
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.byType(TodayPlanPage), findsOneWidget);
    dependencies.sessionBloc.add(const SessionExpiredDetected());
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.login);
    expect(router.canPop(), false);
    expect(find.byType(TodayPlanPage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'seasonal personalization uses the root navigator and keeps Home alive',
    (tester) async {
      final plan = AdaptiveFakeRepository();
      final (router, dependencies) = await open(
        tester,
        adaptiveRepository: plan,
      );
      final home = tester.state(find.byType(HomePage));
      final seasons = tester
          .element(find.byType(HomePage))
          .read<HomeSeasonCubit>();
      await tester.runAsync(seasons.load);
      await tester.pumpAndSettle();
      final reads = plan.calls;
      await tester.tap(find.byKey(const Key('homePersonalizeAction')));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.homePersonalization);
      expect(find.byType(HomePersonalizationPage), findsOneWidget);
      hidden(tester);
      await tester.tap(find.byKey(const Key('chooseSeason-winter')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('applyHomeSeason')));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.home);
      expect(tester.state(find.byType(HomePage)), same(home));
      expect(plan.calls, reads);
      selected(tester, 0);
      await tester.tap(find.byKey(const Key('homePersonalizeAction')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Semantics>(find.byKey(const Key('chooseSeason-winter')))
            .properties
            .selected,
        isTrue,
      );
      dependencies.sessionBloc.add(const SessionExpiredDetected());
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.login);
      expect(router.canPop(), isFalse);
      expect(seasons.isClosed, isTrue);
      expect(find.byType(HomePersonalizationPage), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Home navigation opens Roadmap tab', (tester) async {
    final (router, _) = await open(tester, locale: const Locale('vi'));
    await tester.tap(find.byKey(const Key('appShellNavItem-1')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.roadmap);
    expect(find.byType(RoadmapPage), findsOneWidget);
    selected(tester, 1);
    expect(router.canPop(), false);
    await tester.tap(find.byKey(const Key('appShellNavItem-0')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.home);
    selected(tester, 0);
    expect(tester.takeException(), isNull);
  });

  for (final includeVersion in [true, false]) {
    testWidgets(
      'Today Plan production Roadmap payload opens topic directly, version=$includeVersion',
      (tester) async {
        final json = roadmapRecommendationJson();
        if (!includeVersion) {
          (json['target'] as Map<String, dynamic>).remove('roadmapVersion');
        }
        final adaptive = AdaptiveFakeRepository()
          ..result = Result.success(fixturePlan(activities: [json]));
        final onboarding = FakeOnboardingRepository();
        final (router, _) = await open(
          tester,
          locale: const Locale('vi'),
          onboardingRepository: onboarding,
          adaptiveRepository: adaptive,
        );
        final entry = find.byKey(const Key('homePlanAction'));
        await tester.ensureVisible(entry);
        await tester.tap(entry);
        await tester.pumpAndSettle();
        final action = find.descendant(
          of: find.byType(TodayPlanActivityCard),
          matching: find.text('Bắt đầu'),
        );
        expect(action, findsOneWidget);
        expect(find.text('Chưa hỗ trợ'), findsNothing);
        await tester.ensureVisible(action);
        await tester.tap(action);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(router.state.uri.path, RoundLocations.words(1));
        expect(find.byType(RoundWordsPage), findsOneWidget);
        expect(find.byType(RoadmapPage), findsNothing);
        expect(onboarding.progressCallCount, 0);
        hidden(tester);
        router.pop();
        await tester.pumpAndSettle();
        expect(find.byType(TodayPlanPage), findsOneWidget);
        expect(adaptive.calls, 2);
        hidden(tester);
        router.pop();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppRoutes.home);
        selected(tester, 0);
        expect(router.canPop(), false);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Today Plan target-only IPA identity opens detail and returns', (
    tester,
  ) async {
    await _registerIpaLibraryRouteFake();
    addTearDown(_unregisterIpaLibraryRouteFake);
    final activity = activityJson(payload: {'phonemeId': 101}, status: 'TODO')
      ..['navigation'] = {'route': 'IPA_PHONEME'};
    final adaptive = AdaptiveFakeRepository()
      ..result = Result.success(fixturePlan(activities: [activity]));
    final (router, _) = await open(
      tester,
      locale: const Locale('vi'),
      adaptiveRepository: adaptive,
    );
    final entry = find.byKey(const Key('homePlanAction'));
    await tester.ensureVisible(entry);
    await tester.tap(entry);
    await tester.pumpAndSettle();
    final action = find.descendant(
      of: find.byType(TodayPlanActivityCard),
      matching: find.text('Bắt đầu'),
    );
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.pronunciationIpaDetail(101));
    expect(find.byKey(const Key('ipaDetailScreen')), findsOneWidget);
    hidden(tester);
    expect(tester.takeException(), isNull);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(TodayPlanPage), findsOneWidget);
    expect(adaptive.calls, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Today Plan opens review v2 and refreshes after returning', (
    tester,
  ) async {
    final adaptive = AdaptiveFakeRepository()
      ..result = Result.success(
        fixturePlan(
          activities: [
            activityJson(
              type: 'VOCABULARY_REVIEW',
              route: 'VOCABULARY_REVIEW',
              payload: {'mode': 'SRS'},
              status: 'TODO',
            ),
          ],
        ),
      );
    final (router, _) = await open(
      tester,
      locale: const Locale('en'),
      adaptiveRepository: adaptive,
    );
    final entry = find.byKey(const Key('homePlanAction'));
    await tester.ensureVisible(entry);
    await tester.tap(entry);
    await tester.pumpAndSettle();
    final action = find.descendant(
      of: find.byType(TodayPlanActivityCard),
      matching: find.text(
        AppLocalizations.of(
          tester.element(find.byType(TodayPlanPage)),
        ).homeBegin,
      ),
    );
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(find.byType(ReviewSessionPage), findsOneWidget);
    final review = getIt<ReviewRepository>() as ReviewFakeRepository;
    expect(review.starts, 1);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(TodayPlanPage), findsOneWidget);
    expect(adaptive.calls, 2);
    expect(review.completes, 0);
  });

  for (final (query, known) in [('topicId=3', false), ('wordId=5', true)]) {
    testWidgets('review v2 route forwards $query to its own endpoint', (
      tester,
    ) async {
      final (router, _) = await open(tester);
      router.push('${AppRoutes.vocabularyReview}?$query');
      await tester.pumpAndSettle();
      final review = getIt<ReviewRepository>() as ReviewFakeRepository;
      expect(find.byType(ReviewSessionPage), findsOneWidget);
      expect(review.knowns, known ? 1 : 0);
      expect(review.starts, known ? 0 : 1);
      expect(review.requestedTopic, known ? null : 3);
      hidden(tester);
      router.pop();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.home);
      expect(review.completes, 0);
    });
  }

  testWidgets(
    'Profile account deletion opens Login and removes protected Back stack',
    (tester) async {
      final auth = FakeAuthenticationRepository();
      final (router, _) = await open(tester, repository: auth);
      await tester.tap(find.byKey(const Key('appShellNavItem-4')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('profileDeleteAccount')), findsNothing);
      await tester.tap(find.byKey(const Key('profileSettings')));
      await tester.pumpAndSettle();
      final delete = find.byKey(const Key('profileDeleteAccount'));
      await tester.ensureVisible(delete);
      await tester.pumpAndSettle();
      await tester.tap(delete);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('deleteAccountConfirmButton')));
      await tester.pumpAndSettle();
      expect(auth.deleteAccountCallCount, 1);
      expect(auth.logoutCallCount, 0);
      expect(router.state.uri.path, AppRoutes.login);
      expect(router.canPop(), isFalse);
      expect(find.byKey(const Key('profileDeleteAccount')), findsNothing);
    },
  );

  testWidgets('assignments have independent route and legacy links redirect', (
    tester,
  ) async {
    final (router, _) = await open(tester);
    router.go('/learning/assignments');
    await tester.pumpAndSettle();
    expect(find.byType(WordAssignmentsPage), findsOneWidget);
    expect(find.byType(RoundCatalogPage), findsNothing);
    router.go('${AppRoutes.vocabularyGames}/assignments');
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/learning/assignments');
    expect(find.byType(WordAssignmentsPage), findsOneWidget);
    router.go('${AppRoutes.vocabularyGames}/assignments/3/6');
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/learning/assignments/3/6');
    expect(find.byType(RoundWordsPage), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(WordAssignmentsPage), findsOneWidget);
    router.go(AppRoutes.vocabularyGames);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('roundAssignments')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final source in ['home', 'learn', 'direct']) {
    testWidgets(
      'word round completion preserves $source caller and refreshes words',
      (tester) async {
        final boundary = GlobalKey();
        final (router, _) = await open(
          tester,
          boundary: boundary,
          locale: const Locale('vi'),
        );
        final legacy =
            getIt<VocabularyRepository>() as VocabularyFakeRepository;
        final repo = getIt<MinigameRepository>() as RoundFake;
        if (source == 'direct') {
          router.go('${AppRoutes.vocabularyGame('LISTEN_CHOOSE')}?topicId=1');
        } else {
          if (source == 'home') {
            final practice = find.byKey(const Key('appShellNavItem-2'));
            await tester.ensureVisible(practice);
            await tester.tap(practice);
            await tester.pumpAndSettle();
            await tester.ensureVisible(
              find.byKey(const Key('practiceVocabulary')),
            );
            await tester.tap(find.byKey(const Key('practiceVocabulary')));
            await tester.pumpAndSettle();
          } else {
            router.go(AppRoutes.learning);
            await tester.pumpAndSettle();
          }
          final entry = find.byKey(const Key('learnGames'));
          await tester.ensureVisible(entry);
          await tester.tap(entry);
          await tester.pumpAndSettle();
          expect(find.byType(RoundCatalogPage), findsOneWidget);
          await tester.tap(find.byKey(const Key('vocabTopic-1')));
        }
        await tester.pumpAndSettle();
        final words = tester.element(find.byType(RoundWordsPage));
        expect(repo.wordReads, 1);
        await tester.tap(find.byKey(const Key('roundWord-3')));
        await tester.pumpAndSettle();
        hidden(tester);
        Future<void> dismissReaction() async {
          final dismiss = find.byKey(const Key('wordRoundDismissReaction'));
          if (dismiss.evaluate().isNotEmpty) {
            await tester.tap(dismiss);
            await tester.pumpAndSettle();
          }
        }

        for (var position = 1; position <= 4; position++) {
          await dismissReaction();
          if (position <= 2) {
            final choice = find.byKey(const Key('roundOption-B'));
            await tester.ensureVisible(choice);
            await tester.tap(choice);
          } else if (position == 3) {
            for (final index in [3, 1, 0, 5, 4, 2, 6]) {
              final tile = find.byKey(Key('roundTile-$index'));
              await tester.ensureVisible(tile);
              await tester.tap(tile);
              await tester.pump();
            }
            await tester.tap(find.byKey(const Key('roundPrimary')));
          } else {
            final input = find.byKey(const Key('roundTextAnswer'));
            await tester.ensureVisible(input);
            await tester.enterText(input, 'commute');
            await tester.testTextInput.receiveAction(TextInputAction.done);
            await tester.pump();
            expect(repo.attempts, hasLength(3));
            await tester.tap(find.byKey(const Key('roundPrimary')));
          }
          await tester.pumpAndSettle();
          await dismissReaction();
          expect(repo.attempts, hasLength(position));
          await tester.tap(find.byKey(const Key('roundPrimary')));
          await tester.pumpAndSettle();
        }
        expect(repo.completes, 1);
        expect(repo.attempts.map((a) => a.answer), [
          'B',
          'B',
          'commute',
          'commute',
        ]);
        expect(repo.attempts.map((a) => a.attemptId).toSet(), hasLength(4));
        expect(legacy.games, isEmpty);
        expect(legacy.reviews, isEmpty);
        expect(find.text('100/100'), findsOneWidget);
        await captureNavigation(tester, boundary, 'word-round-result-$source');
        await tester.tap(find.byKey(const Key('roundPrimary')));
        await tester.pumpAndSettle();
        expect(find.byType(WordRoundPage), findsNothing);
        expect(tester.element(find.byType(RoundWordsPage)), same(words));
        expect(repo.wordReads, 2);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.byType(RoundCatalogPage), findsOneWidget);
        final catalog = tester.element(find.byType(RoundCatalogPage));
        final l = AppLocalizations.of(catalog);
        await tester.tap(find.byTooltip(l.vocabHistory));
        await tester.pumpAndSettle();
        expect(find.byType(RoundHistoryPage), findsOneWidget);
        hidden(tester);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(tester.element(find.byType(RoundCatalogPage)), same(catalog));
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        if (source == 'home') {
          router.pop();
          await tester.pumpAndSettle();
          expect(router.state.uri.path, AppRoutes.practice);
          router.go(AppRoutes.home);
          await tester.pumpAndSettle();
          selected(tester, 0);
        } else {
          hidden(tester);
          expect(router.state.uri.path, AppRoutes.learning);
        }
        expect(router.canPop(), isFalse);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Progress word detail returns to the retained filters and Learn caller',
    (tester) async {
      final (router, _) = await open(tester);
      router.go(AppRoutes.learning);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('learnProgressSummary')));
      await tester.pumpAndSettle();
      expect(find.byType(VocabularyProgressPage), findsOneWidget);
      final progress = tester.element(find.byType(VocabularyProgressPage));
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('cat'));
      await tester.tap(find.text('cat'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.vocabularyDetail(1));
      hidden(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        tester.element(find.byType(VocabularyProgressPage)),
        same(progress),
      );
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isTrue,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      hidden(tester);
      expect(router.state.uri.path, AppRoutes.learning);
      expect(router.canPop(), isFalse);
    },
  );

  testWidgets(
    'Profile information is a separate page with preserved Back destination',
    (tester) async {
      final (router, _) = await open(tester);
      await tester.tap(find.byKey(const Key('appShellNavItem-4')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('profileIdentityDetails')), findsNothing);
      expect(find.byKey(const Key('profilePersonalInformation')), findsNothing);
      await tester.tap(find.byKey(const Key('profileSettings')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('profilePersonalInformation')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('profilePersonalInformation')));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.profileInformation);
      expect(find.byKey(const Key('profileInformationPage')), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      hidden(tester);
      await tester.tap(find.byKey(const Key('profileInformationBack')));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.settings);
      hidden(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.profile);
      selected(tester, 4);
      expect(router.canPop(), isFalse);
    },
  );

  testWidgets('Profile information direct entry has a safe Back destination', (
    tester,
  ) async {
    final (router, _) = await open(tester);
    router.go(AppRoutes.profileInformation);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profileInformationPage')), findsOneWidget);
    expect(router.canPop(), isFalse);
    hidden(tester);
    await tester.tap(find.byKey(const Key('profileInformationBack')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.profile);
    selected(tester, 4);
    expect(router.canPop(), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Profile gear owns password action and Back preserves Settings then Profile',
    (tester) async {
      final (router, _) = await open(tester);
      await tester.tap(find.byKey(const Key('appShellNavItem-4')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('settingsChangePasswordAction')),
        findsNothing,
      );
      await tester.tap(find.byKey(const Key('profileSettings')));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.settings);
      hidden(tester);
      final password = find.byKey(const Key('settingsChangePasswordAction'));
      await tester.ensureVisible(password);
      await tester.pumpAndSettle();
      await tester.tap(password);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.changePassword);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.settings);
      hidden(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.profile);
      selected(tester, 4);
      expect(router.canPop(), isFalse);
    },
  );

  for (final (key, route) in [
    ('settingsAppearance', AppRoutes.settingsAppearance),
    ('settingsLanguage', AppRoutes.settingsLanguage),
  ]) {
    testWidgets(
      '$key pushes a protected detail and direct entry preserves Back',
      (tester) async {
        final (router, _) = await open(tester);
        router.go(AppRoutes.settings);
        await tester.pumpAndSettle();
        final action = find.byKey(Key(key));
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        await tester.tap(action);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, route);
        hidden(tester);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppRoutes.settings);
        router.go(route);
        await tester.pumpAndSettle();
        hidden(tester);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppRoutes.settings);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppRoutes.profile);
        selected(tester, 4);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'IPA bookmarks detail returns to bookmarks and refreshes membership',
    (tester) async {
      final repo = await _registerIpaLibraryRouteFake();
      addTearDown(_unregisterIpaLibraryRouteFake);
      repo.bookmarks = const [IpaBookmark(phonemeId: 101, symbol: '/i:/')];
      final (router, _) = await open(tester);
      router.go(AppRoutes.pronunciationBookmarks);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ipaBookmarkCard-101')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('ipaDetailScreen')), findsOneWidget);
      repo.bookmarks = const [];
      final reads = repo.bookmarksCalls;
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.pronunciationBookmarks);
      expect(find.byKey(const Key('ipaBookmarksEmpty')), findsOneWidget);
      expect(repo.bookmarksCalls, reads + 1);
      await tester.tap(
        find.byKey(const Key('ipaBookmarksBrowseLibraryAction')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('ipaLibraryScreen')), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('ipaBookmarksEmpty')), findsOneWidget);
      hidden(tester);
    },
  );

  for (final source in [
    AppRoutes.pronunciationMastery,
    AppRoutes.progressPronunciation,
  ]) {
    testWidgets('IPA detail history and practice retain $source caller', (
      tester,
    ) async {
      await _registerIpaLibraryRouteFake();
      addTearDown(_unregisterIpaLibraryRouteFake);
      getIt.registerSingleton<PermissionRepository>(
        const _ReadOnlyPermissionRepository(),
      );
      addTearDown(() => getIt.unregister<PermissionRepository>());
      final (router, _) = await open(tester);
      router.go(source);
      await tester.pumpAndSettle();
      final mastery = tester.element(find.byKey(const Key('ipaMasteryScreen')));
      await tester.scrollUntilVisible(
        find.byKey(const Key('ipaMasteryRow-101')),
        200,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('ipaMasteryScreen')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('ipaMasteryRow-101')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('ipaMasteryRow-101')).hitTestable(),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('ipaMasteryRow-101')));
      await tester.pumpAndSettle();
      final detail = tester.element(find.byKey(const Key('ipaDetailScreen')));
      await tester.tap(find.byKey(const Key('ipaDetailHistoryAction')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('ipaHistoryEmpty')), findsOneWidget);
      hidden(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        tester.element(find.byKey(const Key('ipaDetailScreen'))),
        same(detail),
      );
      await tester.ensureVisible(
        find.byKey(const Key('ipaPracticeExampleButton-10')),
      );
      await tester.tap(find.byKey(const Key('ipaPracticeExampleButton-10')));
      await tester.pumpAndSettle();
      hidden(tester);
      expect(
        router.state.uri.path,
        AppRoutes.pronunciationIpaPractice(101, 10),
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        tester.element(find.byKey(const Key('ipaDetailScreen'))),
        same(detail),
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        tester.element(find.byKey(const Key('ipaMasteryScreen'))),
        same(mastery),
      );
      hidden(tester);
    });
  }

  testWidgets('catalog detail without snapshot falls back to catalog', (
    tester,
  ) async {
    getIt.registerSingleton<ClassroomRepository>(ClassroomFake());
    addTearDown(() => getIt.unregister<ClassroomRepository>());
    final (router, _) = await open(tester);
    unawaited(router.push<void>(ClassroomLocations.catalogDetail(20)));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, ClassroomLocations.classes);
    expect(router.state.uri.queryParameters['view'], 'catalog');
    expect(find.byKey(const Key('courseCatalogDetail')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final action in ['homePlanAction', 'homeRecommendationAction']) {
    testWidgets('Home $action vocabulary Back returns to Home', (tester) async {
      await getIt.unregister<VocabularyRepository>();
      getIt.registerSingleton<VocabularyRepository>(
        _NoDueVocabularyRepository(),
      );
      final (router, _) = await open(
        tester,
        adaptiveRepository: AdaptiveFakeRepository()
          ..result = Result.success(fixturePlan(activities: [])),
      );
      final home = tester.element(find.byType(HomePage));
      final button = find.byKey(Key(action));
      if (action == 'homeRecommendationAction') {
        final carousel = find.byKey(const Key('homeSuggestions'));
        await tester.ensureVisible(carousel);
        await tester.pumpAndSettle();
        await tester.drag(
          carousel,
          Offset(tester.getSize(carousel).width * .8, 0),
        );
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(
        router.state.uri.path,
        action == 'homePlanAction'
            ? AppRoutes.todayPlan
            : AppRoutes.vocabularyWords,
      );
      hidden(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.home);
      expect(tester.element(find.byType(HomePage)), same(home));
      selected(tester, 0);
    });
  }

  for (final (action, description) in [
    ('homePlanAction', 'Home Today Plan'),
    ('homeRecommendationAction', 'Home contextual review'),
  ]) {
    testWidgets('$description exit returns Home without a learning mutation', (
      tester,
    ) async {
      final (router, _) = await open(
        tester,
        adaptiveRepository: AdaptiveFakeRepository()
          ..result = Result.success(fixturePlan(activities: [])),
      );
      final home = tester.element(find.byType(HomePage));
      final entry = find.byKey(Key(action));
      if (action == 'homeRecommendationAction') {
        final carousel = find.byKey(const Key('homeSuggestions'));
        await tester.ensureVisible(carousel);
        await tester.pumpAndSettle();
        await tester.drag(
          carousel,
          Offset(tester.getSize(carousel).width * .8, 0),
        );
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      if (action == 'homePlanAction') {
        expect(router.state.uri.path, AppRoutes.todayPlan);
        expect(find.byType(TodayPlanPage), findsOneWidget);
        hidden(tester);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppRoutes.home);
        expect(tester.element(find.byType(HomePage)), same(home));
        selected(tester, 0);
        return;
      }
      expect(router.state.uri.path, AppRoutes.vocabularyReview);
      expect(find.byType(ReviewSessionPage), findsOneWidget);
      hidden(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(tester.element(find.byType(HomePage)), same(home));
      selected(tester, 0);
      final repo = getIt<VocabularyRepository>() as VocabularyFakeRepository;
      expect(repo.reviews, isEmpty);
      expect(repo.games, isEmpty);
      final review = getIt<ReviewRepository>() as ReviewFakeRepository;
      expect(review.submissions, isEmpty);
      expect(review.completes, 0);
    });
  }

  testWidgets('root queries keep tabs and pushed detail routes hide them', (
    tester,
  ) async {
    await _registerIpaLibraryRouteFake();
    addTearDown(_unregisterIpaLibraryRouteFake);
    final (router, _) = await open(tester);
    for (final (root, index, paths) in [
      (
        AppRoutes.practice,
        2,
        [
          AppRoutes.learning,
          AppRoutes.vocabularyTopics,
          AppRoutes.vocabularyTopic(1),
          AppRoutes.vocabularyWords,
          AppRoutes.vocabularyDetail(1),
          AppRoutes.vocabularyGames,
        ],
      ),
      (
        AppRoutes.practice,
        2,
        [
          AppRoutes.pronunciationList,
          AppRoutes.pronunciationIpaLibrary,
          AppRoutes.pronunciationIpaDetail(101),
          AppRoutes.pronunciationIpaHistory(101),
          AppRoutes.pronunciationRules,
          AppRoutes.pronunciationRuleDetail(70),
          AppRoutes.pronunciationMinimalPairs,
          AppRoutes.pronunciationMastery,
          AppRoutes.pronunciationBookmarks,
        ],
      ),
      (
        AppRoutes.progress,
        3,
        [
          AppRoutes.progressVocabulary,
          AppRoutes.progressHistory,
          AppRoutes.progressPronunciation,
        ],
      ),
      (AppRoutes.profile, 4, [AppRoutes.settings, AppRoutes.changePassword]),
    ]) {
      router.go('$root?source=fixture');
      await tester.pumpAndSettle();
      selected(tester, index);
      for (final path in paths) {
        final result = router.push<void>(path);
        await tester.pumpAndSettle();
        hidden(tester);
        expect(find.byType(BackButton), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        await result;
        selected(tester, index);
        expect(tester.takeException(), isNull);
      }
    }
    final repo = getIt<VocabularyRepository>() as VocabularyFakeRepository;
    expect(repo.reviews, isEmpty);
    expect(repo.games, isEmpty);
  });

  testWidgets(
    'Progress category routes preserve the overview and hide shell navigation',
    (tester) async {
      final (router, _) = await open(tester);
      final progress = getIt<LearningProgressRepository>() as ProgressFake;
      router.go(AppRoutes.progress);
      await tester.pumpAndSettle();
      selected(tester, 3);
      expect(progress.summaryCalls, 2);
      expect(progress.profileCalls, 1);
      expect(progress.historyCalls, [ProgressRange.week]);
      expect(progress.milestoneCalls, 0);
      for (final (key, path) in [
        ('progressActivityEntry', AppRoutes.progressActivity),
        ('progressSkillsEntry', AppRoutes.progressSkills),
        ('progressMilestonesEntry', AppRoutes.progressMilestones),
      ]) {
        final reads = progress.summaryCalls;
        final profileReads = progress.profileCalls;
        final historyReads = progress.historyCalls.length;
        await tester.scrollUntilVisible(
          find.byKey(Key(key)),
          180,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(Key(key)));
        await tester.pumpAndSettle();
        hidden(tester);
        expect(router.state.uri.path, path);
        expect(progress.summaryCalls, reads);
        expect(progress.profileCalls, profileReads);
        expect(progress.historyCalls.length, historyReads);
        expect(find.byKey(const Key('progressPinnedHeader')), findsNothing);
        await tester.pageBack();
        await tester.pumpAndSettle();
        selected(tester, 3);
        expect(router.state.uri.path, AppRoutes.progress);
        expect(progress.summaryCalls, reads + 1);
      }
      expect(progress.profileCalls, 4);
      expect(progress.historyCalls, List.filled(4, ProgressRange.week));
      expect(progress.milestoneCalls, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Profile roadmap shortcut switches tab without duplicating Roadmap',
    (tester) async {
      final (router, _) = await open(tester);
      await tester.tap(find.byKey(const Key('appShellNavItem-4')));
      await tester.pumpAndSettle();
      final profile = tester.element(find.byType(ProfilePage));
      final shortcut = find.byKey(const Key('profileRoadmap'));
      await tester.ensureVisible(shortcut);
      await tester.pumpAndSettle();
      await tester.tap(shortcut);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.roadmap);
      selected(tester, 1);
      expect(find.byType(RoadmapPage), findsOneWidget);
      expect(router.canPop(), isFalse);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byKey(const Key('appShellNavItem-4')));
        await tester.pumpAndSettle();
        selected(tester, 4);
        expect(router.state.uri.path, AppRoutes.profile);
        expect(tester.element(find.byType(ProfilePage)), same(profile));
        expect(find.byType(RoadmapPage), findsNothing);
        await tester.tap(find.byKey(const Key('appShellNavItem-1')));
        await tester.pumpAndSettle();
        selected(tester, 1);
        expect(find.byType(RoadmapPage), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Tapping the ability card keeps the profile tab open', (
    tester,
  ) async {
    final (router, _) = await open(tester);
    await tester.tap(find.byKey(const Key('appShellNavItem-4')));
    await tester.pumpAndSettle();
    final profile = tester.element(find.byType(ProfilePage));
    final score = find.byKey(const Key('profileMastery'));
    await tester.ensureVisible(score);
    await tester.pumpAndSettle();
    await tester.tap(score);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.profile);
    selected(tester, 4);
    expect(tester.element(find.byType(ProfilePage)), same(profile));
    expect(router.canPop(), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Profile discards pending assessment on session expiration', (
    tester,
  ) async {
    final (router, dependencies) = await open(tester);
    final progress = getIt<LearningProgressRepository>() as ProgressFake;
    progress.pendingProfile = Completer<Result<LearnerProfile>>();
    progress.pendingSummary = Completer<Result<LearningProgressSummary>>();
    router.go(AppRoutes.profile);
    await tester.pump();
    await tester.pump();
    final reads = progress.profileCalls;
    dependencies.sessionBloc.add(const SessionExpiredDetected());
    await tester.pumpAndSettle();
    progress.pendingProfile!.complete(Result.success(progress.learner));
    progress.pendingSummary!.complete(Result.success(progress.overview));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.login);
    expect(find.byKey(const Key('profileLearningOverview')), findsNothing);
    expect(progress.profileCalls, reads);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Progress discards pending account data on session expiration', (
    tester,
  ) async {
    final (router, dependencies) = await open(tester);
    final progress = getIt<LearningProgressRepository>() as ProgressFake;
    progress.pendingSummary = Completer<Result<LearningProgressSummary>>();
    router.go(AppRoutes.progress);
    await tester.pump();
    await tester.pump();
    final requests = progress.summaryCalls;
    expect(requests, 2);
    dependencies.sessionBloc.add(const SessionExpiredDetected());
    await tester.pumpAndSettle();
    progress.pendingSummary!.complete(Result.success(progress.overview));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.login);
    expect(progress.summaryCalls, requests);
    expect(find.byKey(const Key('progressOverviewCard')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'full-screen list preserves scroll on detail Back and Progress reads on tab returns',
    (tester) async {
      final repo = getIt<VocabularyRepository>() as VocabularyFakeRepository;
      final cache = SwrCache();
      await cache.activateAccount('learner');
      await getIt.unregister<VocabularyRepository>();
      getIt.registerSingleton<VocabularyRepository>(
        CachedVocabularyRepository(repo, cache),
      );
      final (router, _) = await open(tester);
      repo.words = List.generate(
        50,
        (i) => VocabularyWord(id: i + 1, word: 'word$i'),
      );
      router.go(AppRoutes.vocabularyWords);
      await tester.pumpAndSettle();
      final list = find
          .descendant(
            of: find.byKey(const PageStorageKey('vocabularyPagedList')),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.drag(list, const Offset(0, -600));
      await tester.pumpAndSettle();
      final state = tester.state<ScrollableState>(list);
      final offset = state.position.pixels;
      expect(offset, greaterThan(0));
      final reads = repo.searches.length;
      hidden(tester);
      unawaited(router.push(AppRoutes.vocabularyDetail(1)));
      await tester.pumpAndSettle();
      hidden(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(tester.state<ScrollableState>(list), same(state));
      expect(state.position.pixels, offset);
      expect(repo.searches.length, reads);
      hidden(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      hidden(tester);
      expect(router.state.uri.path, AppRoutes.learning);
      await tester.pageBack();
      await tester.pumpAndSettle();
      selected(tester, 2);
      await tester.tap(find.byKey(const Key('appShellNavItem-3')));
      await tester.pumpAndSettle();
      final summaries = repo.summaries;
      final progress = getIt<LearningProgressRepository>() as ProgressFake;
      final progressReads = progress.summaryCalls;
      for (final index in [4, 3, 3]) {
        await tester.tap(find.byKey(Key('appShellNavItem-$index')));
        await tester.pumpAndSettle();
      }
      expect(repo.summaries, summaries);
      // Profile reads its snapshot once; returning to Progress refreshes once.
      expect(progress.summaryCalls, progressReads + 2);
    },
  );

  testWidgets(
    'five root tabs retain repeated taps and nested Learn hides navigation',
    (tester) async {
      final (router, _) = await open(tester);
      final repo = getIt<VocabularyRepository>() as VocabularyFakeRepository;
      for (final (index, path) in [
        (1, AppRoutes.roadmap),
        (2, AppRoutes.practice),
        (3, AppRoutes.progress),
        (4, AppRoutes.profile),
        (0, AppRoutes.home),
      ]) {
        await tester.tap(find.byKey(Key('appShellNavItem-$index')));
        await tester.pumpAndSettle();
        selected(tester, index);
        expect(router.routeInformationProvider.value.uri.path, path);
      }
      router.go(AppRoutes.practice);
      await tester.pumpAndSettle();
      selected(tester, 2);
      final searches = repo.searches.length;
      final summaries = repo.summaries;
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(const Key('appShellNavItem-2')));
        await tester.pumpAndSettle();
      }
      expect(repo.searches.length, searches);
      expect(repo.summaries, summaries);
      router.go('${AppRoutes.vocabularyWords}/1');
      await tester.pumpAndSettle();
      hidden(tester);
      expect(repo.reviews, isEmpty);
      expect(repo.games, isEmpty);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(VocabularyListPage), findsOneWidget);
      hidden(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      hidden(tester);
      expect(router.state.uri.path, AppRoutes.learning);
      await tester.pageBack();
      await tester.pumpAndSettle();
      selected(tester, 2);
    },
  );

  for (final (legacy, canonical, index) in [
    ('/settings', AppRoutes.settings, 4),
    ('/settings/change-password', AppRoutes.changePassword, 4),
    ('/learning/vocabulary/progress', AppRoutes.progressVocabulary, 3),
    ('/learning/vocabulary/game-history', AppRoutes.progressHistory, 3),
    ('/learning/vocabulary', AppRoutes.learning, 2),
  ]) {
    testWidgets('legacy $legacy retains IA context and safe Back', (
      tester,
    ) async {
      final (router, _) = await open(tester);
      router.go(legacy);
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, canonical);
      hidden(tester);
      if (canonical == AppRoutes.learning) {
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppRoutes.practice);
        selected(tester, index);
      }
      while (router.canPop()) {
        await tester.pageBack();
        await tester.pumpAndSettle();
        if (router.canPop()) {
          hidden(tester);
        } else {
          selected(tester, index);
        }
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'Speaking legacy selection is full-screen and retains its owner under an overlay',
    (tester) async {
      await _registerSpeakingRecovery(tester);
      final speaking = SpeakingFakeRepository();
      final custom = CustomScenarioFakeRepository();
      getIt.registerSingleton<SpeakingRepository>(speaking);
      getIt.registerSingleton<CustomScenarioRepository>(custom);
      getIt.registerSingleton<AdaptiveLearningRepository>(
        AdaptiveFakeRepository(),
      );
      getIt.registerSingleton<PermissionRepository>(
        const _UnusedPermissionRepository(),
      );
      addTearDown(() async {
        await getIt.unregister<SpeakingRepository>();
        await getIt.unregister<CustomScenarioRepository>();
        await getIt.unregister<PermissionRepository>();
        await getIt.unregister<AdaptiveLearningRepository>();
      });
      final (router, _) = await open(tester);
      router.go('/learning/speaking');
      await tester.pumpAndSettle();
      hidden(tester);
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.speaking,
      );
      final element = tester.element(find.byType(SpeakingPage));
      unawaited(router.push(AppRoutes.premium));
      await tester.pumpAndSettle();
      hidden(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      hidden(tester);
      expect(tester.element(find.byType(SpeakingPage)), same(element));
      final history = find.byKey(const Key('speakingHistoryAction'));
      expect(history, findsOneWidget);
      await tester.tap(history);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.speakingHistory);
      hidden(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.speaking);
      expect(tester.element(find.byType(SpeakingPage)), same(element));
      expect(speaking.starts, isEmpty);
      expect(speaking.uploads, isEmpty);
      expect(speaking.texts, isEmpty);
      expect(speaking.processingRetries, isEmpty);
      unawaited(router.push(AppRoutes.speakingScenarioCreate));
      await tester.pumpAndSettle();
      expect(find.byType(ScenarioEditorPage), findsOneWidget);
      hidden(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(tester.element(find.byType(SpeakingPage)), same(element));
      expect(custom.usageReads, 0);
      router.go(AppRoutes.speakingScenarios);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.speaking);
      expect(router.state.uri.queryParameters['tab'], 'mine');
      expect(find.byKey(const Key('speakingTabMine')), findsOneWidget);
      expect(custom.requests, [0]);
      await tester.pageBack();
      await tester.pumpAndSettle();
      selected(tester, 2);
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.practice,
      );
    },
  );

  testWidgets(
    'IPA and Progress direct routes hide navigation until their roots',
    (tester) async {
      await _registerIpaLibraryRouteFake();
      addTearDown(_unregisterIpaLibraryRouteFake);
      final (router, _) = await open(tester);
      for (final (path, index) in [
        (AppRoutes.pronunciationIpaDetail(101), 2),
        (AppRoutes.progressPronunciation, 3),
      ]) {
        router.go(path);
        await tester.pumpAndSettle();
        hidden(tester);
        while (router.canPop()) {
          await tester.pageBack();
          await tester.pumpAndSettle();
          if (router.canPop()) hidden(tester);
        }
        selected(tester, index);
      }
    },
  );

  testWidgets('review v2 is full-screen and exits without completing', (
    tester,
  ) async {
    final (router, _) = await open(tester);
    final repo = getIt<ReviewRepository>() as ReviewFakeRepository;
    router.go('/learning/vocabulary/review');
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomNavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(repo.submissions, isEmpty);
    expect(repo.completes, 0);
    expect(find.byType(NexLingoDialog), findsNothing);
    hidden(tester);
    expect(router.state.uri.path, AppRoutes.learning);
  });

  testWidgets(
    'legacy flashcards retain the guarded exit and never submit on leaving',
    (tester) async {
      final (router, _) = await open(tester);
      final repo = getIt<VocabularyRepository>() as VocabularyFakeRepository;
      router.go(AppRoutes.vocabularyFlashcards);
      await tester.pumpAndSettle();
      hidden(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(NexLingoDialog), findsOneWidget);
      final l = AppLocalizations.of(
        tester.element(find.byType(NexLingoDialog)),
      );
      await tester.tap(find.text(l.vocabStay));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.vocabularyFlashcards);
      expect(find.byType(NexLingoDialog), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.vocabLeave));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.learning);
      expect(repo.reviews, isEmpty);
      expect(repo.games, isEmpty);
    },
  );

  for (final (width, height, scale) in [
    (320.0, 568.0, 1.0),
    (320.0, 568.0, 1.6),
    (360.0, 780.0, 1.0),
    (390.0, 844.0, 1.0),
    (430.0, 932.0, 1.0),
    (1024.0, 768.0, 1.0),
  ]) {
    for (final language in ['en', 'vi']) {
      testWidgets('rendered five tabs $width/$scale/$language', (tester) async {
        final previousShadows = debugDisableShadows;
        try {
          if (const bool.fromEnvironment('NAVIGATION_CAPTURE')) {
            debugDisableShadows = false;
          }
          tester.view.physicalSize = Size(width, height);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final deps = await _createDependencies(
            locale: Locale(language),
            onboardingRepository: FakeOnboardingRepository(
              progressLoader: () async => Result.success(_completedRoadmap()),
            ),
          );
          addTearDown(() => _closeDependencies(deps));
          deps.sessionBloc.add(
            const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
          );
          final router = createAppRouter(deps);
          addTearDown(router.dispose);
          final boundary = GlobalKey();
          await tester.pumpWidget(
            RepaintBoundary(
              key: boundary,
              child: _RouterTestApp(
                dependencies: deps,
                router: router,
                scale: scale,
                inset: 24,
                dark: width == 430,
              ),
            ),
          );
          await tester.pumpAndSettle();
          for (var index = 0; index < 5; index++) {
            await tester.tap(find.byKey(Key('appShellNavItem-$index')));
            await tester.pumpAndSettle();
            selected(tester, index);
            final rootScroll = find
                .byWidgetPredicate(
                  (widget) =>
                      widget is Scrollable &&
                      widget.axisDirection == AxisDirection.down,
                )
                .first;
            expect(
              tester.getRect(rootScroll).bottom,
              closeTo(height, .01),
              reason:
                  'Tab $index must scroll behind the floating bar and gesture area',
            );
            if (index == 0) {
              expect(find.byIcon(Icons.home_rounded), findsOneWidget);
            }
            for (var item = 0; item < 5; item++) {
              final target = find.byKey(Key('appShellNavItem-$item'));
              expect(target.hitTestable(), findsOneWidget);
              expect(
                tester.getSize(target).shortestSide,
                greaterThanOrEqualTo(48),
              );
              expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
              expect(
                tester.getRect(target).bottom,
                lessThanOrEqualTo(height - 24),
              );
            }
            await captureNavigation(
              tester,
              boundary,
              '${width.toInt()}-$scale-$language-tab$index',
            );
            final scrollState = tester.state<ScrollableState>(rootScroll);
            scrollState.position.jumpTo(scrollState.position.maxScrollExtent);
            await tester.pumpAndSettle();
            if (index == 1) {
              final summit = find.byKey(
                const Key('roadmapSummitDetailsButton'),
                skipOffstage: false,
              );
              expect(
                summit.hitTestable(),
                findsOneWidget,
                reason:
                    'Summit ${tester.getRect(summit)}, viewport '
                    '${tester.getRect(rootScroll)}, navigation '
                    '${tester.getRect(find.byKey(const Key('appShellNavSurface')))}, '
                    'scroll ${scrollState.position.pixels}/'
                    '${scrollState.position.maxScrollExtent}',
              );
              expect(
                tester.getBottomLeft(summit).dy,
                lessThanOrEqualTo(
                  tester
                      .getTopLeft(find.byKey(const Key('appShellNavSurface')))
                      .dy,
                ),
                reason: 'The final milestone must clear floating navigation',
              );
            } else if (index > 0) {
              final list = find.ancestor(
                of: rootScroll,
                matching: find.byType(ListView),
              );
              final trailing = list.evaluate().isNotEmpty
                  ? tester
                        .widget<ListView>(list.first)
                        .padding!
                        .resolve(TextDirection.ltr)
                        .bottom
                  : tester
                        .widget<SliverPadding>(find.byType(SliverPadding).first)
                        .padding
                        .resolve(TextDirection.ltr)
                        .bottom;
              expect(
                trailing,
                greaterThanOrEqualTo(
                  height -
                      tester
                          .getTopLeft(
                            find.byKey(const Key('appShellNavSurface')),
                          )
                          .dy,
                ),
                reason:
                    'Tab $index must let its last content clear the floating bar',
              );
            }
            await captureNavigation(
              tester,
              boundary,
              '${width.toInt()}-$scale-$language-tab$index-scrolled',
            );
            if (index == 2) {
              final result = router.push<void>(AppRoutes.vocabularyWords);
              await tester.pumpAndSettle();
              hidden(tester);
              final page = tester.getRect(find.byType(VocabularyListPage));
              expect(page.left, 0);
              expect(page.right, width);
              expect(page.bottom, height);
              await captureNavigation(
                tester,
                boundary,
                '${width.toInt()}-$scale-$language-fullscreen-words',
              );
              await tester.binding.handlePopRoute();
              await tester.pumpAndSettle();
              await result;
              selected(tester, 2);
            }
            expect(tester.takeException(), isNull);
          }
          for (final index in [3, 0, 2, 0]) {
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures();
            await tester.pump();
            await tester.tap(find.byKey(Key('appShellNavItem-$index')));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 80));
            final slide = tester.widget<FractionalTranslation>(
              find.byKey(ValueKey('appShellBranchSlide-$index')),
            );
            expect(slide.translation.dx.abs(), inExclusiveRange(0, 1));
            if (index == 0) {
              await captureNavigation(
                tester,
                boundary,
                '${width.toInt()}-$scale-$language-return-home-mid-slide',
              );
            }
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(disableAnimations: true);
            await tester.pumpAndSettle();
            selected(tester, index);
            expect(tester.takeException(), isNull);
          }
          router.go(AppRoutes.settings);
          await tester.pumpAndSettle();
          hidden(tester);
          await captureNavigation(
            tester,
            boundary,
            '${width.toInt()}-$scale-$language-settings',
          );
          expect(tester.takeException(), isNull);
        } finally {
          debugDisableShadows = previousShadows;
        }
      });
    }
  }
}

double _semanticsSortOrderFor(WidgetTester tester, Key key) {
  final semanticsFinder = find.descendant(
    of: find.byKey(key),
    matching: find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.label != null,
      description: 'labeled Semantics',
    ),
  );
  expect(semanticsFinder, findsOneWidget);
  final semantics = tester.widget<Semantics>(semanticsFinder);
  final sortKey = semantics.properties.sortKey;
  expect(sortKey, isA<OrdinalSortKey>());
  return (sortKey! as OrdinalSortKey).order;
}

double _focusTraversalOrderFor(WidgetTester tester, Key key) {
  final orderFinder = find.descendant(
    of: find.byKey(key),
    matching: find.byType(FocusTraversalOrder),
    matchRoot: true,
  );
  expect(orderFinder, findsOneWidget);
  final focusOrder = tester.widget<FocusTraversalOrder>(orderFinder).order;
  expect(focusOrder, isA<NumericFocusOrder>());
  return (focusOrder as NumericFocusOrder).order;
}

final class _NoDueVocabularyRepository extends VocabularyFakeRepository {
  @override
  Future<Result<VocabularySummary>> getSummary() async => const Result.success(
    VocabularySummary(total: 4, masteredCount: 0, dueTodayCount: 0),
  );
}

final class _RouterTestApp extends StatefulWidget {
  const _RouterTestApp({
    required this.dependencies,
    this.router,
    this.scale = 1,
    this.inset = 0,
    this.dark = false,
    this.disableAnimations,
    this.adaptiveRepository,
    this.finalRepository,
  });

  final AppDependencies dependencies;
  final GoRouter? router;
  final double scale, inset;
  final bool dark;
  final bool? disableAnimations;
  final AdaptiveFakeRepository? adaptiveRepository;
  final FinalAssessmentRepository? finalRepository;

  @override
  State<_RouterTestApp> createState() => _RouterTestAppState();
}

final class _RouterTestAppState extends State<_RouterTestApp> {
  AppDependencies get dependencies => widget.dependencies;
  GoRouter? get router => widget.router;
  double get scale => widget.scale;
  double get inset => widget.inset;
  bool get dark => widget.dark;
  bool? get disableAnimations => widget.disableAnimations;
  late final LoginBloc _loginBloc = LoginBloc(
    login: dependencies.loginUseCase,
    exchangeOAuthCode: dependencies.exchangeOAuthCode,
    oauthBrowser: dependencies.oauthBrowser,
  );
  final _chat = ChatFake();
  final _chatRealtime = ChatRealtimeFake();

  @override
  void dispose() {
    unawaited(_loginBloc.close());
    unawaited(_chatRealtime.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthenticationFlow(
      loginBloc: _loginBloc,
      sessionBloc: dependencies.sessionBloc,
      oauthBrowser: dependencies.oauthBrowser,
      child: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<SessionBloc>.value(value: dependencies.sessionBloc),
          BlocProvider<ThemeCubit>.value(value: dependencies.themeCubit),
          BlocProvider<LocaleCubit>.value(value: dependencies.localeCubit),
        ],
        child: ChatScope(
          repository: _chat,
          realtime: _chatRealtime,
          session: dependencies.sessionBloc,
          child: FinalAssessmentScope(
            repository: widget.finalRepository,
            onboarding: dependencies.onboardingRepository,
            child: SeasonalHomeScope(
              child: AdaptiveLearningScope(
                repository:
                    widget.adaptiveRepository ?? AdaptiveFakeRepository(),
                child: MaterialApp.router(
                  debugShowCheckedModeBanner: false,
                  title: 'Nexlingo',
                  routerConfig: router ?? createAppRouter(dependencies),
                  locale: dependencies.localeCubit.state.locale,
                  theme: navigationCaptureTheme(
                    dark ? AppTheme.dark() : AppTheme.light(),
                  ),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(scale),
                      disableAnimations: disableAnimations,
                      padding: EdgeInsets.only(bottom: inset),
                      viewPadding: EdgeInsets.only(bottom: inset),
                    ),
                    child: AppNotificationHost(
                      child: child ?? const SizedBox(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _registerSpeakingRecovery(WidgetTester tester) async {
  final directory = await tester.runAsync(
    () => Directory.systemTemp.createTemp('nexlingo-router-speaking-'),
  );
  final tokens = TokenManager(FakeTokenStorage());
  await tokens.establishSession(
    TokenPair(
      accessToken: 'router-access',
      refreshToken: 'router-refresh',
      snapshot: SessionSnapshot(
        userId: DemoAuthenticatedUsers.learner.id,
        fullName: DemoAuthenticatedUsers.learner.fullName,
        email: DemoAuthenticatedUsers.learner.email,
        updatedAt: DateTime.utc(2026, 10, 30),
      ),
    ),
  );
  getIt.registerSingleton<TokenManager>(tokens);
  getIt.registerSingleton<SpeakingRecoveryStorage>(
    SpeakingRecoveryStorage(supportDirectory: () async => directory!),
  );
  addTearDown(() async {
    await getIt.unregister<TokenManager>();
    await getIt.unregister<SpeakingRecoveryStorage>();
    await directory!.delete(recursive: true);
  });
}

Future<AppDependencies> _createDependencies({
  AudioPlaybackRepository Function() createPlayback =
      _StubAudioPlaybackRepository.new,
  AudioRecordingRepository Function() createRecording =
      _StubAudioRecordingRepository.new,
  Locale? locale,
  AuthenticationRepository? repository,
  bool hasSeenAppIntro = true,
  FakeTokenStorage? tokenStorage,
  FakeOnboardingRepository? onboardingRepository,
  bool accountSetupAcknowledged = true,
  OAuthBrowser? oauthBrowser,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    StorageKeys.hasSeenAppIntro: hasSeenAppIntro,
  });
  final preferences = await SharedPreferences.getInstance();
  final storage = tokenStorage ?? FakeTokenStorage();
  // Existing restore fixtures now carry the identity securely saved at login.
  final stored = storage.tokenPair;
  if (stored != null && stored.snapshot == null) {
    storage.tokenPair = TokenPair(
      accessToken: stored.accessToken,
      refreshToken: stored.refreshToken,
      snapshot: SessionSnapshot(
        userId: DemoAuthenticatedUsers.learner.id,
        fullName: DemoAuthenticatedUsers.learner.fullName,
        email: DemoAuthenticatedUsers.learner.email,
        hasOnboardingStatus: false,
        updatedAt: DateTime.utc(2026),
      ),
    );
  }
  final authRepository =
      repository ?? AuthenticationRepositoryImpl.demo(storage);
  final resolvedOnboardingRepository =
      onboardingRepository ?? FakeOnboardingRepository();
  final accountSetupCache = SharedPreferencesAccountSetupCache(preferences);
  if (accountSetupAcknowledged) {
    await accountSetupCache.write(
      'id:demo-user',
      AccountSetupSnapshot(
        backendOnboardingCompleted: true,
        placementCompleted: true,
        goalCompleted: true,
        settingsCompleted: true,
        completionAcknowledged: true,
        cachedAt: DateTime.utc(2026, 8, 30),
      ),
    );
  }
  final themeCubit = ThemeCubit(ThemeModeStorage(preferences));
  final localeCubit = LocaleCubit(LocaleStorage(preferences));
  if (locale != null) {
    await localeCubit.setLocale(locale);
  }
  final sessionBloc = SessionBloc(
    appPreferences: SharedPreferencesAppPreferences(preferences),
    restoreSession: RestoreSessionUseCase(authRepository),
    deleteAccount: DeleteAccountUseCase(authRepository),
    logout: LogoutUseCase(authRepository),
    accountSetupResolver: AccountSetupResolver(
      repository: resolvedOnboardingRepository,
      cache: accountSetupCache,
    ),
    sessionExpirationNotifier: SessionExpirationNotifier(),
  );
  return AppDependencies(
    sessionBloc: sessionBloc,
    themeCubit: themeCubit,
    localeCubit: localeCubit,
    loginUseCase: LoginUseCase(authRepository),
    oauthBrowser: oauthBrowser,
    exchangeOAuthCode: ExchangeOAuthCodeUseCase(authRepository),
    registerUseCase: RegisterUseCase(authRepository),
    forgotPasswordUseCase: ForgotPasswordUseCase(authRepository),
    changePasswordUseCase: ChangePasswordUseCase(authRepository),
    logoutUseCase: LogoutUseCase(authRepository),
    restoreSessionUseCase: RestoreSessionUseCase(authRepository),
    onboardingRepository: resolvedOnboardingRepository,
    goalSurveyRepository: const _StubGoalSurveyRepository(),
    placementTestRepository: FakePlacementTestRepository(),
    createPlayback: createPlayback,
    createRecording: createRecording,
  );
}

final class _ReadOnlyPermissionRepository implements PermissionRepository {
  const _ReadOnlyPermissionRepository();
  @override
  Future<Result<MicrophonePermissionStatus>>
  checkMicrophonePermission() async =>
      const Result.success(MicrophonePermissionStatus.granted);
  @override
  Future<Result<MicrophonePermissionStatus>> requestMicrophonePermission() =>
      throw StateError('Route navigation must not request microphone access.');
  @override
  Future<Result<bool>> openAppSettings() =>
      throw StateError('Route navigation must not open device settings.');
}

final class _UnusedPermissionRepository implements PermissionRepository {
  const _UnusedPermissionRepository();
  @override
  Future<Result<MicrophonePermissionStatus>> checkMicrophonePermission() =>
      throw StateError('Home navigation must not check the microphone.');
  @override
  Future<Result<MicrophonePermissionStatus>> requestMicrophonePermission() =>
      throw StateError('Home navigation must not request the microphone.');
  @override
  Future<Result<void>> openAppSettings() =>
      throw StateError('Home navigation must not open settings.');
}

final class _StubAudioPlaybackRepository implements AudioPlaybackRepository {
  final states = StreamController<PlaybackState>.broadcast();

  @override
  Stream<PlaybackState> get playbackState => states.stream;

  @override
  Future<Result<void>> pause() async => const Result<void>.success(null);

  @override
  Future<Result<void>> playFromFile(String filePath) async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> playFromUrl(String url) async {
    states.add(PlaybackState.playing);
    states.add(PlaybackState.completed);
    return const Result<void>.success(null);
  }

  @override
  Stream<Duration> get position => const Stream<Duration>.empty();

  @override
  Future<Result<void>> stop() async => const Result<void>.success(null);
}

final class _StubAudioRecordingRepository implements AudioRecordingRepository {
  const _StubAudioRecordingRepository();

  @override
  Stream<double> get amplitude => const Stream<double>.empty();

  @override
  Stream<Duration> get recordingDuration => const Stream<Duration>.empty();

  @override
  Future<Result<void>> cancelRecording() async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> deleteRecording(String filePath) async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> startRecording() async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<RecordedAudio>> stopRecording() async {
    return Result<RecordedAudio>.success(
      RecordedAudio(
        filePath: 'recording.wav',
        duration: const Duration(seconds: 1),
        format: AudioFormat.standard(),
      ),
    );
  }
}

final class _StubGoalSurveyRepository implements GoalSurveyRepository {
  const _StubGoalSurveyRepository();

  @override
  Future<Result<void>> submitGoalSurvey(GoalSurveySubmission submission) async {
    return const Result<void>.success(null);
  }
}

Future<void> _closeDependencies(AppDependencies dependencies) async {
  final audio = dependencies.audioPlaybackRepository;
  if (audio is _StubAudioPlaybackRepository) await audio.states.close();
  await dependencies.sessionBloc.close();
  await dependencies.themeCubit.close();
  await dependencies.localeCubit.close();
}

OnboardingStatus _status({
  required bool placementTestCompleted,
  required bool goalSurveyCompleted,
  required bool settingsCompleted,
  required bool onboardingCompleted,
  required String nextStep,
  int? activePlacementSessionId,
  List<int> dailyGoalOptions = const [],
}) {
  return OnboardingStatus(
    placementTestCompleted: placementTestCompleted,
    goalSurveyCompleted: goalSurveyCompleted,
    settingsCompleted: settingsCompleted,
    onboardingCompleted: onboardingCompleted,
    nextStep: OnboardingStep.fromRaw(nextStep),
    stepNumber: 1,
    totalSteps: 3,
    userName: null,
    placementCefrLevel: placementTestCompleted ? 'A2' : null,
    dailyGoalXp: settingsCompleted ? 20 : null,
    roadmapGenerated: onboardingCompleted,
    activePlacementSessionId: activePlacementSessionId,
    dailyGoalOptions: dailyGoalOptions,
  );
}

final class _RouterAuthenticationRemoteDataSource
    implements AuthenticationRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected OTP fixture call');
  @override
  Future<void> forgotPassword(String email) async {}

  @override
  Future<void> deleteAccount(String refreshToken) async {}

  @override
  Future<AuthSessionDto> exchangeOAuthCode(String code) async {
    exchangeCount++;
    return AuthSessionDto(
      user: const UserDto(
        id: '42',
        fullName: 'Google Learner',
        email: _routerLoginEmail,
        provider: 'GOOGLE',
      ),
      tokenPair: const TokenPairDto(
        accessToken: 'google-access',
        refreshToken: 'google-refresh',
      ),
      snapshot: SessionSnapshot(
        userId: '42',
        fullName: 'Google Learner',
        email: _routerLoginEmail,
        provider: 'GOOGLE',
        onboardingCompleted: oauthNextStep == 'COMPLETED',
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  String oauthNextStep = 'COMPLETED';
  int exchangeCount = 0;
  int loginCount = 0;
  int meCount = 0;

  @override
  Future<AuthSessionDto> login(LoginRequestDto request) async {
    loginCount += 1;
    if (request.email.trim().toLowerCase() != _routerLoginEmail ||
        request.password != _routerLoginPassword) {
      throw StateError('Invalid credentials');
    }
    return AuthSessionDto(
      snapshot: SessionSnapshot(
        userId: '42',
        fullName: 'Test Learner',
        email: _routerLoginEmail,
        onboardingCompleted: true,
        updatedAt: DateTime.now().toUtc(),
      ),
      user: const UserDto(
        id: '42',
        fullName: 'Test Learner',
        email: _routerLoginEmail,
      ),
      tokenPair: const TokenPairDto(
        accessToken: 'access-token',
        refreshToken: 'refresh-token',
      ),
    );
  }

  @override
  Future<RegisterOtpResponseDto> register(RegisterRequestDto request) {
    throw UnimplementedError('register is not used by router tests.');
  }

  @override
  Future<UserResponseDto> me() async {
    meCount++;
    return UserResponseDto(
      id: 42,
      email: _routerLoginEmail,
      fullName: 'Test Learner',
      role: 'LEARNER',
      provider: 'LOCAL',
      isActive: true,
      createdAt: DateTime.utc(2026, 8, 19),
      updatedAt: DateTime.utc(2026, 8, 19),
    );
  }

  @override
  Future<void> logout(String refreshToken, {String? accessToken}) async {}

  @override
  Future<TokenPairDto> changePassword(ChangePasswordRequestDto request) {
    throw UnimplementedError('changePassword is not used by router tests.');
  }
}

Future<_FakeIpaLibraryPronunciationLearningRepository>
_registerIpaLibraryRouteFake([
  _FakeIpaLibraryPronunciationLearningRepository? repository,
]) async {
  if (getIt.isRegistered<PronunciationLearningRepository>()) {
    await getIt.unregister<PronunciationLearningRepository>();
  }
  final fake = repository ?? _FakeIpaLibraryPronunciationLearningRepository();
  getIt.registerLazySingleton<PronunciationLearningRepository>(() => fake);
  return fake;
}

Future<void> _unregisterIpaLibraryRouteFake() async {
  if (getIt.isRegistered<PronunciationLearningRepository>()) {
    await getIt.unregister<PronunciationLearningRepository>();
  }
}

final class _FakeIpaLibraryPronunciationLearningRepository extends Fake
    implements PronunciationLearningRepository {
  _FakeIpaLibraryPronunciationLearningRepository({
    IpaPhonemeDetail? detail,
    this.rules = const <PronunciationRule>[],
    this.minimalPairs = const <IpaMinimalPair>[],
    IpaMasterySummary? mastery,
    PronunciationRuleDetail? ruleDetail,
  }) : detail = detail ?? _routerIpaDetail(),
       mastery = mastery ?? _routerMastery(),
       ruleDetail = ruleDetail ?? _routerRuleDetail();

  final IpaPhonemeDetail detail;
  final List<PronunciationRule> rules;
  final List<IpaMinimalPair> minimalPairs;
  final IpaMasterySummary mastery;
  final PronunciationRuleDetail ruleDetail;
  final List<int> detailCalls = <int>[];
  final List<int> historyCalls = <int>[];
  final List<int> historyDetailCalls = <int>[];
  final List<PronunciationRuleCategoryValue?> rulesCalls =
      <PronunciationRuleCategoryValue?>[];
  final List<int> ruleDetailCalls = <int>[];
  int minimalPairsCalls = 0;
  int bookmarksCalls = 0;
  List<IpaBookmark> bookmarks = const [];
  int masteryCalls = 0;

  @override
  Future<Result<List<IpaPhoneme>>> getPhonemes({
    IpaPhonemeTypeValue? type,
    bool? isCommonError,
  }) async {
    return Result.success(<IpaPhoneme>[
      IpaPhoneme(
        id: 101,
        symbol: '/i:/',
        type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
        name: const BackendLocalizedText(en: 'Long ee'),
        isCommonVietnameseError: false,
      ),
    ]);
  }

  @override
  Future<Result<IpaPhonemeDetail>> getPhonemeDetail(int id) async {
    detailCalls.add(id);
    return Result<IpaPhonemeDetail>.success(detail);
  }

  @override
  Future<Result<List<IpaPracticeHistoryItem>>> getPhonemeHistory(
    int phonemeId,
  ) async {
    historyCalls.add(phonemeId);
    return const Result<List<IpaPracticeHistoryItem>>.success(
      <IpaPracticeHistoryItem>[],
    );
  }

  @override
  Future<Result<IpaPracticeHistoryPage>> getPhonemeHistoryPage(
    int phonemeId, {
    int page = 0,
    int size = 20,
    int? exampleWordId,
    bool forceRefresh = false,
  }) async {
    historyCalls.add(phonemeId);
    return const Result<IpaPracticeHistoryPage>.success(
      IpaPracticeHistoryPage(
        currentPage: 0,
        pageSize: 20,
        totalPages: 0,
        totalElements: 0,
        items: <IpaPracticeHistoryItem>[],
      ),
    );
  }

  @override
  Future<Result<IpaPracticeHistoryDetail>> getPracticeHistoryDetail(
    int practiceId,
  ) async {
    historyDetailCalls.add(practiceId);
    return Result<IpaPracticeHistoryDetail>.success(
      IpaPracticeHistoryDetail(
        practiceId: practiceId,
        exampleWordId: 20,
        phonemeId: 101,
        phonemeSymbol: '/i:/',
        word: 'sheep',
        ipaTranscription: '/shi:p/',
        scoreColor: 'GREEN',
        result: const IpaPracticeResult(
          practiceId: 52,
          exampleWordId: 20,
          phonemeId: 101,
          overallScore: 88,
          scoreLevel: 'GOOD',
          phonemeScores: <IpaPhonemeScore>[],
          syllableScores: <IpaSyllableScore>[],
        ),
      ),
    );
  }

  @override
  Future<Result<List<IpaBookmark>>> getBookmarks() async {
    bookmarksCalls += 1;
    return Result<List<IpaBookmark>>.success(bookmarks);
  }

  @override
  Future<Result<List<PronunciationRule>>> getRules({
    PronunciationRuleCategoryValue? category,
  }) async {
    rulesCalls.add(category);
    return Result<List<PronunciationRule>>.success(rules);
  }

  @override
  Future<Result<List<IpaMinimalPair>>> getMinimalPairs() async {
    minimalPairsCalls += 1;
    return Result<List<IpaMinimalPair>>.success(minimalPairs);
  }

  @override
  Future<Result<IpaMasterySummary>> getMastery() async {
    masteryCalls += 1;
    return Result<IpaMasterySummary>.success(mastery);
  }

  @override
  Future<Result<PronunciationRuleDetail>> getRuleDetail(int id) async {
    ruleDetailCalls.add(id);
    return Result<PronunciationRuleDetail>.success(ruleDetail);
  }
}

IpaPhonemeDetail _routerIpaDetail({int id = 101}) {
  return IpaPhonemeDetail(
    phoneme: IpaPhoneme(
      id: id,
      symbol: '/i:/',
      type: IpaPhonemeTypeValue.fromRaw('VOWEL_MONO'),
      name: const BackendLocalizedText(en: 'Long ee'),
      isCommonVietnameseError: false,
      audioMaleUrl: 'https://audio.example.test/i-male.mp3',
    ),
    examples: const <IpaExampleWord>[
      IpaExampleWord(id: 10, word: 'sheep', ipaTranscription: '/shi:p/'),
    ],
  );
}

PronunciationRule _routerRule({int id = 70}) {
  return PronunciationRule(
    id: id,
    category: PronunciationRuleCategoryValue.fromRaw('WORD_STRESS'),
    title: const BackendLocalizedText(en: 'Word stress'),
    summary: const BackendLocalizedText(en: 'Backend rule summary'),
  );
}

PronunciationRuleDetail _routerRuleDetail({int id = 70}) {
  return PronunciationRuleDetail(
    id: id,
    category: PronunciationRuleCategoryValue.fromRaw('WORD_STRESS'),
    title: const BackendLocalizedText(en: 'Word stress'),
    summary: const BackendLocalizedText(en: 'Backend rule summary'),
    contentMarkdown: 'Backend rule markdown',
  );
}

IpaMinimalPair _routerMinimalPair({int id = 80}) {
  return IpaMinimalPair(
    id: id,
    title: 'Seal versus zeal',
    description: 'Backend supplied contrast.',
    phoneme1Id: 201,
    phoneme1Symbol: '/s/',
    word1: 'seal',
    ipa1: '/si:l/',
    audio1Url: 'https://audio.example.test/seal.mp3',
    phoneme2Id: 202,
    phoneme2Symbol: '/z/',
    word2: 'zeal',
    ipa2: '/zi:l/',
    audio2Url: 'https://audio.example.test/zeal.mp3',
  );
}

IpaMasterySummary _routerMastery() {
  return IpaMasterySummary(
    totalPhonemes: 1,
    masteredCount: 0,
    learningCount: 1,
    needsPracticeCount: 0,
    unlearnedCount: 0,
    overallMasteryPercent: 25,
    phonemes: <IpaPhonemeMastery>[
      IpaPhonemeMastery(
        id: 101,
        symbol: '/i:/',
        status: IpaMasteryStatusValue.fromRaw('LEARNING'),
      ),
    ],
  );
}

void _finalAssessmentNavigationTests() {
  testWidgets('final assessment protected report requires authentication', (
    tester,
  ) async {
    final deps = await _createDependencies();
    addTearDown(() => _closeDependencies(deps));
    deps.sessionBloc.add(const SessionRestorationRequested());
    await tester.pump();
    await tester.pump();
    final router = createAppRouter(deps);
    addTearDown(router.dispose);
    await tester.pumpWidget(_RouterTestApp(dependencies: deps, router: router));
    await tester.pumpAndSettle();
    router.go('/final-assessment/report/8');
    await tester.pumpAndSettle();
    expect(find.byType(FinalAssessmentReportPage), findsNothing);
    expect(router.state.uri.path, AppRoutes.login);
  });
  testWidgets(
    'final assessment entry preserves Home and Roadmap Back destinations',
    (tester) async {
      final deps = await _createDependencies(
        onboardingRepository: FakeOnboardingRepository(
          progressLoader: () async => Result.success(_completedRoadmap()),
        ),
      );
      addTearDown(() => _closeDependencies(deps));
      deps.sessionBloc.add(
        const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
      );
      await tester.pump();
      await tester.pump();
      final repo = FakeFinalRepository();
      final router = createAppRouter(deps);
      addTearDown(router.dispose);
      await tester.pumpWidget(
        _RouterTestApp(
          dependencies: deps,
          router: router,
          finalRepository: repo,
        ),
      );
      await tester.pumpAndSettle();
      for (final source in [AppRoutes.home, AppRoutes.roadmap]) {
        router.go(source);
        await tester.pumpAndSettle();
        if (source == AppRoutes.home) {
          final entry = find.byKey(const Key('homeFinalAssessment'));
          await tester.ensureVisible(entry);
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(of: entry, matching: find.text('Start assessment')),
          );
        } else {
          final summit = find.byKey(
            const Key('roadmapSummitDetailsButton'),
            skipOffstage: false,
          );
          await tester.scrollUntilVisible(
            summit,
            200,
            scrollable: find.descendant(
              of: find.byType(RoadmapPage),
              matching: find.byWidgetPredicate(
                (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(summit.hitTestable(), findsOneWidget);
          await tester.tap(summit);
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('roadmapFinalSheet')), findsOneWidget);
          await tester.tap(find.byKey(const Key('roadmapSummitStartButton')));
        }
        await tester.pumpAndSettle();
        expect(find.byType(FinalAssessmentPage), findsOneWidget);
        expect(repo.startCalls, 0);
        expect(find.byKey(const Key('roadmapFinalSheet')), findsNothing);
        expect(find.byType(AppBottomNavigationBar), findsNothing);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, source);
      }
    },
  );
  testWidgets(
    'final assessment direct session restores active server question',
    (tester) async {
      final deps = await _createDependencies();
      addTearDown(() => _closeDependencies(deps));
      deps.sessionBloc.add(
        const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
      );
      await tester.pump();
      await tester.pump();
      final repo = FakeFinalRepository()
        ..access = const Result.success(finalActive);
      final router = createAppRouter(deps);
      addTearDown(router.dispose);
      await tester.pumpWidget(
        _RouterTestApp(
          dependencies: deps,
          router: router,
          finalRepository: repo,
        ),
      );
      await tester.pumpAndSettle();
      router.go('/final-assessment/session');
      await tester.pumpAndSettle();
      expect(find.text('Choose the correct answer.'), findsOneWidget);
      expect(repo.nextCalls, 1);
      expect(repo.startCalls, 0);
    },
  );
}

RoadmapProgress _completedRoadmap() => RoadmapProgress(
  roadmapVersion: 3,
  currentCefrLevel: 'A2',
  targetCefrLevel: 'B1',
  currentWeek: 1,
  totalWeeks: 1,
  completedWeeks: 1,
  completedModules: 1,
  totalModules: 1,
  percentCompleted: 100,
  milestones: const [
    OnboardingMilestone(
      weekNumber: 1,
      title: 'Travel and discovery',
      status: 'COMPLETED',
      isCompleted: true,
      isAccessible: true,
      progressPercent: 100,
      modules: [
        OnboardingRoadmapModule(
          moduleKey: 'VOCABULARY:4',
          topicId: 4,
          type: 'VOCABULARY',
          title: 'Travel vocabulary',
          status: RoadmapModuleStatus.completed,
          isCompleted: true,
          isAccessible: true,
          doneCount: 1,
          totalCount: 1,
          progressPercent: 100,
        ),
      ],
    ),
  ],
);

void _roadmapNavigationTests() {
  testWidgets('roadmap navigation uses five tabs and preserves branch state', (
    tester,
  ) async {
    final repo = FakeOnboardingRepository();
    final deps = await _createDependencies(
      locale: const Locale('vi'),
      onboardingRepository: repo,
    );
    addTearDown(() => _closeDependencies(deps));
    deps.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    await tester.pump();
    await tester.pump();
    final router = createAppRouter(deps);
    addTearDown(router.dispose);
    router.go(AppRoutes.roadmap);
    await tester.pumpWidget(_RouterTestApp(dependencies: deps, router: router));
    await tester.pumpAndSettle();
    expect(find.byType(RoadmapPage), findsOneWidget);
    final bar = tester.widget<AppBottomNavigationBar>(
      find.byType(AppBottomNavigationBar),
    );
    expect(bar.items.map((item) => item.label), [
      'Trang chủ',
      'Lộ trình',
      'Luyện tập',
      'Tiến độ',
      'Hồ sơ',
    ]);
    expect(bar.selectedIndex, 1);
    final roadmapState = tester.state(find.byType(RoadmapPage));
    await tester.tap(find.byKey(const Key('appShellNavItem-2')));
    await tester.pumpAndSettle();
    expect(find.byType(PracticePage), findsOneWidget);
    expect(router.state.uri.path, AppRoutes.practice);
    await tester.ensureVisible(find.byKey(const Key('practiceVocabulary')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('practiceVocabulary')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.learning);
    expect(find.byType(AppBottomNavigationBar), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('vocabBrowseWords')));
    await tester.pumpAndSettle();
    expect(find.text('Từ điển'), findsOneWidget);
    await tester.tap(find.byKey(const Key('vocabBrowseWords')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.vocabularyWords);
    expect(find.byType(AppBottomNavigationBar), findsNothing);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Từ điển')),
      findsOneWidget,
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.learning);
    expect(find.byType(AppBottomNavigationBar), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(PracticePage), findsOneWidget);
    await tester.tap(find.byKey(const Key('appShellNavItem-1')));
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(RoadmapPage)), same(roadmapState));
    expect(repo.progressCallCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'roadmap navigation retains legacy vocabulary deep links in Practice',
    (tester) async {
      final deps = await _createDependencies();
      addTearDown(() => _closeDependencies(deps));
      deps.sessionBloc.add(
        const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
      );
      await tester.pump();
      await tester.pump();
      final router = createAppRouter(deps);
      addTearDown(router.dispose);
      router.go(AppRoutes.vocabularyWords);
      await tester.pumpWidget(
        _RouterTestApp(dependencies: deps, router: router),
      );
      await tester.pumpAndSettle();
      expect(find.byType(VocabularyListPage), findsOneWidget);
      expect(find.byType(AppBottomNavigationBar), findsNothing);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.learning);
      expect(find.byType(AppBottomNavigationBar), findsNothing);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(PracticePage), findsOneWidget);
      expect(router.state.uri.path, AppRoutes.practice);
    },
  );
}
