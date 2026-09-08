import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/app/app_dependencies.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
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
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/change_password_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/goal_survey/domain/entities/goal_survey_submission.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/home/presentation/home_page.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/audio_format.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/backend_localized_text.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/difficulty_level.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_bookmark.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_example_word.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_mastery.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_minimal_pair.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_detail.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_attempt_summary.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_dialogue.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_exercise.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_rule.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_attempt_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_dialogue_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_exercise_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_dialogue_list_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_history_bloc.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes/fake_app_preferences.dart';
import '../../helpers/fakes/fake_authentication_repository.dart';
import '../../helpers/fakes/fake_onboarding_repository.dart';
import '../../helpers/fakes/fake_placement_test_repository.dart';
import '../../helpers/fakes/fake_token_storage.dart';

const String _routerLoginEmail = 'learner@example.test';
const String _routerLoginPassword = 'English1';

void main() {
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

  testWidgets('does not flash Home before onboarding status resolves', (
    tester,
  ) async {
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
      _RouterTestApp(router: router, dependencies: dependencies),
    );
    dependencies.sessionBloc.add(const SessionRestorationRequested());
    await tester.pump();

    expect(router.routeInformationProvider.value.uri.path, AppRoutes.splash);
    expect(find.byType(HomePage), findsNothing);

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

  // Legacy pronunciation route assertions are retired below.
  testWidgets(
    'ambiguous placement setup routes to unsupported state without a page status refetch',
    (tester) async {
      final storage = FakeTokenStorage()
        ..tokenPair = const TokenPair(
          accessToken: 'access-token',
          refreshToken: 'refresh-token',
        );
      final onboardingRepository = FakeOnboardingRepository(completed: false);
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
        findsOneWidget,
      );
      expect(find.byKey(const Key('placementIntroCard')), findsNothing);
      expect(find.byKey(const Key('placementQuestionPrompt')), findsNothing);
      expect(onboardingRepository.statusCallCount, 1);
    },
  );

  testWidgets(
    'placement-required GOAL_SURVEY status routes to placement intro',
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
      expect(find.byKey(const Key('placementIntroCard')), findsOneWidget);
      expect(
        find.byKey(const Key('placementStartSurveyButton')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('onboardingStatusRetryButton')),
        findsNothing,
      );
      expect(find.byKey(const Key('placementQuestionPrompt')), findsNothing);
      expect(onboardingRepository.statusCallCount, 1);
    },
  );

  testWidgets(
    'completion pending setup waits for acknowledgement before Home',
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

      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.onboarding,
      );
      expect(
        find.byKey(const Key('accountSetupCongratulations')),
        findsOneWidget,
      );
      expect(find.byType(HomePage), findsNothing);
      expect(onboardingRepository.completeCallCount, 0);

      await tester.tap(
        find.byKey(const Key('accountSetupStartLearningButton')),
      );
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
      expect(onboardingRepository.completeCallCount, 0);
    },
  );

  testWidgets(
    'App Intro completion preserves stored session and resolves onboarding',
    (tester) async {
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
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.onboarding,
      );
    },
  );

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
      logout: LogoutUseCase(repository),
      accountSetupResolver: AccountSetupResolver(
        repository: onboardingRepository,
        cache: accountSetupCache,
      ),
      accountSetupCache: accountSetupCache,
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
      audioPlaybackRepository: const _StubAudioPlaybackRepository(),
      audioRecordingRepository: const _StubAudioRecordingRepository(),
    );
    final router = createAppRouter(dependencies);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<SessionBloc>.value(
        value: sessionBloc,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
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

    expect(find.text('Trang chủ'), findsWidgets);
    expect(find.text('Học tập'), findsWidgets);
    expect(find.text('Home'), findsNothing);
  });

  testWidgets(
    'Register success shows feedback and returns to Login without OTP or session auth',
    (tester) async {
      final dependencies = await _createDependencies();
      addTearDown(() => _closeDependencies(dependencies));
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
      await tester.ensureVisible(find.byType(CheckboxListTile));
      await tester.tap(find.byType(CheckboxListTile));
      await tester.ensureVisible(find.text('Create account'));
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
      expect(find.text('Account created. Log in to continue.'), findsOneWidget);
      expect(dependencies.sessionBloc.state, isA<SessionUnauthenticated>());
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
    dependencies.sessionBloc.add(const SessionRestorationRequested());
    await tester.pumpAndSettle();

    router.go(AppRoutes.changePassword);
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
    expect(find.text('Change password'), findsNothing);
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
      expect(find.text('Password updated.'), findsOneWidget);
      expect(dependencies.sessionBloc.state, isA<SessionAuthenticated>());
    },
  );

  testWidgets('mobile AppShell uses a flat five item bottom bar', (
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

    final activePracticeLabel = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const Key('appShellNavItem-2')),
        matching: find.text('Practice'),
      ),
    );
    expect(activePracticeLabel.style?.color, AppColors.primary);
    expect(activePracticeLabel.style?.fontWeight, FontWeight.w800);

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

  /*
  testWidgets(
    'dialogue back returns to practice hub instead of pronunciation list',
    (tester) async {
      await _registerPronunciationRouteFakes();
      addTearDown(_unregisterPronunciationRouteFakes);
      final dependencies = await _createDependencies(
        locale: const Locale('vi'),
      );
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
            locale: const Locale('vi'),
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      router.go(AppRoutes.pronunciationDialogues);
      await tester.pumpAndSettle();

      expect(find.text('Luyện theo hội thoại'), findsWidgets);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Luyện tập'), findsWidgets);
      expect(find.text('Phát âm'), findsNothing);
    },
  );

  testWidgets('Home sentence pronunciation CTA opens pronunciation exercises', (
    tester,
  ) async {
    await _registerPronunciationRouteFakes();
    addTearDown(_unregisterPronunciationRouteFakes);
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

    await tester.tap(find.byKey(const Key('homeSentencePronunciationCta')));
    await tester.pumpAndSettle();

    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.pronunciationList,
    );
  });

  testWidgets('Home dialogue card opens dialogue practice', (tester) async {
    await _registerPronunciationRouteFakes();
    addTearDown(_unregisterPronunciationRouteFakes);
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

    await tester.tap(find.byKey(const Key('homeDialoguePracticeAction')));
    await tester.pumpAndSettle();

    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.pronunciationDialogues,
    );
  });

  testWidgets('Home history utility opens pronunciation history', (
    tester,
  ) async {
    await _registerPronunciationRouteFakes();
    addTearDown(_unregisterPronunciationRouteFakes);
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

    final historyAction = find.byKey(
      const Key('homePronunciationHistoryAction'),
    );
    final homeScrollable = find.ancestor(
      of: historyAction,
      matching: find.byType(Scrollable),
    );
    expect(homeScrollable, findsOneWidget);
    await tester.drag(homeScrollable, const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(tester.getCenter(historyAction).dy, lessThan(600));
    await tester.tap(historyAction);
    await tester.pumpAndSettle();

    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.pronunciationHistory,
    );
  });
  */

  testWidgets('/practice/pronunciation renders new Pronunciation Home', (
    tester,
  ) async {
    await _registerPronunciationRouteFakes();
    addTearDown(_unregisterPronunciationRouteFakes);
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

  testWidgets('Home pronunciation CTA opens new Pronunciation Home', (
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
    router.go(AppRoutes.home);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('homeSentencePronunciationCta')));
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.pronunciationList,
    );
    expect(find.byKey(const Key('pronunciationHomeScreen')), findsOneWidget);
  });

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

      expect(repository.historyCalls, <int>[101]);
      expect(find.byKey(const Key('ipaHistoryEmpty')), findsOneWidget);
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

  testWidgets('old global pronunciation history route is not registered', (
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

    expect(find.byType(NotFoundPage), findsOneWidget);
    expect(find.byKey(const Key('ipaHistoryLoaded')), findsNothing);
  });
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
  );
  expect(orderFinder, findsOneWidget);
  final focusOrder = tester.widget<FocusTraversalOrder>(orderFinder).order;
  expect(focusOrder, isA<NumericFocusOrder>());
  return (focusOrder as NumericFocusOrder).order;
}

