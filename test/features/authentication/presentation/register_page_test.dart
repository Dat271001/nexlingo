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
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/register/register_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/authentication/presentation/pages/register_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fakes/fake_app_preferences.dart';
import '../../../helpers/fakes/fake_authentication_repository.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';
import '../../../helpers/widget_test_app.dart';

void main() {
  group('RegisterPage', () {
    testWidgets('renders redesigned register fields supported by API only', (
      tester,
    ) async {
      await _pumpRegisterPage(tester);

      expect(find.byKey(const Key('registerBackground')), findsOneWidget);
      expect(find.text('Create your account'), findsOneWidget);
      expect(
        find.text('Create your account, then log in to continue.'),
        findsOneWidget,
      );
      expect(find.textContaining('email verification'), findsNothing);
      expect(find.text('Full name'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Confirm password'), findsOneWidget);
      expect(find.text('I agree to the terms'), findsOneWidget);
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

    testWidgets('terms checkbox remains local-only validation', (tester) async {
      final fixture = await _pumpRegisterPage(tester);

      await _enterValidRegisterFields(tester);
      await tester.ensureVisible(find.text('Create account'));
      await tester.tap(find.text('Create account'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Accept the terms to continue.'), findsOneWidget);
      expect(fixture.repository.registerCallCount, 0);
    });

    testWidgets('checking terms after validation does not show auth failure', (
      tester,
    ) async {
      final fixture = await _pumpRegisterPage(tester);

      await _enterValidRegisterFields(tester);
      await tester.ensureVisible(find.text('Create account'));
      await tester.tap(find.text('Create account'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Accept the terms to continue.'), findsOneWidget);
      expect(
        find.text('Registration failed. Check your details and try again.'),
        findsNothing,
      );
      expect(fixture.repository.registerCallCount, 0);

      await tester.ensureVisible(find.byType(CheckboxListTile));
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pump();

      expect(find.text('Accept the terms to continue.'), findsNothing);
      expect(
        find.text('Registration failed. Check your details and try again.'),
        findsNothing,
      );
      expect(fixture.repository.registerCallCount, 0);
    });

    testWidgets(
      'successful registration shows feedback without authenticating',
      (tester) async {
        var registrationSucceeded = false;
        final fixture = await _pumpRegisterPage(
          tester,
          repository: FakeAuthenticationRepository(
            registerResult: const Result<void>.success(null),
          ),
          onRegistrationSucceeded: () => registrationSucceeded = true,
        );

        await _enterValidRegisterFields(tester);
        await tester.ensureVisible(find.byType(CheckboxListTile));
        await tester.tap(find.byType(CheckboxListTile));
        await tester.ensureVisible(find.text('Create account'));
        await tester.tap(find.text('Create account'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(fixture.repository.registerCallCount, 1);
        expect(
          find.text('Account created. Log in to continue.'),
          findsOneWidget,
        );
        expect(registrationSucceeded, isTrue);
        expect(fixture.sessionBloc.state, isNot(isA<SessionAuthenticated>()));
      },
    );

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
            onRegistrationSucceeded: () => registrationSucceeded = true,
          );

          await _enterValidRegisterFields(tester);
          await tester.ensureVisible(find.byType(CheckboxListTile));
          await tester.tap(find.byType(CheckboxListTile));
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
            find.bySemanticsLabel(
              'Registration failed. Check your details and try again.',
            ),
            findsOneWidget,
          );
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
          await tester.ensureVisible(
            find.text('Accept the terms to continue.'),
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
          await tester.ensureVisible(find.byType(CheckboxListTile));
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
  VoidCallback? onRegistrationSucceeded,
  FakeAuthenticationRepository? repository,
  Size? viewSize,
  TextScaler? textScaler,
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
    logout: LogoutUseCase(authRepository),
    accountSetupResolver: AccountSetupResolver(
      repository: onboardingRepository,
      cache: accountSetupCache,
    ),
    accountSetupCache: accountSetupCache,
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
            onRegistrationSucceeded: onRegistrationSucceeded ?? () {},
            onLoginPressed: onLoginPressed,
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
