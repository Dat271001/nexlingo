import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/app_dependencies.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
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
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes/fake_onboarding_repository.dart';
import '../../helpers/fakes/fake_token_storage.dart';

void main() {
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

  testWidgets('unknown routes render localized not-found page', (tester) async {
    final dependencies = await _createDependencies();
    addTearDown(() => _closeDependencies(dependencies));
    dependencies.sessionBloc.add(
      const SessionAuthenticatedDetected(DemoAuthenticatedUsers.learner),
    );
    final router = createAppRouter(dependencies);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    router.go('/missing-route');
    await tester.pumpAndSettle();

    expect(find.text('Page not found'), findsWidgets);
    expect(find.text('The page you requested does not exist.'), findsOneWidget);
  });
}

final class _RouterTestApp extends StatelessWidget {
  const _RouterTestApp({required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Nexlingo',
      routerConfig: createAppRouter(dependencies),
      locale: dependencies.localeCubit.state.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}

Future<AppDependencies> _createDependencies({Locale? locale}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final preferences = await SharedPreferences.getInstance();
  final repository = AuthenticationRepositoryImpl.demo(FakeTokenStorage());
  final themeCubit = ThemeCubit(ThemeModeStorage(preferences));
  final localeCubit = LocaleCubit(LocaleStorage(preferences));
  if (locale != null) {
    await localeCubit.setLocale(locale);
  }
  final sessionBloc = SessionBloc(
    restoreSession: RestoreSessionUseCase(repository),
    logout: LogoutUseCase(repository),
    onboardingRepository: FakeOnboardingRepository(),
    sessionExpirationNotifier: SessionExpirationNotifier(),
  );
  return AppDependencies(
    sessionBloc: sessionBloc,
    themeCubit: themeCubit,
    localeCubit: localeCubit,
    loginUseCase: LoginUseCase(repository),
    registerUseCase: RegisterUseCase(repository),
    verifyOtpUseCase: VerifyOtpUseCase(repository),
    resendOtpUseCase: ResendOtpUseCase(repository),
    logoutUseCase: LogoutUseCase(repository),
    restoreSessionUseCase: RestoreSessionUseCase(repository),
  );
}

Future<void> _closeDependencies(AppDependencies dependencies) async {
  await dependencies.sessionBloc.close();
  await dependencies.themeCubit.close();
  await dependencies.localeCubit.close();
}