final class _RouterTestApp extends StatelessWidget {
  const _RouterTestApp({required this.dependencies, this.router});

  final AppDependencies dependencies;
  final GoRouter? router;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<SessionBloc>.value(value: dependencies.sessionBloc),
        BlocProvider<ThemeCubit>.value(value: dependencies.themeCubit),
        BlocProvider<LocaleCubit>.value(value: dependencies.localeCubit),
      ],
      child: MaterialApp.router(
        title: 'Nexlingo',
        routerConfig: router ?? createAppRouter(dependencies),
        locale: dependencies.localeCubit.state.locale,
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }
}

Future<AppDependencies> _createDependencies({
  Locale? locale,
  AuthenticationRepository? repository,
  bool hasSeenAppIntro = true,
  FakeTokenStorage? tokenStorage,
  FakeOnboardingRepository? onboardingRepository,
  bool accountSetupAcknowledged = true,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    StorageKeys.hasSeenAppIntro: hasSeenAppIntro,
  });
  final preferences = await SharedPreferences.getInstance();
  final storage = tokenStorage ?? FakeTokenStorage();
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
    logout: LogoutUseCase(authRepository),
    accountSetupResolver: AccountSetupResolver(
      repository: resolvedOnboardingRepository,
      cache: accountSetupCache,
    ),
    accountSetupCache: accountSetupCache,
    sessionExpirationNotifier: SessionExpirationNotifier(),
  );
  return AppDependencies(
    sessionBloc: sessionBloc,
    themeCubit: themeCubit,
    localeCubit: localeCubit,
    loginUseCase: LoginUseCase(authRepository),
    registerUseCase: RegisterUseCase(authRepository),
    changePasswordUseCase: ChangePasswordUseCase(authRepository),
    logoutUseCase: LogoutUseCase(authRepository),
    restoreSessionUseCase: RestoreSessionUseCase(authRepository),
    onboardingRepository: resolvedOnboardingRepository,
    goalSurveyRepository: const _StubGoalSurveyRepository(),
    placementTestRepository: FakePlacementTestRepository(),
    audioPlaybackRepository: const _StubAudioPlaybackRepository(),
    audioRecordingRepository: const _StubAudioRecordingRepository(),
  );
}

