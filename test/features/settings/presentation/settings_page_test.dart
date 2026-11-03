import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_state.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:nexlingo/core/theme/theme_state.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/settings/presentation/settings_page.dart';
import 'package:nexlingo/features/settings/presentation/settings_preference_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification_host.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/router/navigation_capture.dart';
import '../../../helpers/fakes/fake_app_preferences.dart';
import '../../../helpers/fakes/fake_authentication_repository.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));
  group('SettingsPage', () {
    testWidgets('index has four ordered groups and consistent plain icons', (
      tester,
    ) async {
      await _pumpSettingsPage(tester);
      final sections = [
        'settingsAccountSection',
        'settingsSystemSection',
        'settingsSupportSection',
        'settingsManagementSection',
      ];
      double previous = -1;
      for (final key in sections) {
        final section = find.byKey(Key(key));
        expect(section, findsOneWidget);
        final y = tester.getTopLeft(section).dy;
        expect(y, greaterThan(previous));
        previous = y;
      }
      final rows = tester.widgetList<NexLingoNavigationRow>(
        find.byType(NexLingoNavigationRow),
      );
      expect(rows.length, 10);
      expect(
        tester
            .widget<NexLingoNavigationRow>(
              find.byKey(const Key('profilePersonalInformation')),
            )
            .subtitle,
        isNull,
      );
      final primary = Theme.of(
        tester.element(find.byType(SettingsPage)),
      ).colorScheme.primary;
      for (final row in rows) {
        expect(row.tonalIcon, isFalse);
        expect(row.iconColor, primary);
      }
      expect(find.byType(RadioGroup<ThemeMode>), findsNothing);
      expect(find.byType(RadioGroup<String>), findsNothing);
    });

    testWidgets('system preferences persist and remain selected on re-entry', (
      tester,
    ) async {
      await _pumpSettingsPage(tester, locale: const Locale('vi'));
      await _tap(tester, 'settingsAppearance');
      await _tap(tester, 'settingsChoice-ThemeMode.system');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await _tap(tester, 'settingsAppearance');
      expect(
        tester
            .widget<RadioGroup<ThemeMode>>(find.byType(RadioGroup<ThemeMode>))
            .groupValue,
        ThemeMode.system,
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await _tap(tester, 'settingsLanguage');
      await _tap(tester, 'settingsChoice-system');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await _tap(tester, 'settingsLanguage');
      expect(
        tester
            .widget<RadioGroup<String>>(find.byType(RadioGroup<String>))
            .groupValue,
        'system',
      );
      final preferences = await SharedPreferences.getInstance();
      expect(
        await ThemeModeStorage(preferences).readThemeMode(),
        ThemeMode.system,
      );
      expect(await LocaleStorage(preferences).readLocaleCode(), isNull);
      expect(tester.takeException(), isNull);
    });
    for (final width in [320.0, 390.0]) {
      for (final language in ['en', 'vi']) {
        testWidgets(
          'large-text preferences remain usable at $width/$language',
          (tester) async {
            final boundary = GlobalKey();
            await _pumpSettingsPage(
              tester,
              boundary: boundary,
              viewSize: Size(width, 568),
              textScaler: const TextScaler.linear(2),
              locale: Locale(language),
            );
            final l10n = AppLocalizations.of(
              tester.element(find.byType(SettingsPage)),
            );
            expect(find.byType(SegmentedButton<ThemeMode>), findsNothing);
            expect(find.byType(RadioListTile<ThemeMode>), findsNothing);
            await _tap(tester, 'settingsAppearance');
            expect(find.byType(RadioListTile<ThemeMode>), findsNWidgets(3));
            await captureNavigation(
              tester,
              boundary,
              'appearance-$width-$language',
            );
            await tester.tap(find.text(l10n.themeDark));
            await tester.pumpAndSettle();
            expect(
              tester
                  .widget<RadioGroup<ThemeMode>>(
                    find.byType(RadioGroup<ThemeMode>),
                  )
                  .groupValue,
              ThemeMode.dark,
            );
            expect(
              await ThemeModeStorage(
                await SharedPreferences.getInstance(),
              ).readThemeMode(),
              ThemeMode.dark,
            );
            await tester.tap(find.byType(BackButton));
            await tester.pumpAndSettle();
            expect(find.byType(SettingsPage), findsOneWidget);
            await _tap(tester, 'settingsLanguage');
            await captureNavigation(
              tester,
              boundary,
              'language-$width-$language',
            );
            await tester.tap(find.text(l10n.languageEnglish));
            await tester.pumpAndSettle();
            expect(
              tester
                  .widget<RadioGroup<String>>(find.byType(RadioGroup<String>))
                  .groupValue,
              'en',
            );
            expect(
              await LocaleStorage(
                await SharedPreferences.getInstance(),
              ).readLocaleCode(),
              'en',
            );
            await tester.tap(find.byType(BackButton));
            await tester.pumpAndSettle();
            expect(find.byType(SettingsPage), findsOneWidget);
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
    testWidgets(
      'Settings exposes account actions without running them on entry',
      (tester) async {
        final repository = FakeAuthenticationRepository();
        await _pumpSettingsPage(tester, authenticationRepository: repository);
        expect(find.text('Log out'), findsOneWidget);
        expect(find.byIcon(Icons.logout_rounded), findsOneWidget);
        expect(find.byKey(const Key('profileDeleteAccount')), findsOneWidget);
        expect(
          find.byKey(const Key('profilePersonalInformation')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('profileSubscription')), findsOneWidget);
        expect(find.byKey(const Key('logoutConfirmationDialog')), findsNothing);
        expect(repository.logoutCallCount, 0);
      },
    );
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
  GlobalKey? boundary,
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

  final router = GoRouter(
    initialLocation: AppRoutes.settings,
    routes: [
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, _) =>
            SettingsPage(onChangePasswordPressed: onChangePasswordPressed),
        routes: [
          GoRoute(
            path: 'appearance',
            builder: (_, _) => const SettingsPreferencePage(
              preference: SettingsPreference.appearance,
            ),
          ),
          GoRoute(
            path: 'language',
            builder: (_, _) => const SettingsPreferencePage(
              preference: SettingsPreference.language,
            ),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sessionBloc),
        BlocProvider.value(value: themeCubit),
        BlocProvider.value(value: localeCubit),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, theme) => BlocBuilder<LocaleCubit, LocaleState>(
          builder: (context, language) => MaterialApp.router(
            routerConfig: router,
            theme: navigationCaptureTheme(AppTheme.light(), force: true),
            darkTheme: navigationCaptureTheme(AppTheme.dark(), force: true),
            themeMode: theme.themeMode,
            locale: language.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => RepaintBoundary(
              key: boundary,
              child: MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: textScaler ?? TextScaler.noScaling),
                child: AppNotificationHost(child: child!),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(sessionBloc.close);
  addTearDown(localeCubit.close);
  addTearDown(themeCubit.close);
}

Future<void> _tap(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}
