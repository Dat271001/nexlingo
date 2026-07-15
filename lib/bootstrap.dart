import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nexlingo/app/app.dart';
import 'package:nexlingo/app/app_config.dart';
import 'package:nexlingo/app/app_dependencies.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
import 'package:nexlingo/core/logging/app_bloc_observer.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/storage/secure_storage_service.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/resend_otp_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/verify_otp_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_local_data_source.dart';
import 'package:nexlingo/features/onboarding/data/onboarding_repository_impl.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> bootstrap(AppConfig config) async {
  await runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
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
      const secureStorage = FlutterSecureStorage();
      const tokenStorage = SecureTokenStorage(secureStorage);
      final tokenManager = TokenManager(tokenStorage);
      final onboardingRepository = OnboardingRepositoryImpl(
        SharedPreferencesOnboardingLocalDataSource(preferences),
      );
      final remoteDataSource = DemoAuthenticationRemoteDataSource();
      final repository = AuthenticationRepositoryImpl(
        remoteDataSource: remoteDataSource,
        tokenManager: tokenManager,
      );

      final restoreSession = RestoreSessionUseCase(repository);
      final logout = LogoutUseCase(repository);
      final themeCubit = ThemeCubit(ThemeModeStorage(preferences));
      final localeCubit = LocaleCubit(LocaleStorage(preferences));
      await Future.wait(<Future<void>>[themeCubit.load(), localeCubit.load()]);

      final sessionBloc = SessionBloc(
        restoreSession: restoreSession,
        logout: logout,
        onboardingRepository: onboardingRepository,
        sessionExpirationNotifier: SessionExpirationNotifier(),
      );
      final dependencies = AppDependencies(
        sessionBloc: sessionBloc,
        themeCubit: themeCubit,
        localeCubit: localeCubit,
        loginUseCase: LoginUseCase(repository),
        registerUseCase: RegisterUseCase(repository),
        verifyOtpUseCase: VerifyOtpUseCase(repository),
        resendOtpUseCase: ResendOtpUseCase(repository),
        logoutUseCase: logout,
        restoreSessionUseCase: restoreSession,
      );

      runApp(NexlingoApp(config: config, dependencies: dependencies));
      sessionBloc.add(const SessionRestorationRequested());
    },
    (error, stack) {
      FlutterError.presentError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
    },
  );
}
