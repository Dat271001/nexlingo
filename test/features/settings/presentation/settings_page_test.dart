import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/settings/presentation/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fakes/fake_app_preferences.dart';
import '../../../helpers/fakes/fake_authentication_repository.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';
import '../../../helpers/widget_test_app.dart';

void main() {
  group('SettingsPage', () {
    testWidgets('logout needs confirmation; cancel performs no auth cleanup', (
      tester,
    ) async {
      final repository = FakeAuthenticationRepository();
      await _pumpSettingsPage(tester, authenticationRepository: repository);
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('logoutConfirmationDialog')), findsOneWidget);
      expect(repository.logoutCallCount, 0);
      await tester.tap(find.byKey(const Key('logoutCancelButton')));
      await tester.pumpAndSettle();
      expect(repository.logoutCallCount, 0);
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('logoutConfirmButton')));
      await tester.pumpAndSettle();
      expect(repository.logoutCallCount, 1);
    });
    testWidgets('shows one localized Change Password action', (tester) async {
      await _pumpSettingsPage(tester);

      expect(
        find.byKey(const Key('settingsChangePasswordAction')),
        findsOneWidget,
      );
      expect(find.text('Change password'), findsOneWidget);
    });

    testWidgets(
      'shows localized feedback when password change route succeeds',
      (tester) async {
        var actionPressed = false;
        await _pumpSettingsPage(
          tester,
          onChangePasswordPressed: () async {
            actionPressed = true;
            return true;
          },
        );

        await tester.tap(find.byKey(const Key('settingsChangePasswordAction')));
        await tester.pumpAndSettle();

        expect(actionPressed, isTrue);
        expect(find.text('Password updated.'), findsOneWidget);
      },
    );

    testWidgets('renders change-password entry cleanly on tablet width', (
      tester,
    ) async {
      final errors = <FlutterErrorDetails>[];
      final previousOnError = FlutterError.onError;
      FlutterError.onError = errors.add;
      try {
        await _pumpSettingsPage(tester, viewSize: const Size(1024, 768));

        await tester.ensureVisible(
          find.byKey(const Key('settingsChangePasswordAction')),
        );
      } finally {
        FlutterError.onError = previousOnError;
      }

      expect(errors, isEmpty);
    });
  });
}

Future<void> _pumpSettingsPage(
  WidgetTester tester, {
  Future<bool?> Function()? onChangePasswordPressed,
  Size? viewSize,
  TextScaler? textScaler,
  FakeAuthenticationRepository? authenticationRepository,
}) async {
  if (viewSize != null) {
    tester.view.physicalSize = viewSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final preferences = await SharedPreferences.getInstance();
  final repository = authenticationRepository ?? FakeAuthenticationRepository();
  final onboardingRepository = FakeOnboardingRepository();
  final accountSetupCache = SharedPreferencesAccountSetupCache(preferences);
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
  final localeCubit = LocaleCubit(LocaleStorage(preferences));
  final themeCubit = ThemeCubit(ThemeModeStorage(preferences));

  await tester.pumpWidget(
    WidgetTestApp(
      sessionBloc: sessionBloc,
      themeCubit: themeCubit,
      localeCubit: localeCubit,
      child: MediaQuery(
        data: MediaQueryData(textScaler: textScaler ?? TextScaler.noScaling),
        child: SettingsPage(
          logoutUseCase: LogoutUseCase(repository),
          onChangePasswordPressed: onChangePasswordPressed,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(sessionBloc.close);
  addTearDown(localeCubit.close);
  addTearDown(themeCubit.close);
}
