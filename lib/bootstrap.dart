import 'dart:async';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/app/app.dart';
import 'package:nexlingo/app/app_config.dart';
import 'package:nexlingo/app/app_dependencies.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_refresh_coordinator.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
import 'package:nexlingo/core/logging/app_bloc_observer.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/logging/boot_trace.dart';
import 'package:nexlingo/core/network/backend_dio_qualifiers.dart';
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
import 'package:nexlingo/features/premium/data/billing_repository_impl.dart';
import 'package:nexlingo/features/premium/data/google_billing_store.dart';
import 'package:nexlingo/features/premium/presentation/billing_cubit.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> bootstrap(AppConfig config) async {
  BootTrace.mark(BootMarker.appStart);
  await runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      final oauthBrowser = SystemOAuthBrowser(
        baseUrl: 'https://api.englishapp.id.vn',
      )..attach();
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setSystemUIOverlayStyle(
        AppSystemUiOverlay.statusBar(style: StatusBarStyle.dark),
      );
      Bloc.observer = const AppBlocObserver(NoopAppLogger());
      if (getIt.isRegistered<AppConfig>()) {
        await getIt.unregister<AppConfig>();
      }
      getIt.registerSingleton<AppConfig>(config);
      configureGeneratedDependencies();
      FlutterError.onError = FlutterError.presentError;
      PlatformDispatcher.instance.onError = (error, stack) {
        FlutterError.presentError(
          FlutterErrorDetails(exception: error, stack: stack),
        );
        return true;
      };

      final preferences = await SharedPreferences.getInstance();
      final repository = getIt<AuthenticationRepository>();
      final onboardingRemoteDataSource = getIt<OnboardingRemoteDataSource>();
      final onboardingRepository = getIt<OnboardingRepository>();
      final GoalSurveyRepository goalSurveyRepository =
          GoalSurveyRepositoryImpl(
            remoteDataSource: onboardingRemoteDataSource,
          );
      final PlacementTestRepository placementTestRepository =
          PlacementTestRepositoryImpl(
            remoteDataSource: onboardingRemoteDataSource,
          );
      final audioPlaybackRepository = getIt<AudioPlaybackRepository>();
      final audioRecordingRepository = getIt<AudioRecordingRepository>();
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
      final localeCubit = LocaleCubit(LocaleStorage(preferences));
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
      final sessionBloc = SessionBloc(
        appPreferences: appPreferences,
        restoreSession: restoreSession,
        deleteAccount: DeleteAccountUseCase(repository),
        logout: logout,
        accountSetupResolver: accountSetupResolver,
        sessionExpirationNotifier: sessionExpirationNotifier,
        beforeLogout: fcmService.beforeLogout,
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
        audioPlaybackRepository: audioPlaybackRepository,
        audioRecordingRepository: audioRecordingRepository,
        profileRepository: getIt<ProfileRepository>(),
        adaptiveLearningRepository: getIt<AdaptiveLearningRepository>(),
        notificationRepository: notificationRepository,
        fcmService: fcmService,
        billingCubit: BillingCubit(
          repository: BillingRepositoryImpl(
            getIt<Dio>(
              instanceName: BackendDioQualifiers.authenticatedBackendDio,
            ),
            getIt<TokenManager>(),
            refreshCoordinator: getIt<TokenRefreshCoordinator>(),
          ),
          store: GoogleBillingStore(),
        ),
      );

      final hasOAuthCallback = await oauthBrowser.hasPendingCallback();
      runApp(NexlingoApp(config: config, dependencies: dependencies));
      sessionBloc.add(
        hasOAuthCallback
            ? const SessionLoginRequested()
            : const SessionRestorationRequested(),
      );
    },
    (error, stack) {
      FlutterError.presentError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
    },
  );
}
