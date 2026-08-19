import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:nexlingo/features/authentication/data/data_sources/demo_authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/authentication/presentation/pages/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fakes/fake_onboarding_repository.dart';
import '../../../helpers/fakes/fake_token_storage.dart';
import '../../../helpers/widget_test_app.dart';

void main() {
  group('LoginPage', () {
    testWidgets('renders normal Login state without unsupported affordances', (
      tester,
    ) async {
      await _pumpLoginPage(tester, viewSize: const Size(390, 844));

      expect(find.byKey(const Key('loginDemoCredentialHint')), findsOneWidget);
      expect(find.byKey(const Key('useDemoCredentialsButton')), findsOneWidget);
      expect(find.byKey(const Key('loginSubmitButton')), findsOneWidget);
      expect(find.text('Create an account'), findsOneWidget);
      expect(find.text('Forgot password?'), findsNothing);
    });

    testWidgets(
      'renders validation and authentication failure states accessibly',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await _pumpLoginPage(tester);

          await tester.tap(find.byKey(const Key('loginSubmitButton')));
          await tester.pumpAndSettle();
          expect(find.text('This field is required.'), findsOneWidget);
          expect(find.text('Password is required.'), findsOneWidget);

          await tester.enterText(
            find.byKey(const Key('loginEmailField')),
            'demo@nexlingo.app',
          );
          await tester.enterText(
            find.byKey(const Key('loginPasswordField')),
            'Wrong123',
          );
          await tester.tap(find.byKey(const Key('loginSubmitButton')));
          await tester.pumpAndSettle();

          expect(
            find.text('Login failed. Check your credentials and try again.'),
            findsOneWidget,
          );
          expect(
            find.bySemanticsLabel(
              'Login failed. Check your credentials and try again.',
            ),
            findsOneWidget,
          );
        } finally {
          semantics.dispose();
        }
      },
    );

    testWidgets('does not emit Flutter errors on narrow Login states', (
      tester,
    ) async {
      final errors = <FlutterErrorDetails>[];
      final previousOnError = FlutterError.onError;
      FlutterError.onError = errors.add;
      addTearDown(() => FlutterError.onError = previousOnError);

      await _pumpLoginPage(tester, viewSize: const Size(320, 568));
      await tester.ensureVisible(find.byKey(const Key('loginSubmitButton')));
      await tester.tap(find.byKey(const Key('loginSubmitButton')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('This field is required.'));
      await tester.ensureVisible(find.text('Password is required.'));
      expect(find.text('This field is required.'), findsOneWidget);
      expect(find.text('Password is required.'), findsOneWidget);
      await tester.ensureVisible(find.text('Create an account'));

      expect(errors, isEmpty);
    });

    testWidgets('keeps Login usable with large text scale', (tester) async {
      final errors = <FlutterErrorDetails>[];
      final previousOnError = FlutterError.onError;
      FlutterError.onError = errors.add;
      addTearDown(() => FlutterError.onError = previousOnError);

      await _pumpLoginPage(
        tester,
        viewSize: const Size(390, 844),
        textScaler: const TextScaler.linear(1.6),
      );

      await tester.ensureVisible(
        find.byKey(const Key('loginDemoCredentialHint')),
      );
      await tester.ensureVisible(
        find.byKey(const Key('useDemoCredentialsButton')),
      );
      await tester.ensureVisible(find.byKey(const Key('loginSubmitButton')));
      await tester.ensureVisible(find.text('Create an account'));

      expect(errors, isEmpty);
    });

    testWidgets('keeps Login card constrained on tablet width', (tester) async {
      await _pumpLoginPage(tester, viewSize: const Size(1024, 768));

      final buttonSize = tester.getSize(
        find.byKey(const Key('loginSubmitButton')),
      );
      expect(buttonSize.width, lessThanOrEqualTo(520));
      expect(find.byKey(const Key('loginDemoCredentialHint')), findsOneWidget);
    });

    testWidgets('renders redesigned login fields without social login', (
      tester,
    ) async {
      var registerPressed = false;
      await _pumpLoginPage(
        tester,
        onRegisterPressed: () => registerPressed = true,
      );

      expect(find.text('Hello!'), findsOneWidget);
      expect(find.byKey(const Key('loginEmailField')), findsOneWidget);
      expect(find.byKey(const Key('loginPasswordField')), findsOneWidget);
      expect(find.text('Continue your English learning path.'), findsWidgets);
      expect(find.text('Or login with'), findsNothing);

      await tester.ensureVisible(find.text('Create an account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create an account'));
      expect(registerPressed, isTrue);
    });

    testWidgets('shows empty fields and localized demo credential guidance', (
      tester,
    ) async {
      await _pumpLoginPage(tester);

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
      expect(find.byKey(const Key('loginDemoCredentialHint')), findsOneWidget);
      expect(find.text('Demo test account'), findsOneWidget);
      expect(
        find.textContaining(DemoAuthenticationRemoteDataSource.demoEmail),
        findsOneWidget,
      );
      expect(
        find.textContaining(DemoAuthenticationRemoteDataSource.demoPassword),
        findsOneWidget,
      );
      expect(find.byKey(const Key('useDemoCredentialsButton')), findsOneWidget);
      expect(find.text('Forgot password?'), findsNothing);
    });

    testWidgets(
      'Use demo credentials overwrites fields without authenticating',
      (tester) async {
        final fixture = await _pumpLoginPage(tester);

        await tester.enterText(
          find.byKey(const Key('loginEmailField')),
          'edited@example.com',
        );
        await tester.enterText(
          find.byKey(const Key('loginPasswordField')),
          'Edited123',
        );
        await tester.ensureVisible(
          find.byKey(const Key('useDemoCredentialsButton')),
        );
        await tester.tap(find.byKey(const Key('useDemoCredentialsButton')));
        await tester.pump();

        expect(
          tester
              .widget<TextField>(find.byKey(const Key('loginEmailField')))
              .controller
              ?.text,
          DemoAuthenticationRemoteDataSource.demoEmail,
        );
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('loginPasswordField')))
              .controller
              ?.text,
          DemoAuthenticationRemoteDataSource.demoPassword,
        );
        expect(fixture.storage.writeCount, 0);
        expect(fixture.sessionBloc.state, isNot(isA<SessionAuthenticated>()));
      },
    );

    testWidgets('empty submit activates validation without authenticating', (
      tester,
    ) async {
      final fixture = await _pumpLoginPage(tester);

      await tester.ensureVisible(find.byKey(const Key('loginSubmitButton')));
      await tester.tap(find.byKey(const Key('loginSubmitButton')));
      await tester.pumpAndSettle();

      expect(find.text('This field is required.'), findsOneWidget);
      expect(find.text('Password is required.'), findsOneWidget);
      expect(fixture.loginBloc.state.wasSubmitted, isTrue);
      expect(fixture.loginBloc.state.status, LoginStatus.initial);
      expect(fixture.loginBloc.state.failure, isNull);
      expect(fixture.storage.writeCount, 0);
      expect(fixture.sessionBloc.state, isNot(isA<SessionAuthenticated>()));
    });

    testWidgets(
      'Use demo credentials clears active validation without authenticating',
      (tester) async {
        final fixture = await _pumpLoginPage(tester);

        await tester.enterText(find.byKey(const Key('loginEmailField')), 'bad');
        await tester.enterText(find.byKey(const Key('loginPasswordField')), '');
        await tester.ensureVisible(find.byKey(const Key('loginSubmitButton')));
        await tester.tap(find.byKey(const Key('loginSubmitButton')));
        await tester.pumpAndSettle();
        expect(find.text('Enter a valid email address.'), findsOneWidget);
        expect(find.text('Password is required.'), findsOneWidget);

        await tester.ensureVisible(
          find.byKey(const Key('useDemoCredentialsButton')),
        );
        await tester.tap(find.byKey(const Key('useDemoCredentialsButton')));
        await tester.pump();

        expect(find.text('Enter a valid email address.'), findsNothing);
        expect(find.text('Password is required.'), findsNothing);
        expect(fixture.storage.writeCount, 0);
        expect(fixture.sessionBloc.state, isNot(isA<SessionAuthenticated>()));
      },
    );

    testWidgets('keeps validation quiet until first submit then updates live', (
      tester,
    ) async {
      await _pumpLoginPage(tester);

      await tester.enterText(find.byKey(const Key('loginEmailField')), 'bad');
      await tester.enterText(find.byKey(const Key('loginPasswordField')), '');
      await tester.pump();
      expect(find.text('Enter a valid email address.'), findsNothing);
      expect(find.text('Password is required.'), findsNothing);

      await tester.ensureVisible(find.byKey(const Key('loginSubmitButton')));
      await tester.tap(find.byKey(const Key('loginSubmitButton')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(find.text('Password is required.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('loginEmailField')),
        'demo@nexlingo.app',
      );
      await tester.pump();
      expect(find.text('Enter a valid email address.'), findsNothing);

      await tester.enterText(
        find.byKey(const Key('loginPasswordField')),
        'short1',
      );
      await tester.pump();
      expect(find.text('Password is required.'), findsNothing);
      expect(
        find.text('Use at least 8 characters with letters and numbers.'),
        findsNothing,
      );

      await tester.enterText(
        find.byKey(const Key('loginPasswordField')),
        'English1',
      );
      await tester.pump();
      expect(find.text('Password is required.'), findsNothing);
      expect(
        find.text('Use at least 8 characters with letters and numbers.'),
        findsNothing,
      );
    });

    testWidgets(
      'generic authentication failure clears when credentials change',
      (tester) async {
        await _pumpLoginPage(tester);

        await tester.enterText(
          find.byKey(const Key('loginEmailField')),
          'demo@nexlingo.app',
        );
        await tester.enterText(
          find.byKey(const Key('loginPasswordField')),
          'Wrong123',
        );
        await tester.tap(find.byKey(const Key('loginSubmitButton')));
        await tester.pumpAndSettle();

        expect(
          find.text('Login failed. Check your credentials and try again.'),
          findsOneWidget,
        );
        expect(find.textContaining('Invalid credentials'), findsNothing);

        await tester.enterText(
          find.byKey(const Key('loginPasswordField')),
          'English1',
        );
        await tester.pump();

        expect(
          find.text('Login failed. Check your credentials and try again.'),
          findsNothing,
        );
      },
    );

    testWidgets(
      'loading prevents duplicate submit, editing, and demo autofill',
      (tester) async {
        final repository = _PendingLoginRepository();
        await _pumpLoginPage(tester, repository: repository);

        await tester.enterText(
          find.byKey(const Key('loginEmailField')),
          DemoAuthenticationRemoteDataSource.demoEmail,
        );
        await tester.enterText(
          find.byKey(const Key('loginPasswordField')),
          DemoAuthenticationRemoteDataSource.demoPassword,
        );
        final idleButtonSize = tester.getSize(
          find.byKey(const Key('loginSubmitButton')),
        );
        await tester.tap(find.byKey(const Key('loginSubmitButton')));
        await tester.pump();

        expect(repository.loginCount, 1);
        expect(find.byKey(const ValueKey<String>('loading')), findsOneWidget);
        expect(
          tester.getSize(find.byKey(const Key('loginSubmitButton'))),
          idleButtonSize,
        );
        expect(
          tester
              .widget<FilledButton>(find.byKey(const Key('loginSubmitButton')))
              .onPressed,
          isNull,
        );
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('loginEmailField')))
              .enabled,
          isFalse,
        );
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('loginPasswordField')))
              .enabled,
          isFalse,
        );
        expect(
          tester
              .widget<TextButton>(
                find.byKey(const Key('useDemoCredentialsButton')),
              )
              .onPressed,
          isNull,
        );

        await tester.tap(
          find.byKey(const Key('loginSubmitButton')),
          warnIfMissed: false,
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.tap(
          find.byKey(const Key('useDemoCredentialsButton')),
          warnIfMissed: false,
        );
        await tester.pump();

        expect(repository.loginCount, 1);
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('loginEmailField')))
              .controller
              ?.text,
          DemoAuthenticationRemoteDataSource.demoEmail,
        );

        repository.completeSuccess();
        await tester.pumpAndSettle();
      },
    );

    testWidgets('valid demo credentials authenticate through LoginBloc', (
      tester,
    ) async {
      final fixture = await _pumpLoginPage(tester);

      await tester.enterText(
        find.byKey(const Key('loginEmailField')),
        DemoAuthenticationRemoteDataSource.demoEmail,
      );
      await tester.enterText(
        find.byKey(const Key('loginPasswordField')),
        DemoAuthenticationRemoteDataSource.demoPassword,
      );
      await tester.ensureVisible(find.byKey(const Key('loginSubmitButton')));
      await tester.tap(find.byKey(const Key('loginSubmitButton')));
      await tester.pumpAndSettle();

      expect(fixture.storage.writeCount, 1);
      expect(fixture.sessionBloc.state, isA<SessionAuthenticated>());
      final state = fixture.sessionBloc.state as SessionAuthenticated;
      expect(state.user.email, DemoAuthenticationRemoteDataSource.demoEmail);
    });

    testWidgets('password done submits through the same validated path', (
      tester,
    ) async {
      final fixture = await _pumpLoginPage(tester);

      await tester.enterText(
        find.byKey(const Key('loginEmailField')),
        DemoAuthenticationRemoteDataSource.demoEmail,
      );
      await tester.enterText(
        find.byKey(const Key('loginPasswordField')),
        DemoAuthenticationRemoteDataSource.demoPassword,
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(fixture.storage.writeCount, 1);
      expect(fixture.sessionBloc.state, isA<SessionAuthenticated>());
      final state = fixture.sessionBloc.state as SessionAuthenticated;
      expect(state.user.email, DemoAuthenticationRemoteDataSource.demoEmail);
    });

    testWidgets('toggles password visibility', (tester) async {
      await _pumpLoginPage(tester);

      TextField passwordField = tester.widget(
        find.byKey(const Key('loginPasswordField')),
      );
      expect(passwordField.obscureText, isTrue);

      await tester.tap(find.byKey(const Key('toggleLoginPasswordVisibility')));
      await tester.pump();

      passwordField = tester.widget(
        find.byKey(const Key('loginPasswordField')),
      );
      expect(passwordField.obscureText, isFalse);
    });

    testWidgets('renders Vietnamese text', (tester) async {
      await _pumpLoginPage(tester, locale: const Locale('vi'));

      expect(find.text('Chào mừng trở lại'), findsOneWidget);
      expect(find.text('Đăng nhập'), findsOneWidget);
    });

    testWidgets('does not overflow on required responsive sizes', (
      tester,
    ) async {
      final errors = <FlutterErrorDetails>[];
      final previousOnError = FlutterError.onError;
      FlutterError.onError = errors.add;
      addTearDown(() => FlutterError.onError = previousOnError);

      for (final size in <Size>[
        const Size(320, 568),
        const Size(390, 844),
        const Size(844, 390),
        const Size(600, 960),
        const Size(1024, 768),
        const Size(1366, 1024),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        await _pumpLoginPage(tester);
        expect(find.byKey(const Key('loginSubmitButton')), findsOneWidget);
      }

      expect(
        errors.where(
          (error) => error.exceptionAsString().contains('RenderFlex overflow'),
        ),
        isEmpty,
      );
    });

    testWidgets('remains usable with large text and keyboard inset', (
      tester,
    ) async {
      await _pumpLoginPage(
        tester,
        textScaler: const TextScaler.linear(1.6),
        viewInsets: const EdgeInsets.only(bottom: 280),
      );

      expect(find.byKey(const Key('loginEmailField')), findsOneWidget);
      expect(find.byKey(const Key('loginPasswordField')), findsOneWidget);
      expect(find.byKey(const Key('loginSubmitButton')), findsOneWidget);
    });
  });
}

