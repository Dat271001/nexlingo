import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/app/app.dart';
import 'package:nexlingo/app/app_config.dart';
import 'package:nexlingo/app/app_dependencies.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/startup_app.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
import 'package:nexlingo/core/logging/app_bloc_observer.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/logging/boot_trace.dart';
import 'package:nexlingo/core/logging/crash_error_handlers.dart';
import 'package:nexlingo/core/logging/crash_reporting.dart';
import 'package:nexlingo/core/network/backend_dio_qualifiers.dart';
import 'package:nexlingo/core/network/interceptors/ios_learning_interceptor.dart';
import 'package:nexlingo/core/preferences/ai_sharing_consent.dart';
import 'package:nexlingo/core/preferences/app_preferences.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:nexlingo/features/adaptive_learning/domain/repositories/adaptive_learning_repository.dart';
import 'package:nexlingo/features/authentication/data/data_sources/system_oauth_browser.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/change_password_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/exchange_oauth_code_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/forgot_password_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/goal_survey/data/goal_survey_repository_impl.dart';
import 'package:nexlingo/features/goal_survey/domain/repositories/goal_survey_repository.dart';
import 'package:nexlingo/features/notifications/application/fcm_service.dart';
import 'package:nexlingo/features/notifications/data/firebase_push_gateway.dart';
import 'package:nexlingo/features/notifications/data/notification_repository_impl.dart';
import 'package:nexlingo/features/onboarding/data/data_sources/onboarding_remote_data_source.dart';
import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';
import 'package:nexlingo/features/placement_test/data/placement_test_repository_impl.dart';
import 'package:nexlingo/features/placement_test/domain/repositories/placement_test_repository.dart';
import 'package:nexlingo/features/premium/data/apple_billing_diagnostics.dart';
import 'package:nexlingo/features/premium/data/apple_billing_store.dart';
import 'package:nexlingo/features/premium/data/billing_repository_impl.dart';
import 'package:nexlingo/features/premium/data/google_billing_store.dart';
import 'package:nexlingo/features/premium/presentation/billing_cubit.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> bootstrap(AppConfig Function() createConfig) async {
  BootTrace.mark(BootMarker.appStart);
  final errors = CrashErrorHandlers(CrashReporting.instance);
  await runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();
    final oauthBrowser = SystemOAuthBrowser(
      baseUrl: 'https://api.englishapp.id.vn',
    )..attach();
    Bloc.observer = const AppBlocObserver(NoopAppLogger());
    errors.install();
    var graphReady = false;
    runApp(
      StartupApp(
        initialize: () async {
          final AppConfig config;
          try {
            config = createConfig();
            config.buildConfig.validate();
            CrashReporting.instance.configure(
              CrashCollectionPolicy.fromBuild(config.buildConfig.environment),
            );
          } on Object {
            throw const StartupConfigurationFailure();
          }
          return _prepareApp(config, oauthBrowser, () async {
            if (graphReady) return;
            getIt.pushNewScope(scopeName: 'startup');
            try {
              getIt.registerSingleton<AppConfig>(config);
              configureGeneratedDependencies();
              graphReady = true;
            } on Object {
              await getIt.popScope();
              rethrow;
            }
          });
        },
      ),
    );
  }, errors.zoneError);
}

