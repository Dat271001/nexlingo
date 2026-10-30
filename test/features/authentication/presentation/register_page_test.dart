import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
import 'package:nexlingo/core/navigation/app_external_links.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/register/register_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/authentication/presentation/pages/register_page.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fakes/fake_app_preferences.dart';
import '../../../helpers/fakes/fake_authentication_repository.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';
import '../../../helpers/widget_test_app.dart';

void main() {
  tearDown(AppNotification.removeCurrent);
  group('RegisterPage', () {
    testWidgets(
      'timeout shows one banner without an inline error or retry action',
      (tester) async {
        final fixture = await _pumpRegisterPage(
          tester,
          repository: FakeAuthenticationRepository(
            registerResult: const Result<void>.failure(
              AppFailure(
                code: AppErrorCode.timeout,
                message: 'private timeout',
              ),
            ),
          ),
        );
        await _enterValidRegisterFields(tester);
        await tester.ensureVisible(find.text('Create account'));
        await tester.tap(find.text('Create account'));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
        expect(find.byKey(const Key('registerError')), findsNothing);
        expect(
          AppNotification.listenable.value?.message,
          'The system is taking too long to respond. Please try again later.',
        );
        expect(AppNotification.listenable.value?.onAction, isNull);
        expect(AppNotification.listenable.value?.actionLabel, isNull);
        expect(find.text('private timeout'), findsNothing);
        expect(find.text('learner@example.test'), findsOneWidget);
        expect(fixture.repository.registerCallCount, 1);

        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(AppNotification.listenable.value, isNull);
        await tester.ensureVisible(find.text('Create account'));
        await tester.tap(find.text('Create account'));
        await tester.pumpAndSettle();
        expect(fixture.repository.registerCallCount, 2);
        expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
        expect(find.byKey(const Key('registerError')), findsNothing);
      },
    );

    testWidgets('renders redesigned register fields supported by API only', (
      tester,
    ) async {
      await _pumpRegisterPage(tester);

      expect(find.byKey(const Key('registerBackground')), findsOneWidget);
      expect(find.text('Create your account'), findsOneWidget);
      expect(
        find.text('Create an account to start your learning journey.'),
        findsOneWidget,
      );
      expect(find.textContaining('email verification'), findsNothing);
      expect(find.text('Full name'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Confirm password'), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsNothing);
      expect(find.byKey(const Key('registrationLegalNotice')), findsOneWidget);
      expect(find.textContaining('Phone'), findsNothing);
      expect(find.text('Or sign up with'), findsNothing);
    });

    testWidgets('shows validation errors without calling registration', (
      tester,
    ) async {
      final fixture = await _pumpRegisterPage(tester);

      await tester.ensureVisible(find.text('Create account'));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Create account'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('This field is required.'), findsOneWidget);
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(
        find.text('Use at least 8 characters with letters and numbers.'),
        findsOneWidget,
      );
      expect(fixture.repository.registerCallCount, 0);
      expect(fixture.sessionBloc.state, isNot(isA<SessionAuthenticated>()));
    });

    testWidgets('notice follows both buttons and opens Profile legal URLs', (
      tester,
    ) async {
      final opened = <Uri>[];
      final fixture = await _pumpRegisterPage(
        tester,
        openExternalLink: (uri) async {
          opened.add(uri);
          return true;
        },
      );
      final notice = find.byKey(const Key('registrationLegalNotice'));
      await tester.ensureVisible(notice);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(notice).dy,
        greaterThan(
          tester.getBottomLeft(find.byKey(const Key('registerLoginButton'))).dy,
        ),
      );
      await tester.tapOnText(find.textRange.ofSubstring('Terms'));
      await tester.pumpAndSettle();
      await tester.tapOnText(find.textRange.ofSubstring('Privacy policy'));
      await tester.pumpAndSettle();
      expect(opened, [AppExternalLinks.terms, AppExternalLinks.privacy]);
      expect(fixture.repository.registerCallCount, 0);
    });

    testWidgets(
      'legal launch failure shows only a transient banner and allows another tap',
      (tester) async {
        var calls = 0;
        await _pumpRegisterPage(
          tester,
          openExternalLink: (_) async {
            calls++;
            return calls > 1;
          },
        );
        await tester.ensureVisible(
          find.byKey(const Key('registrationLegalNotice')),
        );
        await tester.pumpAndSettle();
        await tester.tapOnText(find.textRange.ofSubstring('Terms'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
        expect(AppNotification.listenable.value?.onAction, isNull);
        await tester.pump(const Duration(seconds: 6));
        await tester.pumpAndSettle();
        await tester.tapOnText(find.textRange.ofSubstring('Terms'));
        await tester.pumpAndSettle();
        expect(calls, 2);
        expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
      },
    );

    testWidgets(
      'pending legal launch is deduplicated and safe after disposal',
      (tester) async {
        final pending = Completer<bool>();
        var calls = 0;
        await _pumpRegisterPage(
          tester,
          openExternalLink: (_) {
            calls++;
            return pending.future;
          },
        );
        final notice = find.byKey(const Key('registrationLegalNotice'));
        await tester.ensureVisible(notice);
        await tester.pumpAndSettle();
        await tester.tapOnText(find.textRange.ofSubstring('Terms'));
        await tester.tapOnText(find.textRange.ofSubstring('Privacy policy'));
        expect(calls, 1);
        await tester.pumpWidget(const SizedBox());
        pending.complete(false);
        await tester.pump();
        expect(AppNotification.listenable.value, isNull);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('accepted registration opens OTP without claiming success', (
      tester,
    ) async {
      var registrationSucceeded = false;
      final fixture = await _pumpRegisterPage(
        tester,
        repository: FakeAuthenticationRepository(
          registerResult: const Result<void>.success(null),
        ),
        onLoginPressed: () => registrationSucceeded = true,
      );

      await _enterValidRegisterFields(tester);
      await tester.ensureVisible(find.text('Create account'));
      await tester.tap(find.text('Create account'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(fixture.repository.registerCallCount, 1);
      expect(find.text('Check your email'), findsNothing);
      expect(find.byKey(const Key('emailReceiptLoginButton')), findsNothing);
      expect(find.byKey(const Key('authOtpField')), findsOneWidget);
      expect(AppNotification.listenable.value, isNull);
      expect(fixture.sessionBloc.state, isNot(isA<SessionAuthenticated>()));
      expect(registrationSucceeded, isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
      'backend registration failure stays on Register with generic copy',
      (tester) async {
        final errors = <FlutterErrorDetails>[];
        final previousOnError = FlutterError.onError;
        FlutterError.onError = errors.add;
        final semantics = tester.ensureSemantics();
        var registrationSucceeded = false;
        try {
          final fixture = await _pumpRegisterPage(
            tester,
            repository: FakeAuthenticationRepository(
              registerResult: const Result<void>.failure(
                AppFailure(
                  code: AppErrorCode.validation,
                  message: 'Email already exists',
                ),
              ),
            ),
            onLoginPressed: () => registrationSucceeded = true,
          );

          await _enterValidRegisterFields(tester);
          await tester.ensureVisible(find.text('Create account'));
          await tester.tap(find.text('Create account'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          expect(fixture.repository.registerCallCount, 1);
          expect(
            find.text('Registration failed. Check your details and try again.'),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('appNotificationBanner')),
            findsOneWidget,
          );
          expect(find.byKey(const Key('registerError')), findsNothing);
          expect(AppNotification.listenable.value?.onAction, isNull);
          expect(find.textContaining('Email already exists'), findsNothing);
          expect(registrationSucceeded, isFalse);
          expect(fixture.sessionBloc.state, isNot(isA<SessionAuthenticated>()));
          expect(errors, isEmpty);
        } finally {
          FlutterError.onError = previousOnError;
          semantics.dispose();
        }
      },
    );

    testWidgets('toggles register password visibility', (tester) async {
      await _pumpRegisterPage(tester);

      TextField passwordField = tester.widget(
        find.byKey(const Key('registerPasswordField')),
      );
      expect(passwordField.obscureText, isTrue);

      await tester.tap(
        find.byKey(const Key('toggleRegisterPasswordVisibility')),
      );
      await tester.pump();

      passwordField = tester.widget(
        find.byKey(const Key('registerPasswordField')),
      );
      expect(passwordField.obscureText, isFalse);
    });

    testWidgets(
      'does not emit Flutter errors on narrow and large-text Register states',
      (tester) async {
        final errors = <FlutterErrorDetails>[];
        final previousOnError = FlutterError.onError;
        FlutterError.onError = errors.add;
        try {
          await _pumpRegisterPage(tester, viewSize: const Size(320, 568));

          await tester.ensureVisible(find.text('Create account'));
          await tester.tap(find.text('Create account'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          await tester.ensureVisible(find.text('This field is required.'));
          await tester.ensureVisible(find.text('Enter a valid email address.'));
          await tester.ensureVisible(
            find.text('Use at least 8 characters with letters and numbers.'),
          );

          await _pumpRegisterPage(
            tester,
            viewSize: const Size(390, 844),
            textScaler: const TextScaler.linear(1.6),
          );

          await tester.ensureVisible(
            find.byKey(const Key('registerFullNameField')),
          );
          await tester.ensureVisible(
            find.byKey(const Key('registerEmailField')),
          );
          await tester.ensureVisible(
            find.byKey(const Key('registerPasswordField')),
          );
          await tester.ensureVisible(
            find.byKey(const Key('registerConfirmPasswordField')),
          );
          await tester.ensureVisible(
            find.byKey(const Key('registrationLegalNotice')),
          );
          await tester.ensureVisible(find.text('Create account'));
        } finally {
          FlutterError.onError = previousOnError;
        }

        expect(errors, isEmpty);
      },
    );
  });
}

Future<void> _enterValidRegisterFields(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const Key('registerFullNameField')),
    'Test Learner',
  );
  await tester.enterText(
    find.byKey(const Key('registerEmailField')),
    'learner@example.test',
  );
  await tester.enterText(
    find.byKey(const Key('registerPasswordField')),
    'Password1!',
  );
  await tester.enterText(
    find.byKey(const Key('registerConfirmPasswordField')),
    'Password1!',
  );
}

Future<_RegisterPageFixture> _pumpRegisterPage(
  WidgetTester tester, {
  VoidCallback? onLoginPressed,
  FakeAuthenticationRepository? repository,
  Size? viewSize,
  TextScaler? textScaler,
  Future<bool> Function(Uri) openExternalLink = openAppExternalLink,
}) async {
  if (viewSize != null) {
    tester.view.physicalSize = viewSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final preferences = await SharedPreferences.getInstance();
  final authRepository = repository ?? FakeAuthenticationRepository();
  final onboardingRepository = FakeOnboardingRepository();
  final accountSetupCache = SharedPreferencesAccountSetupCache(preferences);
  final sessionBloc = SessionBloc(
    appPreferences: FakeAppPreferences(),
    restoreSession: RestoreSessionUseCase(authRepository),
    deleteAccount: DeleteAccountUseCase(authRepository),
    logout: LogoutUseCase(authRepository),
    accountSetupResolver: AccountSetupResolver(
      repository: onboardingRepository,
      cache: accountSetupCache,
    ),
    sessionExpirationNotifier: SessionExpirationNotifier(),
  );
  final localeCubit = LocaleCubit(LocaleStorage(preferences));
  final themeCubit = ThemeCubit(ThemeModeStorage(preferences));
  final registerBloc = RegisterBloc(register: RegisterUseCase(authRepository));

  await tester.pumpWidget(
    WidgetTestApp(
      sessionBloc: sessionBloc,
      themeCubit: themeCubit,
      localeCubit: localeCubit,
      child: MediaQuery(
        data: MediaQueryData(textScaler: textScaler ?? TextScaler.noScaling),
        child: Theme(
          data: AppTheme.light(),
          child: RegisterPage(
            registerBloc: registerBloc,
            onLoginPressed: onLoginPressed,
            openExternalLink: openExternalLink,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  addTearDown(() {
    unawaited(registerBloc.close());
  });
  addTearDown(sessionBloc.close);
  addTearDown(localeCubit.close);
  addTearDown(themeCubit.close);
  return _RegisterPageFixture(
    repository: authRepository,
    sessionBloc: sessionBloc,
  );
}

final class _RegisterPageFixture {
  const _RegisterPageFixture({
    required this.repository,
    required this.sessionBloc,
  });

  final FakeAuthenticationRepository repository;
  final SessionBloc sessionBloc;
}