Future<_LoginPageFixture> _pumpLoginPage(
  WidgetTester tester, {
  Locale? locale,
  VoidCallback? onRegisterPressed,
  TextScaler? textScaler,
  EdgeInsets viewInsets = EdgeInsets.zero,
  AuthenticationRepository? repository,
  Size? viewSize,
}) async {
  if (viewSize != null) {
    tester.view.physicalSize = viewSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  final logicalViewSize =
      tester.view.physicalSize / tester.view.devicePixelRatio;
  if (logicalViewSize == const Size(800, 600)) {
    tester.view.physicalSize = const Size(800, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final preferences = await SharedPreferences.getInstance();
  final storage = FakeTokenStorage();
  final authRepository =
      repository ?? AuthenticationRepositoryImpl.demo(storage);
  final sessionBloc = SessionBloc(
    restoreSession: RestoreSessionUseCase(authRepository),
    logout: LogoutUseCase(authRepository),
    onboardingRepository: FakeOnboardingRepository(),
    sessionExpirationNotifier: SessionExpirationNotifier(),
  );
  final localeCubit = LocaleCubit(LocaleStorage(preferences));
  if (locale != null) {
    await localeCubit.setLocale(locale);
  }
  final themeCubit = ThemeCubit(ThemeModeStorage(preferences));
  final loginBloc = LoginBloc(login: LoginUseCase(authRepository));

  await tester.pumpWidget(
    WidgetTestApp(
      sessionBloc: sessionBloc,
      themeCubit: themeCubit,
      localeCubit: localeCubit,
      child: MediaQuery(
        data: MediaQueryData(
          textScaler: textScaler ?? TextScaler.noScaling,
          viewInsets: viewInsets,
        ),
        child: LoginPage(
          loginBloc: loginBloc,
          onRegisterPressed: onRegisterPressed,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(() {
    unawaited(loginBloc.close());
  });
  addTearDown(sessionBloc.close);
  addTearDown(localeCubit.close);
  addTearDown(themeCubit.close);
  return _LoginPageFixture(
    sessionBloc: sessionBloc,
    loginBloc: loginBloc,
    storage: storage,
  );
}

final class _LoginPageFixture {
  const _LoginPageFixture({
    required this.sessionBloc,
    required this.loginBloc,
    required this.storage,
  });

  final SessionBloc sessionBloc;
  final LoginBloc loginBloc;
  final FakeTokenStorage storage;
}

final class _PendingLoginRepository implements AuthenticationRepository {
  final Completer<Result<AuthSession>> _loginCompleter =
      Completer<Result<AuthSession>>();
  int loginCount = 0;

  @override
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) {
    loginCount += 1;
    return _loginCompleter.future;
  }

  void completeSuccess() {
    _loginCompleter.complete(
      const Result<AuthSession>.success(
        AuthSession(
          user: DemoAuthenticatedUsers.learner,
          tokenPair: TokenPair(accessToken: 'access', refreshToken: 'refresh'),
        ),
      ),
    );
  }

  @override
  Future<Result<void>> logout() async => const Result<void>.success(null);

  @override
  Future<Result<OtpChallenge>> register({
    required String fullName,
    required String email,
    required String password,
  }) {
    throw UnimplementedError('register is not used by LoginPage tests.');
  }

  @override
  Future<Result<void>> registerBackend({
    required String fullName,
    required String email,
    required String password,
  }) {
    throw UnimplementedError('registerBackend is not used by LoginPage tests.');
  }

  @override
  Future<Result<OtpChallenge>> resendOtp({required String challengeId}) {
    throw UnimplementedError('resendOtp is not used by LoginPage tests.');
  }

  @override
  Future<Result<AuthSession?>> restoreSession() {
    throw UnimplementedError('restoreSession is not used by LoginPage tests.');
  }

  @override
  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    throw UnimplementedError('changePassword is not used by LoginPage tests.');
  }

  @override
  Future<Result<AuthSession>> verifyOtp({
    required String challengeId,
    required String otp,
  }) {
    throw UnimplementedError('verifyOtp is not used by LoginPage tests.');
  }
}