Future<Widget> _prepareApp(
  AppConfig config,
  SystemOAuthBrowser oauthBrowser,
  Future<void> Function() configureDependencies,
) async {
  final cleanup = <Future<void> Function()>[];
  try {
    final (_, preferences) = await (
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge),
      SharedPreferences.getInstance(),
    ).wait.timeout(const Duration(seconds: 12));
    SystemChrome.setSystemUIOverlayStyle(
      AppSystemUiOverlay.statusBar(style: StatusBarStyle.dark),
    );
    await configureDependencies();
    final repository = getIt<AuthenticationRepository>();
    final onboardingRemoteDataSource = getIt<OnboardingRemoteDataSource>();
    final onboardingRepository = getIt<OnboardingRepository>();
    final GoalSurveyRepository goalSurveyRepository = GoalSurveyRepositoryImpl(
      remoteDataSource: onboardingRemoteDataSource,
    );
    final PlacementTestRepository placementTestRepository =
        PlacementTestRepositoryImpl(
          remoteDataSource: onboardingRemoteDataSource,
        );
    final sessionExpirationNotifier = getIt<SessionExpirationNotifier>();

    final restoreSession = RestoreSessionUseCase(repository);
    final logout = LogoutUseCase(repository);
    final appPreferences = SharedPreferencesAppPreferences(preferences);
    final accountSetupCache = SharedPreferencesAccountSetupCache(preferences);
    final accountSetupResolver = AccountSetupResolver(
      repository: onboardingRepository,
      cache: accountSetupCache,
    );
    final themeCubit = ThemeCubit(ThemeModeStorage(preferences));
    cleanup.add(themeCubit.close);
    final localeCubit = LocaleCubit(LocaleStorage(preferences));
    cleanup.add(localeCubit.close);
    await Future.wait(<Future<void>>[themeCubit.load(), localeCubit.load()]);

    final notificationRepository = NotificationRepositoryImpl(
      getIt<Dio>(instanceName: BackendDioQualifiers.authenticatedBackendDio),
      getIt<TokenManager>(),
      getIt<TokenRefreshCoordinator>(),
    );
    final fcmService = FcmService(
      FirebasePushGateway(preferences),
      notificationRepository,
    );
    cleanup.add(fcmService.dispose);
    final sessionBloc = SessionBloc(
      appPreferences: appPreferences,
      restoreSession: restoreSession,
      deleteAccount: DeleteAccountUseCase(repository),
      logout: logout,
      accountSetupResolver: accountSetupResolver,
      sessionExpirationNotifier: sessionExpirationNotifier,
      beforeLogout: fcmService.beforeLogout,
    );
    cleanup.add(sessionBloc.close);
    final billingTokens = getIt<TokenManager>();
    final billingRepository = BillingRepositoryImpl(
      getIt<Dio>(instanceName: BackendDioQualifiers.authenticatedBackendDio),
      billingTokens,
      refreshCoordinator: getIt<TokenRefreshCoordinator>(),
      useAppleEndpoints: !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS,
    );
    final dependencies = AppDependencies(
      sessionBloc: sessionBloc,
      themeCubit: themeCubit,
      localeCubit: localeCubit,
      loginUseCase: LoginUseCase(repository),
      oauthBrowser: oauthBrowser,
      exchangeOAuthCode: ExchangeOAuthCodeUseCase(repository),
      registerUseCase: RegisterUseCase(repository),
      forgotPasswordUseCase: ForgotPasswordUseCase(repository),
      changePasswordUseCase: ChangePasswordUseCase(repository),
      logoutUseCase: logout,
      restoreSessionUseCase: restoreSession,
      onboardingRepository: onboardingRepository,
      goalSurveyRepository: goalSurveyRepository,
      placementTestRepository: placementTestRepository,
      createPlayback: () => getIt<AudioPlaybackRepository>(),
      createRecording: () => getIt<AudioRecordingRepository>(),
      profileRepository: getIt<ProfileRepository>(),
      adaptiveLearningRepository: getIt<AdaptiveLearningRepository>(),
      notificationRepository: notificationRepository,
      fcmService: fcmService,
      billingRepository: billingRepository,
      billingCubit: BillingCubit(
        repository: billingRepository,
        currentSessionAccount: () =>
            billingTokens.currentTokenPair?.snapshot?.userId,
        store: !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS
            ? AppleBillingStore()
            : GoogleBillingStore(),
      ),
    );
    cleanup.add(dependencies.billingCubit!.close);

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      logAppleBilling('configuration', {
        'environment': config.buildConfig.environment.name,
      });
    }
    final hasOAuthCallback = await oauthBrowser.hasPendingCallback();
    sessionBloc.add(
      hasOAuthCallback
          ? const SessionLoginRequested()
          : const SessionRestorationRequested(),
    );
    return NexlingoApp(
      config: config,
      dependencies: dependencies,
      iosLearning: !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS
          ? IosLearningInterceptor(
              tokens: billingTokens,
              consent: AiSharingConsent(preferences),
              hasVerifiedSandbox: () =>
                  dependencies.billingCubit!.hasVerifiedAppleSandbox,
            )
          : null,
    );
  } on Object {
    // DI services and the OAuth callback owner survive retries. Per-attempt
    // subscriptions must finish closing before another attempt can start.
    for (final dispose in cleanup.reversed) {
      try {
        await dispose();
      } on Object catch (error, stack) {
        const ConsoleAppLogger().error('Startup resource cleanup failed.');
        CrashReporting.instance.record(
          error,
          stack,
          origin: CrashOrigin.cleanup,
        );
      }
    }
    rethrow;
  }
}