final class _StubAudioPlaybackRepository implements AudioPlaybackRepository {
  const _StubAudioPlaybackRepository();

  @override
  Stream<PlaybackState> get playbackState =>
      const Stream<PlaybackState>.empty();

  @override
  Future<Result<void>> pause() async => const Result<void>.success(null);

  @override
  Future<Result<void>> playFromFile(String filePath) async {
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> playFromUrl(String url) async {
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
  );
}

final class _RouterAuthenticationRemoteDataSource
    implements AuthenticationRemoteDataSource {
  int loginCount = 0;

  @override
  Future<AuthSessionDto> login(LoginRequestDto request) async {
    loginCount += 1;
    if (request.email.trim().toLowerCase() != _routerLoginEmail ||
        request.password != _routerLoginPassword) {
      throw StateError('Invalid credentials');
    }
    return const AuthSessionDto(
      user: UserDto(
        id: '42',
        fullName: 'Test Learner',
        email: _routerLoginEmail,
      ),
      tokenPair: TokenPairDto(
        accessToken: 'access-token',
        refreshToken: 'refresh-token',
      ),
    );
  }

  @override
  Future<void> register(RegisterRequestDto request) {
    throw UnimplementedError('register is not used by router tests.');
  }

  @override
  Future<UserResponseDto> me() async {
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
  Future<void> logout(String refreshToken) async {}

  @override
  Future<void> changePassword(ChangePasswordRequestDto request) {
    throw UnimplementedError('changePassword is not used by router tests.');
  }
}

Future<void> _registerPronunciationRouteFakes() async {
  if (getIt.isRegistered<PronunciationExerciseRepository>()) {
    await getIt.unregister<PronunciationExerciseRepository>();
  }
  if (getIt.isRegistered<PronunciationDialogueListBloc>()) {
    await getIt.unregister<PronunciationDialogueListBloc>();
  }
  if (getIt.isRegistered<PronunciationHistoryBloc>()) {
    await getIt.unregister<PronunciationHistoryBloc>();
  }
  getIt.registerLazySingleton<PronunciationExerciseRepository>(
    _FakePronunciationExerciseRepository.new,
  );
  getIt.registerFactory<PronunciationDialogueListBloc>(
    () => PronunciationDialogueListBloc(
      repository: const _FakePronunciationDialogueRepository(),
    ),
  );
  getIt.registerFactory<PronunciationHistoryBloc>(
    () => PronunciationHistoryBloc(
      repository: const _FakePronunciationAttemptRepository(),
    ),
  );
}

Future<void> _unregisterPronunciationRouteFakes() async {
  if (getIt.isRegistered<PronunciationExerciseRepository>()) {
    await getIt.unregister<PronunciationExerciseRepository>();
  }
  if (getIt.isRegistered<PronunciationDialogueListBloc>()) {
    await getIt.unregister<PronunciationDialogueListBloc>();
  }
  if (getIt.isRegistered<PronunciationHistoryBloc>()) {
    await getIt.unregister<PronunciationHistoryBloc>();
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
  final List<PronunciationRuleCategoryValue?> rulesCalls =
      <PronunciationRuleCategoryValue?>[];
  final List<int> ruleDetailCalls = <int>[];
  int minimalPairsCalls = 0;
  int bookmarksCalls = 0;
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
  Future<Result<List<IpaBookmark>>> getBookmarks() async {
    bookmarksCalls += 1;
    return const Result<List<IpaBookmark>>.success(<IpaBookmark>[]);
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

final class _FakePronunciationAttemptRepository
    implements PronunciationAttemptRepository {
  const _FakePronunciationAttemptRepository();

  @override
  Future<Result<PronunciationAttemptDetail>> getAttempt(String attemptId) {
    return Future<Result<PronunciationAttemptDetail>>.value(
      const Result<PronunciationAttemptDetail>.failure(
        AppFailure(code: AppErrorCode.unknown, message: 'Attempt not found.'),
      ),
    );
  }

  @override
  Future<Result<PronunciationAttemptPage>> listAttempts(
    PronunciationAttemptQuery query,
  ) async {
    return const Result<PronunciationAttemptPage>.success(
      PronunciationAttemptPage(
        items: <PronunciationAttemptSummary>[],
        page: 1,
        pageSize: 20,
        totalItems: 0,
        totalPages: 0,
      ),
    );
  }
}

final class _FakePronunciationExerciseRepository
    implements PronunciationExerciseRepository {
  @override
  Future<Result<List<PronunciationExercise>>> getExercises() async {
    return const Result<List<PronunciationExercise>>.success(
      <PronunciationExercise>[
        PronunciationExercise(
          id: 'hello',
          targetText: 'Hello, how are you today?',
          translation: 'Xin chào, hôm nay bạn thế nào?',
          difficulty: DifficultyLevel.beginner,
        ),
      ],
    );
  }

  @override
  Future<Result<PronunciationExercise>> getExerciseById(String id) async {
    return const Result<PronunciationExercise>.success(
      PronunciationExercise(
        id: 'hello',
        targetText: 'Hello, how are you today?',
        translation: 'Xin chào, hôm nay bạn thế nào?',
        difficulty: DifficultyLevel.beginner,
      ),
    );
  }
}

final class _FakePronunciationDialogueRepository
    implements PronunciationDialogueRepository {
  const _FakePronunciationDialogueRepository();

  @override
  Future<Result<PronunciationDialoguePage>> getDialogues(
    DialogueQuery query,
  ) async {
    return const Result<PronunciationDialoguePage>.success(
      PronunciationDialoguePage(
        items: <PronunciationDialogue>[
          PronunciationDialogue(
            id: 'dialogue-1',
            slug: 'hotel-check-in',
            title: 'Hotel check-in',
            description: 'Practice checking in at a hotel.',
            topic: 'TRAVEL',
            difficulty: 'BEGINNER',
            estimatedMinutes: 5,
            turnCount: 2,
            completedTurnCount: 0,
            progressPercent: 0,
            isCompleted: false,
          ),
        ],
        page: 1,
        pageSize: 20,
        total: 1,
      ),
    );
  }

  @override
  Future<Result<PronunciationDialogueDetail>> getDialogueDetail(
    String dialogueId,
  ) async {
    return const Result<PronunciationDialogueDetail>.success(
      PronunciationDialogueDetail(
        id: 'dialogue-1',
        slug: 'hotel-check-in',
        title: 'Hotel check-in',
        description: 'Practice checking in at a hotel.',
        topic: 'TRAVEL',
        difficulty: 'BEGINNER',
        estimatedMinutes: 5,
        completedTurnCount: 0,
        totalTurnCount: 0,
        progressPercent: 0,
        isCompleted: false,
        turns: <PronunciationDialogueTurn>[],
      ),
    );
  }
}
