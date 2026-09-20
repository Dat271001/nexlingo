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
import 'package:nexlingo/core/cache/swr_cache.dart';
import 'package:nexlingo/core/constants/storage_keys.dart';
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
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_bookmark.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_example_word.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_mastery.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_minimal_pair.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/microphone_permission_status.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/playback_state.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/pronunciation_rule.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/recorded_audio.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/permission_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_repository.dart';
import 'package:nexlingo/features/speaking/presentation/pages/speaking_page.dart';
import 'package:nexlingo/features/vocabulary/data/repositories/cached_vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/mini_game_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/vocabulary_list_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:nexlingo/shared/widgets/app_bottom_navigation_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/speaking/speaking_fakes.dart';
import '../../features/vocabulary/helpers/vocabulary_fakes.dart';
import '../../helpers/fakes/fake_app_preferences.dart';
import '../../helpers/fakes/fake_authentication_repository.dart';
import '../../helpers/fakes/fake_onboarding_repository.dart';
import '../../helpers/fakes/fake_placement_test_repository.dart';
import '../../helpers/fakes/fake_token_storage.dart';
import 'navigation_capture.dart';

const String _routerLoginEmail = 'learner@example.test';
const String _routerLoginPassword = 'English1';

void main() {
  _navigationTests();
  setUp(() {
    final dispatcher =
        TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
    getIt.registerSingleton<VocabularyRepository>(VocabularyFakeRepository());
  });
  tearDown(() async {
    if (getIt.isRegistered<VocabularyRepository>()) {
      await getIt.unregister<VocabularyRepository>();
    }
  });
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
    expect(find.text('Học'), findsWidgets);
    expect(find.text('Luyện tập'), findsWidgets);
    expect(find.text('Tiến độ'), findsWidgets);
    expect(find.text('Cá nhân'), findsWidgets);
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
            builder: (context, child) =>
                AppNotificationHost(child: child ?? const SizedBox()),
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
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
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

  testWidgets('Learning tab opens the vocabulary learning hub', (tester) async {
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

    await tester.tap(find.byKey(const Key('appShellNavItem-1')));
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, AppRoutes.learning);
    expect(find.text('Vocabulary'), findsWidgets);
    expect(find.text('Coming soon'), findsNothing);
  });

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
    ('games', find.byType(VocabularyGamesPage)),
    ('speaking', find.byType(SpeakingPage)),
  ]) {
    testWidgets('Home $action action opens real destination and returns', (
      tester,
    ) async {
      final dependencies = await _createDependencies();
      final speaking = SpeakingFakeRepository();
      if (action == 'speaking') {
        getIt.registerSingleton<SpeakingRepository>(speaking);
        getIt.registerSingleton<PermissionRepository>(
          const _UnusedPermissionRepository(),
        );
        addTearDown(() async {
          await getIt.unregister<SpeakingRepository>();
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

      await tester.ensureVisible(find.byKey(Key('homeQuick-$action')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('homeQuick-$action')));
      await tester.pumpAndSettle();

      expect(destination, findsOneWidget);
      expect(
        tester
            .widget<NavigationRail>(find.byType(NavigationRail))
            .selectedIndex,
        action == 'speaking' || action == 'pronunciation' ? 2 : 1,
      );
      expect(speaking.starts, isEmpty);
      expect(speaking.uploads, isEmpty);
      router.pop();
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        action == 'speaking' || action == 'pronunciation'
            ? AppRoutes.practice
            : AppRoutes.learning,
      );
      tester
          .widget<NavigationRail>(find.byType(NavigationRail))
          .onDestinationSelected!(0);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('homeContinueAction')), findsOneWidget);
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

  Future<(GoRouter, AppDependencies)> open(WidgetTester tester) async {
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
      _RouterTestApp(dependencies: dependencies, router: router),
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

  testWidgets(
    'Learn list scroll and Progress reads survive ordinary tab returns',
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
            of: find.byType(VocabularyListPage),
            matching: find.byType(Scrollable),
          )
          .last;
      await tester.drag(list, const Offset(0, -600));
      await tester.pumpAndSettle();
      final state = tester.state<ScrollableState>(list);
      final offset = state.position.pixels;
      expect(offset, greaterThan(0));
      final reads = repo.searches.length;
      await tester.tap(find.byKey(const Key('appShellNavItem-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('appShellNavItem-1')));
      await tester.pumpAndSettle();
      expect(tester.state<ScrollableState>(list), same(state));
      expect(state.position.pixels, offset);
      expect(repo.searches.length, reads);
      await tester.tap(find.byKey(const Key('appShellNavItem-3')));
      await tester.pumpAndSettle();
      final summaries = repo.summaries;
      for (final index in [4, 3, 3]) {
        await tester.tap(find.byKey(Key('appShellNavItem-$index')));
        await tester.pumpAndSettle();
      }
      expect(repo.summaries, summaries);
    },
  );

  testWidgets('five IA tabs preserve nested Learn state and repeated taps', (
    tester,
  ) async {
    final (router, _) = await open(tester);
    final repo = getIt<VocabularyRepository>() as VocabularyFakeRepository;
    for (final (index, path) in [
      (1, AppRoutes.learning),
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
    router.go('${AppRoutes.vocabularyWords}/1');
    await tester.pumpAndSettle();
    selected(tester, 1);
    final detailPath = router.routeInformationProvider.value.uri.path;
    final searches = repo.searches.length;
    final summaries = repo.summaries;
    for (final index in [2, 1, 1, 1]) {
      await tester.tap(find.byKey(Key('appShellNavItem-$index')));
      await tester.pumpAndSettle();
    }
    expect(router.routeInformationProvider.value.uri.path, detailPath);
    expect(repo.searches.length, searches);
    expect(repo.summaries, summaries);
    expect(repo.reviews, isEmpty);
    expect(repo.games, isEmpty);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(VocabularyListPage), findsOneWidget);
    selected(tester, 1);
  });

  for (final (legacy, canonical, index) in [
    ('/settings', AppRoutes.settings, 4),
    ('/settings/change-password', AppRoutes.changePassword, 4),
    ('/learning/vocabulary/progress', AppRoutes.progressVocabulary, 3),
    ('/learning/vocabulary/game-history', AppRoutes.progressHistory, 3),
    ('/learning/vocabulary', AppRoutes.learning, 1),
  ]) {
    testWidgets('legacy $legacy retains IA context and safe Back', (
      tester,
    ) async {
      final (router, _) = await open(tester);
      router.go(legacy);
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, canonical);
      selected(tester, index);
      if (router.canPop()) {
        await tester.pageBack();
        await tester.pumpAndSettle();
        selected(tester, index);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'Speaking legacy selection retains controller without mutation across tabs',
    (tester) async {
      final speaking = SpeakingFakeRepository();
      getIt.registerSingleton<SpeakingRepository>(speaking);
      getIt.registerSingleton<PermissionRepository>(
        const _UnusedPermissionRepository(),
      );
      addTearDown(() async {
        await getIt.unregister<SpeakingRepository>();
        await getIt.unregister<PermissionRepository>();
      });
      final (router, _) = await open(tester);
      router.go('/learning/speaking');
      await tester.pumpAndSettle();
      selected(tester, 2);
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.speaking,
      );
      final element = tester.element(find.byType(SpeakingPage));
      for (final index in [3, 2, 4, 2, 2]) {
        await tester.tap(find.byKey(Key('appShellNavItem-$index')));
        await tester.pumpAndSettle();
      }
      expect(tester.element(find.byType(SpeakingPage)), same(element));
      expect(speaking.starts, isEmpty);
      expect(speaking.uploads, isEmpty);
      expect(speaking.texts, isEmpty);
      expect(speaking.processingRetries, isEmpty);
      await tester.pageBack();
      await tester.pumpAndSettle();
      selected(tester, 2);
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.practice,
      );
    },
  );

  testWidgets('IPA and Progress mastery direct routes select their owners', (
    tester,
  ) async {
    await _registerIpaLibraryRouteFake();
    addTearDown(_unregisterIpaLibraryRouteFake);
    final (router, _) = await open(tester);
    for (final (path, index) in [
      (AppRoutes.pronunciationIpaDetail(101), 2),
      (AppRoutes.progressPronunciation, 3),
    ]) {
      router.go(path);
      await tester.pumpAndSettle();
      selected(tester, index);
      await tester.pageBack();
      await tester.pumpAndSettle();
      selected(tester, index);
    }
  });

  testWidgets('SRS is full-screen and retains its existing guarded exit', (
    tester,
  ) async {
    final (router, _) = await open(tester);
    final repo = getIt<VocabularyRepository>() as VocabularyFakeRepository;
    router.go('/learning/vocabulary/review');
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomNavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(repo.reviews, isEmpty);
    expect(repo.games, isEmpty);
    final l10n = AppLocalizations.of(tester.element(find.byType(AlertDialog)));
    await tester.tap(find.text(l10n.vocabLeave));
    await tester.pumpAndSettle();
    selected(tester, 1);
  });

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
        tester.view.physicalSize = Size(width, height);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final deps = await _createDependencies(locale: Locale(language));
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
          if (width < 600) {
            await tester.tap(find.byKey(Key('appShellNavItem-$index')));
          } else {
            tester
                .widget<NavigationRail>(find.byType(NavigationRail))
                .onDestinationSelected!(index);
          }
          await tester.pumpAndSettle();
          if (width < 600) {
            selected(tester, index);
            for (var item = 0; item < 5; item++) {
              final target = find.byKey(Key('appShellNavItem-$item'));
              expect(target.hitTestable(), findsOneWidget);
              expect(
                tester.getSize(target).shortestSide,
                greaterThanOrEqualTo(48),
              );
              expect(tester.getSize(target).height, greaterThanOrEqualTo(72));
              expect(
                tester.getRect(target).bottom,
                lessThanOrEqualTo(height - 24),
              );
            }
          } else {
            expect(
              tester
                  .widget<NavigationRail>(find.byType(NavigationRail))
                  .selectedIndex,
              index,
            );
          }
          await captureNavigation(
            tester,
            boundary,
            '${width.toInt()}-$scale-$language-tab$index',
          );
          expect(tester.takeException(), isNull);
        }
        router.go(AppRoutes.settings);
        await tester.pumpAndSettle();
        await captureNavigation(
          tester,
          boundary,
          '${width.toInt()}-$scale-$language-settings',
        );
        expect(tester.takeException(), isNull);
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
  );
  expect(orderFinder, findsOneWidget);
  final focusOrder = tester.widget<FocusTraversalOrder>(orderFinder).order;
  expect(focusOrder, isA<NumericFocusOrder>());
  return (focusOrder as NumericFocusOrder).order;
}

final class _RouterTestApp extends StatelessWidget {
  const _RouterTestApp({
    required this.dependencies,
    this.router,
    this.scale = 1,
    this.inset = 0,
    this.dark = false,
  });

  final AppDependencies dependencies;
  final GoRouter? router;
  final double scale, inset;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<SessionBloc>.value(value: dependencies.sessionBloc),
        BlocProvider<ThemeCubit>.value(value: dependencies.themeCubit),
        BlocProvider<LocaleCubit>.value(value: dependencies.localeCubit),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Nexlingo',
        routerConfig: router ?? createAppRouter(dependencies),
        locale: dependencies.localeCubit.state.locale,
        theme: navigationCaptureTheme(
          dark ? AppTheme.dark() : AppTheme.light(),
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            padding: EdgeInsets.only(bottom: inset),
            viewPadding: EdgeInsets.only(bottom: inset),
          ),
          child: AppNotificationHost(child: child ?? const SizedBox()),
        ),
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
