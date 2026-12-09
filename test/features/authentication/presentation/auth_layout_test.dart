import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/register/register_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/pages/login_page.dart';
import 'package:nexlingo/features/authentication/presentation/pages/register_page.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_card.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_gradient_button.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_scaffold.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/registration_legal_notice.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/router/navigation_capture.dart';
import '../../../helpers/fakes/fake_app_preferences.dart';
import '../../../helpers/fakes/fake_authentication_repository.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);

  for (final register in [false, true]) {
    testWidgets('keyboard Done only dismisses, register=$register', (
      tester,
    ) async {
      final repository = FakeAuthenticationRepository();
      await _pumpAuth(
        tester,
        size: const Size(390, 844),
        initialRegister: register,
        repository: repository,
      );
      final prefix = register ? 'register' : 'login';
      for (final entry in {
        if (register) 'registerFullNameField': 'Test Learner',
        '${prefix}EmailField': 'learner@example.test',
        '${prefix}PasswordField': 'Password1!',
        if (register) 'registerConfirmPasswordField': 'Password1!',
      }.entries) {
        await tester.enterText(find.byKey(Key(entry.key)), entry.value);
      }
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isFalse);
      expect(repository.loginCallCount, 0);
      expect(repository.registerCallCount, 0);
      final submit = find.byKey(Key('${prefix}SubmitButton'));
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(
        register ? repository.registerCallCount : repository.loginCallCount,
        1,
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final size in [const Size(320, 568), const Size(390, 844)]) {
    testWidgets('keyboard input focus lifts only Login card $size', (
      tester,
    ) async {
      final capture = GlobalKey();
      await _pumpAuth(tester, size: size, captureKey: capture, language: 'vi');
      final background = find.byKey(const Key('login-background'));
      final backgroundRect = tester.getRect(background);
      final email = find.byKey(const Key('loginEmailField'));
      await tester.ensureVisible(email);
      await tester.tap(email);
      await tester.pumpAndSettle();
      final before = tester.getRect(find.byType(AuthCard));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.getRect(background), backgroundRect);
      expect(
        tester.widget<AuthScaffold>(find.byType(AuthScaffold)).keyboardCardLift,
        64,
      );
      if (size.height == 844) {
        expect(
          tester.getRect(find.byType(AuthCard)).top,
          closeTo(before.top - 64, .01),
        );
      }
      expect(
        tester.getRect(email).bottom,
        lessThanOrEqualTo(size.height - 300),
      );
      await captureNavigation(
        tester,
        capture,
        'login-email-keyboard-${size.width}',
      );
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      expect(
        tester.widget<AuthScaffold>(find.byType(AuthScaffold)).keyboardCardLift,
        64,
      );
      final password = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const Key('loginPasswordField')),
          matching: find.byType(EditableText),
        ),
      );
      expect(password.focusNode.hasFocus, isTrue);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(
        tester.widget<AuthScaffold>(find.byType(AuthScaffold)).keyboardCardLift,
        0,
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final register in [false, true]) {
    for (final action in [TextInputAction.next, TextInputAction.done]) {
      testWidgets(
        'IME $action advances each non-final field, register=$register',
        (tester) async {
          final repository = FakeAuthenticationRepository();
          final capture = GlobalKey();
          await _pumpAuth(
            tester,
            size: const Size(390, 844),
            initialRegister: register,
            repository: repository,
            captureKey: capture,
            language: 'vi',
          );
          final fields = register
              ? [
                  'registerFullNameField',
                  'registerEmailField',
                  'registerPasswordField',
                  'registerConfirmPasswordField',
                ]
              : ['loginEmailField', 'loginPasswordField'];
          EditableText editable(String key) => tester.widget<EditableText>(
            find.descendant(
              of: find.byKey(Key(key)),
              matching: find.byType(EditableText),
            ),
          );
          await tester.showKeyboard(find.byKey(Key(fields.first)));
          tester.view.viewInsets = const FakeViewPadding(bottom: 300);
          await tester.pumpAndSettle();
          for (var index = 0; index < fields.length - 1; index++) {
            await tester.testTextInput.receiveAction(action);
            await tester.pumpAndSettle();
            expect(editable(fields[index]).focusNode.hasFocus, isFalse);
            expect(editable(fields[index + 1]).focusNode.hasFocus, isTrue);
            expect(
              tester
                  .widget<AuthScaffold>(find.byType(AuthScaffold))
                  .keyboardCardLift,
              64,
            );
            expect(repository.loginCallCount, 0);
            expect(repository.registerCallCount, 0);
          }
          await captureNavigation(
            tester,
            capture,
            'auth-traversal-$register-${action.name}',
          );
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();
          expect(editable(fields.last).focusNode.hasFocus, isFalse);
          expect(
            tester
                .widget<AuthScaffold>(find.byType(AuthScaffold))
                .keyboardCardLift,
            0,
          );
          expect(repository.loginCallCount, 0);
          expect(repository.registerCallCount, 0);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('Register loading locks actions and preserves submit payload', (
    tester,
  ) async {
    final repository = _AuthenticationRepository();
    final pending = Completer<Result<OtpChallenge>>();
    when(
      () => repository.register(
        fullName: any(named: 'fullName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) => pending.future);
    await _pumpAuth(
      tester,
      size: const Size(390, 844),
      initialRegister: true,
      repository: repository,
    );
    for (final entry in {
      'registerFullNameField': 'Test Learner',
      'registerEmailField': 'learner@example.test',
      'registerPasswordField': 'Password1!',
      'registerConfirmPasswordField': 'Password1!',
    }.entries) {
      await tester.enterText(find.byKey(Key(entry.key)), entry.value);
    }
    final submit = find.byKey(const Key('registerSubmitButton'));
    await tester.ensureVisible(submit);
    final size = tester.getSize(submit);
    await tester.tap(submit);
    await tester.pump();
    expect(tester.getSize(submit), size);
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    expect(find.byKey(const ValueKey<String>('loading')), findsOneWidget);
    for (final field in tester.widgetList<TextField>(find.byType(TextField))) {
      expect(field.enabled, isFalse);
    }
    expect(
      tester
          .widget<RegistrationLegalNotice>(find.byType(RegistrationLegalNotice))
          .enabled,
      isFalse,
    );
    expect(
      tester
          .widget<OutlinedButton>(find.byKey(const Key('registerLoginButton')))
          .onPressed,
      isNull,
    );
    await tester.tap(submit);
    await tester.pump();
    verify(
      () => repository.register(
        fullName: 'Test Learner',
        email: 'learner@example.test',
        password: 'Password1!',
      ),
    ).called(1);
    pending.complete(
      const Result.failure(
        AppFailure(code: AppErrorCode.unknown, message: 'test failure'),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 360.0, 390.0, 430.0, 1024.0]) {
    testWidgets('Login and Register share bottom anchor at $width', (
      tester,
    ) async {
      await _pumpAuth(tester, size: Size(width, 1000));
      final login = tester.getRect(find.byType(AuthCard));
      final background = tester.getRect(
        find.byKey(const Key('login-background')),
      );
      await tester.tap(find.byKey(const Key('loginRegisterButton')));
      await tester.pumpAndSettle();
      final register = tester.getRect(find.byType(AuthCard));
      expect(register.bottom, closeTo(login.bottom, .01));
      expect(register.bottom, closeTo(1000 - 24 - AppSpacing.space12, .01));
      expect(register.left, login.left);
      expect(register.width, login.width);
      expect(register.width, lessThanOrEqualTo(AuthScaffold.maxCardWidth));
      expect(register.top, lessThan(login.top));
      expect(
        tester.getRect(find.byKey(const Key('registerBackground'))),
        background,
      );
      await tester.tap(find.byKey(const Key('registerLoginButton')));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(AuthCard)), login);
      expect(tester.takeException(), isNull);
    });
  }

  for (final size in [
    const Size(320, 568),
    const Size(360, 740),
    const Size(390, 844),
    const Size(430, 932),
    const Size(1024, 768),
  ]) {
    for (final scale in [1.0, 1.6]) {
      for (final language in ['en', 'vi']) {
        testWidgets('auth forms fit $size / $scale / $language', (
          tester,
        ) async {
          final capture = GlobalKey();
          await _pumpAuth(
            tester,
            size: size,
            scale: scale,
            language: language,
            dark: size.width == 430,
            captureKey: capture,
          );
          final name = '${size.width}-$scale-$language';
          await captureNavigation(tester, capture, 'login-$name');
          await _checkTargets(tester, [
            'loginEmailField',
            'loginPasswordField',
            'loginSubmitButton',
            'loginGoogleButton',
            'loginRegisterButton',
          ]);
          await tester.tap(find.byKey(const Key('loginRegisterButton')));
          await tester.pumpAndSettle();
          await captureNavigation(tester, capture, 'register-$name');
          await _checkTargets(tester, [
            'registerFullNameField',
            'registerEmailField',
            'registerPasswordField',
            'registerConfirmPasswordField',
            'registerSubmitButton',
            'registerLoginButton',
          ]);
          await tester.ensureVisible(
            find.byKey(const Key('registrationLegalNotice')),
          );
          await tester.pumpAndSettle();
          await captureNavigation(tester, capture, 'register-legal-$name');
          await tester.ensureVisible(
            find.byKey(const Key('registerSubmitButton')),
          );
          await tester.tap(find.byKey(const Key('registerSubmitButton')));
          await tester.pumpAndSettle();
          _checkText(tester);
          expect(tester.takeException(), isNull);
          await captureNavigation(tester, capture, 'register-errors-$name');
        });
      }
    }
  }

  for (final register in [false, true]) {
    testWidgets('keyboard keeps background fixed, register=$register', (
      tester,
    ) async {
      final capture = GlobalKey();
      await _pumpAuth(
        tester,
        size: const Size(390, 844),
        initialRegister: register,
        captureKey: capture,
      );
      final background = find.byKey(
        Key(register ? 'registerBackground' : 'login-background'),
      );
      final backgroundRect = tester.getRect(background);
      final imageElement = tester.element(background);
      final prefix = register ? 'register' : 'login';
      final field = find.byKey(
        Key(register ? 'registerConfirmPasswordField' : 'loginPasswordField'),
      );
      await tester.ensureVisible(field);
      await tester.tap(field);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).resizeToAvoidBottomInset,
        isFalse,
      );
      expect(tester.getRect(background), backgroundRect);
      expect(tester.element(background), same(imageElement));
      final image = tester.widget<Image>(background);
      expect(image.fit, BoxFit.cover);
      expect(image.alignment, Alignment.topCenter);
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      expect(tester.getRect(field).bottom, lessThanOrEqualTo(844 - 300));
      final submit = find.byKey(Key('${prefix}SubmitButton'));
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      expect(submit.hitTestable(), findsOneWidget);
      expect(tester.getRect(submit).bottom, lessThanOrEqualTo(844 - 300));
      await captureNavigation(tester, capture, '$prefix-keyboard');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('primary loading keeps geometry and exposes progress semantics', (
    tester,
  ) async {
    var loading = false;
    late StateSetter update;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 240,
              child: StatefulBuilder(
                builder: (context, setState) {
                  update = setState;
                  return AuthGradientButton(
                    label: 'Create account',
                    loading: loading,
                    loadingLabel: 'Creating account',
                    onPressed: () {},
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    final rect = tester.getRect(find.byType(FilledButton));
    update(() => loading = true);
    await tester.pump();
    expect(tester.getRect(find.byType(FilledButton)), rect);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .semanticsLabel,
      'Creating account',
    );
  });
}

Future<void> _checkTargets(WidgetTester tester, List<String> keys) async {
  for (final key in keys) {
    final target = find.byKey(Key(key));
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    expect(target.hitTestable(), findsOneWidget);
    expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
  }
  _checkText(tester);
  expect(tester.takeException(), isNull);
}

void _checkText(WidgetTester tester) {
  for (final text in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  )) {
    expect(text.didExceedMaxLines, isFalse, reason: text.text.toPlainText());
  }
}

Future<void> _pumpAuth(
  WidgetTester tester, {
  required Size size,
  double scale = 1,
  String language = 'en',
  bool dark = false,
  bool initialRegister = false,
  GlobalKey? captureKey,
  AuthenticationRepository? repository,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 24);
  tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
  addTearDown(tester.view.reset);
  repository ??= FakeAuthenticationRepository();
  final login = LoginBloc(login: LoginUseCase(repository));
  final register = RegisterBloc(register: RegisterUseCase(repository));
  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  final cache = SharedPreferencesAccountSetupCache(preferences);
  final session = SessionBloc(
    appPreferences: FakeAppPreferences(),
    restoreSession: RestoreSessionUseCase(repository),
    deleteAccount: DeleteAccountUseCase(repository),
    logout: LogoutUseCase(repository),
    accountSetupResolver: AccountSetupResolver(
      repository: FakeOnboardingRepository(),
      cache: cache,
    ),
    sessionExpirationNotifier: SessionExpirationNotifier(),
  );
  addTearDown(() {
    unawaited(login.close());
  });
  addTearDown(() {
    unawaited(register.close());
  });
  addTearDown(session.close);
  var showRegister = initialRegister;
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: navigationCaptureTheme(dark ? AppTheme.dark() : AppTheme.light()),
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: RepaintBoundary(key: captureKey, child: child),
      ),
      home: BlocProvider<SessionBloc>.value(
        value: session,
        child: StatefulBuilder(
          builder: (context, setState) => showRegister
              ? RegisterPage(
                  registerBloc: register,
                  onLoginPressed: () => setState(() => showRegister = false),
                )
              : LoginPage(
                  loginBloc: login,
                  onRegisterPressed: () => setState(() => showRegister = true),
                ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _AuthenticationRepository extends Mock
    implements AuthenticationRepository {}
