import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/forgot_password_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/forgot_password/forgot_password_cubit.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/register/register_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/email_otp_status.dart';
import 'package:nexlingo/features/authentication/presentation/pages/forgot_password_page.dart';
import 'package:nexlingo/features/authentication/presentation/pages/register_page.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_otp_card.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_scaffold.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:pinput/pinput.dart';

import '../../../app/router/navigation_capture.dart';
import '../../../helpers/fakes/fake_authentication_repository.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  tearDown(AppNotification.removeCurrent);

  testWidgets(
    'six OTP cells preserve editing; Done dismisses and only Verify submits',
    (tester) async {
      final now = DateTime.now();
      String? submitted;
      final status = EmailOtpStatus(
        email: 'learner@example.test',
        expiresAt: now.add(const Duration(minutes: 10)),
        resendAt: now.add(const Duration(seconds: 30)),
      );
      await _pump(
        tester,
        child: AuthScaffold(
          child: AuthOtpCard(
            status: status,
            onVerify: (code) => submitted = code,
            onResend: () {},
            onEditEmail: () {},
          ),
        ),
      );
      final field = find.byKey(const Key('authOtpField'));
      final pin = tester.widget<Pinput>(field);
      expect(pin.length, 6);
      expect(pin.autofillHints, contains(AutofillHints.oneTimeCode));
      expect(find.text('Resend'), findsOneWidget);
      expect(find.textContaining('Resend in'), findsNothing);
      expect(
        tester.getRect(find.byKey(const Key('authOtpResend'))).right,
        closeTo(tester.getRect(field).right, 1),
      );
      expect(
        tester
            .widget<TextButton>(find.byKey(const Key('authOtpResend')))
            .onPressed,
        isNull,
      );
      await tester.enterText(field, '01 23-45xyz6');
      await tester.pumpAndSettle();
      expect(pin.controller!.text, '012345');
      expect(pin.focusNode!.hasFocus, isTrue);
      expect(submitted, isNull);
      for (final digit in ['0', '1', '2', '3', '4', '5']) {
        expect(
          find.descendant(of: field, matching: find.text(digit)),
          findsOneWidget,
        );
      }
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '01234',
          selection: TextSelection.collapsed(offset: 5),
        ),
      );
      await tester.pump();
      expect(pin.controller!.text, '01234');
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '019345',
          selection: TextSelection.collapsed(offset: 3),
        ),
      );
      await tester.pump();
      expect(pin.controller!.text, '019345');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(submitted, isNull);
      expect(pin.focusNode!.hasFocus, isFalse);
      await tester.tap(find.byKey(const Key('authOtpVerify')));
      await tester.pump();
      expect(submitted, '019345');
      expect(pin.focusNode!.hasFocus, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'successful resend clears digits and restores focus; failed resend retains digits',
    (tester) async {
      final now = DateTime.now();
      final ready = EmailOtpStatus(
        email: 'learner@example.test',
        expiresAt: now.add(const Duration(minutes: 10)),
        resendAt: now.subtract(const Duration(seconds: 1)),
      );
      final status = ValueNotifier(ready);
      addTearDown(status.dispose);
      var succeed = false;
      await _pump(
        tester,
        child: ValueListenableBuilder(
          valueListenable: status,
          builder: (context, value, _) => AuthScaffold(
            child: AuthOtpCard(
              status: value,
              onVerify: (_) {},
              onResend: () {
                if (succeed) {
                  status.value = EmailOtpStatus(
                    email: ready.email,
                    expiresAt: ready.expiresAt.add(const Duration(minutes: 1)),
                    resendAt: now.add(const Duration(seconds: 60)),
                  );
                }
              },
              onEditEmail: () {},
            ),
          ),
        ),
      );
      final field = find.byKey(const Key('authOtpField'));
      await tester.enterText(field, '012345');
      await tester.ensureVisible(find.byKey(const Key('authOtpResend')));
      await tester.tap(find.byKey(const Key('authOtpResend')));
      await tester.pumpAndSettle();
      expect(tester.widget<Pinput>(field).controller!.text, '012345');
      succeed = true;
      await tester.tap(find.byKey(const Key('authOtpResend')));
      await tester.pumpAndSettle();
      final pin = tester.widget<Pinput>(field);
      expect(pin.controller!.text, isEmpty);
      expect(pin.focusNode!.hasFocus, isTrue);
      expect(find.text('Resend'), findsOneWidget);
      expect(
        tester
            .widget<TextButton>(find.byKey(const Key('authOtpResend')))
            .onPressed,
        isNull,
      );
    },
  );

  testWidgets('expired OTP disables verification but keeps explicit recovery', (
    tester,
  ) async {
    final now = DateTime.now();
    var verifies = 0, resends = 0, edits = 0;
    final boundary = GlobalKey();
    await _pump(
      tester,
      locale: 'vi',
      boundary: boundary,
      child: AuthScaffold(
        child: AuthOtpCard(
          status: EmailOtpStatus(
            email: 'learner@example.test',
            expiresAt: now.subtract(const Duration(seconds: 1)),
            resendAt: now.subtract(const Duration(seconds: 30)),
          ),
          onVerify: (_) => verifies++,
          onResend: () => resends++,
          onEditEmail: () => edits++,
        ),
      ),
    );
    expect(
      tester.widget<Pinput>(find.byKey(const Key('authOtpField'))).enabled,
      isFalse,
    );
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('authOtpVerify')))
          .onPressed,
      isNull,
    );
    await tester.ensureVisible(find.byKey(const Key('authOtpResend')));
    await tester.tap(find.byKey(const Key('authOtpResend')));
    await tester.ensureVisible(find.byKey(const Key('authOtpEditEmail')));
    await tester.tap(find.byKey(const Key('authOtpEditEmail')));
    expect((verifies, resends, edits), (0, 1, 1));
    await tester.pumpAndSettle();
    await captureNavigation(tester, boundary, 'expired-otp-vi');
    expect(tester.takeException(), isNull);
  });

  testWidgets('validates email then opens OTP, with explicit email editing', (
    tester,
  ) async {
    final pending = Completer<Result<void>>();
    final repository = FakeAuthenticationRepository()
      ..onForgotPassword = (_) => pending.future;
    final cubit = ForgotPasswordCubit(ForgotPasswordUseCase(repository));
    addTearDown(cubit.close);
    var returned = false;
    await _pump(
      tester,
      child: BlocProvider.value(
        value: cubit,
        child: ForgotPasswordPage(onLoginPressed: () => returned = true),
      ),
    );
    final submit = find.byKey(const Key('forgotPasswordSubmitButton'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pump();
    expect(cubit.state.invalidEmail, isTrue);
    expect(repository.forgotPasswordCallCount, 0);
    await tester.enterText(
      find.byKey(const Key('forgotPasswordEmailField')),
      ' Learner@Example.test ',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(repository.forgotPasswordCallCount, 0);
    expect(tester.testTextInput.isVisible, isFalse);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pump();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('forgotPasswordEmailField')))
          .enabled,
      isFalse,
    );
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    expect(repository.forgotPasswordCallCount, 1);
    pending.complete(const Result.success(null));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('authOtpField')), findsOneWidget);
    expect(
      find.textContaining('Check your email and enter the 6-digit'),
      findsOneWidget,
    );
    expect(find.text('learner@example.test'), findsOneWidget);
    expect(submit, findsNothing);
    expect(returned, isFalse);
    await tester.ensureVisible(find.byKey(const Key('authOtpEditEmail')));
    await tester.tap(find.byKey(const Key('authOtpEditEmail')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('forgotPasswordEmailField')), findsOneWidget);
    expect(returned, isFalse);
  });

  testWidgets('error keeps email and hides raw backend content before retry', (
    tester,
  ) async {
    final repository = FakeAuthenticationRepository()
      ..forgotPasswordResult = const Result.failure(
        AppFailure(
          code: AppErrorCode.server,
          message: 'private account does not exist',
        ),
      );
    final cubit = ForgotPasswordCubit(ForgotPasswordUseCase(repository));
    addTearDown(cubit.close);
    await _pump(
      tester,
      child: BlocProvider.value(
        value: cubit,
        child: ForgotPasswordPage(
          initialEmail: 'learner@example.test',
          onLoginPressed: () {},
        ),
      ),
    );
    final submit = find.byKey(const Key('forgotPasswordSubmitButton'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.textContaining('private account'), findsNothing);
    expect(
      find.textContaining('Unable to send a verification code'),
      findsOneWidget,
    );
    expect(find.text('learner@example.test'), findsOneWidget);
    repository.forgotPasswordResult = const Result.success(null);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('authOtpField')), findsOneWidget);
  });

  testWidgets('OTP, resend and reset failures use repeatable banners', (
    tester,
  ) async {
    const failure = AppFailure(
      code: AppErrorCode.server,
      message: 'private detail',
    );
    final repository = FakeAuthenticationRepository()
      ..verifyResetResult = const Result.failure(failure)
      ..resetPasswordResult = const Result.failure(failure);
    var now = DateTime.now();
    final cubit = ForgotPasswordCubit(
      ForgotPasswordUseCase(repository),
      now: () => now,
    );
    addTearDown(cubit.close);
    await _pump(
      tester,
      child: BlocProvider.value(
        value: cubit,
        child: ForgotPasswordPage(onLoginPressed: () {}),
      ),
    );
    await cubit.submit('learner@example.test');
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      AppNotification.removeCurrent();
      await cubit.verify('012345');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      expect(find.byKey(const Key('authOtpError')), findsNothing);
      expect(AppNotification.listenable.value?.onAction, isNull);
    }
    now = now.add(const Duration(seconds: 61));
    repository.forgotPasswordResult = const Result.failure(failure);
    AppNotification.removeCurrent();
    await cubit.resend();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
    expect(find.byKey(const Key('authOtpField')), findsOneWidget);
    repository.verifyResetResult = const Result.success(
      PasswordResetGrant(token: 'private-grant', expiresInSeconds: 600),
    );
    await cubit.verify('012345');
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      AppNotification.removeCurrent();
      await cubit.reset('Password1!', 'Password1!');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      expect(find.byKey(const Key('resetPasswordError')), findsNothing);
      expect(find.byKey(const Key('resetPasswordField')), findsOneWidget);
      expect(find.text('private detail'), findsNothing);
      expect(AppNotification.listenable.value?.onAction, isNull);
    }
    expect(repository.resetPasswordCalls, 2);
  });

  for (final locale in ['vi', 'en']) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('email screens fit $locale scale $scale on narrow mobile', (
        tester,
      ) async {
        final boundary = GlobalKey();
        final repository =
            FakeAuthenticationRepository(
                registerResult: const Result.success(null),
              )
              ..verifyResetResult = const Result.success(
                PasswordResetGrant(
                  token: 'reset-secret',
                  expiresInSeconds: 600,
                ),
              );
        final cubit = ForgotPasswordCubit(ForgotPasswordUseCase(repository));
        final register = RegisterBloc(register: RegisterUseCase(repository));
        addTearDown(cubit.close);
        addTearDown(() => unawaited(register.close()));
        final size = scale == 1 ? const Size(390, 844) : const Size(320, 640);
        await _pump(
          tester,
          locale: locale,
          scale: scale,
          size: size,
          boundary: boundary,
          child: BlocProvider.value(
            value: cubit,
            child: ForgotPasswordPage(onLoginPressed: () {}),
          ),
        );
        await captureNavigation(
          tester,
          boundary,
          'recovery-form-$locale-$scale',
        );
        expect(tester.takeException(), isNull);
        await cubit.submit('learner.with.a.long.email.address@example.test');
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('authOtpVerify')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          boundary,
          'recovery-email-$locale-$scale',
        );
        final recoveryCodeRect = tester.getRect(
          find.byKey(const Key('authOtpField')),
        );
        final recoveryResendRect = tester.getRect(
          find.byKey(const Key('authOtpResend')),
        );
        repository.verifyResetResult = const Result.failure(
          AppFailure(
            code: AppErrorCode.validation,
            message: 'private invalid OTP detail',
          ),
        );
        await cubit.verify('123456');
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('authOtpError')), findsNothing);
        expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
        await tester.pumpAndSettle();
        expect(find.text('private invalid OTP detail'), findsNothing);
        await captureNavigation(tester, boundary, 'otp-error-$locale-$scale');
        repository.verifyResetResult = const Result.success(
          PasswordResetGrant(token: 'reset-secret', expiresInSeconds: 600),
        );
        await cubit.verify('012345');
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const Key('resetPasswordSubmit')),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('resetPasswordField')), findsOneWidget);
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          boundary,
          'reset-password-$locale-$scale',
        );
        await _pump(
          tester,
          locale: locale,
          scale: scale,
          size: size,
          boundary: boundary,
          child: RegisterPage(registerBloc: register, onLoginPressed: () {}),
        );
        await tester.ensureVisible(
          find.byKey(const Key('registerSubmitButton')),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          boundary,
          'registration-form-$locale-$scale',
        );
        register.add(
          const RegisterSubmitted(
            fullName: 'Test Learner',
            email: 'learner.with.a.long.email.address@example.test',
            password: 'Password1!',
            confirmPassword: 'Password1!',
          ),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('authOtpVerify')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          boundary,
          'registration-otp-$locale-$scale',
        );
        expect(
          tester.getRect(find.byKey(const Key('authOtpField'))),
          recoveryCodeRect,
        );
        expect(
          tester.getRect(find.byKey(const Key('authOtpResend'))),
          recoveryResendRect,
        );
        repository.verifyRegistrationResult = const Result.success(null);
        await tester.enterText(find.byKey(const Key('authOtpField')), '012345');
        await tester.pumpAndSettle();
        await captureNavigation(
          tester,
          boundary,
          'registration-otp-filled-$locale-$scale',
        );
        await tester.ensureVisible(find.byKey(const Key('authOtpVerify')));
        await tester.tap(find.byKey(const Key('authOtpVerify')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('registrationSuccessTitle')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
        expect(find.byKey(const Key('authOtpField')), findsNothing);
        await tester.ensureVisible(
          find.byKey(const Key('registrationSuccessLogin')),
        );
        await captureNavigation(
          tester,
          boundary,
          'registration-success-$locale-$scale',
        );
        expect(repository.loginCallCount, 0);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final failure in [
    (AppErrorCode.networkUnavailable, 'No internet connection.'),
    (AppErrorCode.timeout, 'The system is taking too long to respond.'),
    (AppErrorCode.server, 'Registration failed.'),
  ]) {
    testWidgets('registration failure uses a banner: ${failure.$1}', (
      tester,
    ) async {
      final repository = FakeAuthenticationRepository(
        registerResult: Result.failure(
          AppFailure(code: failure.$1, message: 'private backend content'),
        ),
      );
      final bloc = RegisterBloc(register: RegisterUseCase(repository));
      addTearDown(() => unawaited(bloc.close()));
      var loginCount = 0;
      final boundary = GlobalKey();
      await _pump(
        tester,
        boundary: boundary,
        child: RegisterPage(
          registerBloc: bloc,
          onLoginPressed: () => loginCount++,
        ),
      );
      for (final field in {
        'registerFullNameField': 'Test Learner',
        'registerEmailField': 'learner@example.test',
        'registerPasswordField': 'Password1!',
        'registerConfirmPasswordField': 'Password1!',
      }.entries) {
        await tester.enterText(find.byKey(Key(field.key)), field.value);
      }
      tester.testTextInput.hide();
      final submit = find.byKey(const Key('registerSubmitButton'));
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(loginCount, 0);
      expect(find.byKey(const Key('registerError')), findsNothing);
      expect(find.textContaining(failure.$2), findsOneWidget);
      expect(find.text('private backend content'), findsNothing);
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      expect(AppNotification.listenable.value?.onAction, isNull);
      expect(find.text('learner@example.test'), findsOneWidget);
      await tester.pumpAndSettle();
      await captureNavigation(
        tester,
        boundary,
        'register-banner-${failure.$1.name}',
      );
      expect(tester.takeException(), isNull);
      repository.onRegister = () async => const Result.success(null);
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(loginCount, 0);
      expect(find.byKey(const Key('authOtpField')), findsOneWidget);
      expect(find.byKey(const Key('registerError')), findsNothing);
      expect(find.byKey(const Key('emailReceiptLoginButton')), findsNothing);
      expect(repository.registerCallCount, 2);
      expect(repository.loginCallCount, 0);
    });
  }

  testWidgets(
    'recovery accepts keyboard entry on a small screen in dark mode',
    (tester) async {
      final cubit = ForgotPasswordCubit(
        ForgotPasswordUseCase(FakeAuthenticationRepository()),
      );
      addTearDown(cubit.close);
      await _pump(
        tester,
        size: const Size(320, 640),
        dark: true,
        child: BlocProvider.value(
          value: cubit,
          child: ForgotPasswordPage(onLoginPressed: () {}),
        ),
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      addTearDown(tester.view.resetViewInsets);
      final field = find.byKey(const Key('forgotPasswordEmailField'));
      await tester.enterText(field, 'learner@example.test');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(cubit.state.otp, isNull);
      expect(tester.testTextInput.isVisible, isFalse);
      final submit = find.byKey(const Key('forgotPasswordSubmitButton'));
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(cubit.state.status, ForgotPasswordStatus.emailRequested);
    },
  );
  testWidgets('reset password Done dismisses without changing the password', (
    tester,
  ) async {
    final repository = FakeAuthenticationRepository()
      ..verifyResetResult = const Result.success(
        PasswordResetGrant(token: 'reset-secret', expiresInSeconds: 600),
      );
    final cubit = ForgotPasswordCubit(ForgotPasswordUseCase(repository));
    addTearDown(cubit.close);
    await cubit.submit('learner@example.test');
    await cubit.verify('012345');
    await _pump(
      tester,
      child: BlocProvider.value(
        value: cubit,
        child: ForgotPasswordPage(onLoginPressed: () {}),
      ),
    );
    await tester.enterText(
      find.byKey(const Key('resetPasswordField')),
      'Password1!',
    );
    await tester.enterText(
      find.byKey(const Key('resetConfirmPasswordField')),
      'Password1!',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(repository.resetPasswordCalls, 0);
    expect(tester.testTextInput.isVisible, isFalse);
    final submit = find.byKey(const Key('resetPasswordSubmit'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(repository.resetPasswordCalls, 1);
  });
}

Future<void> _pump(
  WidgetTester tester, {
  required Widget child,
  String locale = 'en',
  double scale = 1,
  Size size = const Size(390, 844),
  bool dark = false,
  GlobalKey? boundary,
}) async {
  addTearDown(() => tester.pumpWidget(const SizedBox()));
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: navigationCaptureTheme(dark ? AppTheme.dark() : AppTheme.light()),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: RepaintBoundary(
          key: boundary,
          child: AppNotificationHost(child: child!),
        ),
      ),
      home: child,
    ),
  );
  await tester.pumpAndSettle();
}
