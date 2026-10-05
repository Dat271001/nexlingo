import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/settings/presentation/settings_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fakes/fake_app_preferences.dart';
import '../../../helpers/fakes/fake_authentication_repository.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';
import '../../../helpers/widget_test_app.dart';

void main() {
  group('SettingsPage', () {
    for (final width in [320.0, 390.0]) {
      for (final language in ['en', 'vi']) {
        testWidgets(
          'large-text preferences remain usable at $width/$language',
          (tester) async {
            await _pumpSettingsPage(
              tester,
              viewSize: Size(width, 568),
              textScaler: const TextScaler.linear(2),
              locale: Locale(language),
            );
            final l10n = AppLocalizations.of(
              tester.element(find.byType(SettingsPage)),
            );
            final themeControl = find.byType(SegmentedButton<ThemeMode>);
            final languageControl = find.byType(SegmentedButton<String>);
            for (final control in [themeControl, languageControl]) {
              expect(tester.getSize(control).height.isFinite, true);
              expect(tester.getSize(control).width, lessThanOrEqualTo(width));
            }
            await tester.ensureVisible(find.text(l10n.themeDark));
            await tester.pumpAndSettle();
            await tester.tap(find.text(l10n.themeDark));
            await tester.pumpAndSettle();
            expect(
              tester.widget<SegmentedButton<ThemeMode>>(themeControl).selected,
              {ThemeMode.dark},
            );
            await tester.ensureVisible(find.text(l10n.languageEnglish));
            await tester.pumpAndSettle();
            await tester.tap(find.text(l10n.languageEnglish));
            await tester.pumpAndSettle();
            expect(
              tester.widget<SegmentedButton<String>>(languageControl).selected,
              {'en'},
            );
            await tester.ensureVisible(
              find.byKey(const Key('settingsChangePasswordAction')),
            );
            await tester.pumpAndSettle();
            expect(
              find
                  .byKey(const Key('settingsChangePasswordAction'))
                  .hitTestable(),
              findsOneWidget,
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
    testWidgets('logout is only available from Profile, not Settings', (
      tester,
    ) async {
      final repository = FakeAuthenticationRepository();
      await _pumpSettingsPage(tester, authenticationRepository: repository);
      expect(find.text('Log out'), findsNothing);
      expect(find.byIcon(Icons.logout_rounded), findsNothing);
      expect(find.byKey(const Key('logoutConfirmationDialog')), findsNothing);
      expect(repository.logoutCallCount, 0);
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
  Locale? locale,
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
    deleteAccount: DeleteAccountUseCase(repository),
    logout: LogoutUseCase(repository),
    accountSetupResolver: AccountSetupResolver(
      repository: onboardingRepository,
      cache: accountSetupCache,
    ),
    sessionExpirationNotifier: SessionExpirationNotifier(),
  );
  final localeCubit = LocaleCubit(LocaleStorage(preferences));
  if (locale != null) await localeCubit.setLocale(locale);
  final themeCubit = ThemeCubit(ThemeModeStorage(preferences));

  await tester.pumpWidget(
    WidgetTestApp(
      sessionBloc: sessionBloc,
      themeCubit: themeCubit,
      localeCubit: localeCubit,
      child: MediaQuery(
        data: MediaQueryData(textScaler: textScaler ?? TextScaler.noScaling),
        child: SettingsPage(onChangePasswordPressed: onChangePasswordPressed),
      ),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(sessionBloc.close);
  addTearDown(localeCubit.close);
  addTearDown(themeCubit.close);
}
