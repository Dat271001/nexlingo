import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/app/authentication_flow.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/auth/token_pair.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:nexlingo/features/authentication/data/dto/authentication_dtos.dart';
import 'package:nexlingo/features/authentication/data/dto/email_otp_dtos.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/entities/oauth_failure.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:nexlingo/features/authentication/domain/repositories/oauth_browser.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/exchange_oauth_code_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/login_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/authentication/presentation/pages/login_page.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/router/navigation_capture.dart';
import '../../../helpers/fakes/fake_app_preferences.dart';
import '../../../helpers/fakes/fake_authentication_repository.dart';
import '../../../helpers/fakes/fake_oauth_browser.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';
import '../../../helpers/fakes/fake_token_storage.dart';
import '../../../helpers/widget_test_app.dart';

const String _validEmail = 'learner@example.test';
const String _validPassword = 'English1';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  tearDown(AppNotification.removeCurrent);

  group('LoginPage', () {
    testWidgets(
      'iOS offers email recovery without social login or separator',
      (tester) async {
        await _pumpLoginPage(
          tester,
          onForgotPasswordPressed: (_) {},
          viewSize: const Size(820, 1180),
        );
        expect(find.byKey(const Key('loginGoogleButton')), findsNothing);
        expect(find.byType(Divider), findsNothing);
        expect(
          find.byKey(const Key('loginForgotPasswordButton')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('loginEmailField')), findsOneWidget);
        expect(LoginBloc.googleEnabled, isFalse);
      },
      variant: const TargetPlatformVariant({TargetPlatform.iOS}),
    );

    testWidgets('recovery link is plain text and passes the trimmed email', (
      tester,
    ) async {
      String? email;
      final boundary = GlobalKey();
      await _pumpLoginPage(
        tester,
        viewSize: const Size(390, 844),
        captureKey: boundary,
        onForgotPasswordPressed: (value) => email = value,
      );
      final link = find.byKey(const Key('loginForgotPasswordButton'));
      final surface = tester.widget<Material>(
        find.descendant(of: link, matching: find.byType(Material)),
      );
      expect(surface.color, Colors.transparent);
      expect((surface.shape! as OutlinedBorder).side, BorderSide.none);
      await captureNavigation(tester, boundary, 'login-text-recovery-link');
      await tester.enterText(
        find.byKey(const Key('loginEmailField')),
        ' $_validEmail ',
      );
      await tester.ensureVisible(link);
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(email, _validEmail);
      expect(tester.testTextInput.isVisible, isFalse);
    });
    testWidgets(
      'Google cancellation leaves entered form intact and announces no error',
      (tester) async {
        final pending = Completer<String?>();
        final browser = FakeOAuthBrowser()..onOpen = () => pending.future;
        final repo = FakeAuthenticationRepository();
        await _pumpLoginPage(tester, repository: repo, oauthBrowser: browser);
        await tester.enterText(
          find.byKey(const Key('loginEmailField')),
          _validEmail,
        );
        await tester.enterText(
          find.byKey(const Key('loginPasswordField')),
          _validPassword,
        );
        await tester.ensureVisible(find.byKey(const Key('loginGoogleButton')));
        await tester.tap(find.byKey(const Key('loginGoogleButton')));
        await tester.pump();
        expect(browser.openCount, 1);
        expect(find.byType(SvgPicture), findsNothing);
        expect(
          find.descendant(
            of: find.byKey(const Key('loginGoogleButton')),
            matching: find.byType(CircularProgressIndicator),
          ),
          findsOneWidget,
        );
        expect(
          tester
              .widget<OutlinedButton>(
                find.byKey(const Key('loginGoogleButton')),
              )
              .onPressed,
          isNull,
        );
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('loginEmailField')))
              .enabled,
          isTrue,
        );
        pending.complete(null);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('loginErrorNotice')), findsNothing);
        expect(find.byType(SvgPicture), findsOneWidget);
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('loginPasswordField')))
              .controller!
              .text,
          _validPassword,
        );
        expect(
          tester
              .widget<OutlinedButton>(
                find.byKey(const Key('loginGoogleButton')),
              )
              .onPressed,
          isNotNull,
        );
        expect(repo.exchangeCallCount, 0);
      },
    );

    for (final (failure, copy) in [
      (OAuthFailure.accountLocked, 'Tài khoản của bạn đã bị khóa.'),
      (OAuthFailure.expired, 'Phiên đăng nhập đã hết hạn. Vui lòng thử lại.'),
    ]) {
      testWidgets('Google $failure shows localized inline recovery', (
        tester,
      ) async {
        final repo = FakeAuthenticationRepository()
          ..exchangeResult = Result.failure(
            AppFailure(
              code: AppErrorCode.validation,
              message: 'private backend enum',
              cause: failure,
            ),
          );
        final browser = FakeOAuthBrowser()
          ..onOpen = () async =>
              'englishapp://oauth2/redirect?code=550e8400-e29b-41d4-a716-446655440000';
        await _pumpLoginPage(
          tester,
          repository: repo,
          oauthBrowser: browser,
          locale: const Locale('vi'),
        );
        await tester.ensureVisible(find.byKey(const Key('loginGoogleButton')));
        await tester.tap(find.byKey(const Key('loginGoogleButton')));
        await tester.pumpAndSettle();
        expect(find.text(copy), findsOneWidget);
        expect(find.textContaining('private backend'), findsNothing);
        expect(repo.exchangeCallCount, 1);
      });
    }

    for (final width in [320.0, 360.0, 390.0, 430.0]) {
      for (final scale in [1.0, 1.3, 1.6]) {
        for (final language in ['en', 'vi']) {
          testWidgets('rendered auth $width/$scale/$language', (tester) async {
            final key = GlobalKey();
            await _pumpLoginPage(
              tester,
              viewSize: Size(width, 844),
              locale: Locale(language),
              textScaler: TextScaler.linear(scale),
              dark: width == 430,
              captureKey: key,
              onRegisterPressed: () {},
            );
            await captureNavigation(
              tester,
              key,
              'oauth-$width-$scale-$language',
            );
            for (final id in [
              'loginEmailField',
              'loginPasswordField',
              'loginSubmitButton',
              'loginGoogleButton',
            ]) {
              final target = find.byKey(Key(id));
              await tester.ensureVisible(target);
              await tester.pumpAndSettle();
              expect(target.hitTestable(), findsOneWidget);
              expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
            }
            expect(tester.takeException(), isNull);
            await captureNavigation(
              tester,
              key,
              'oauth-$width-$scale-$language-bottom',
            );
          });
        }
      }
    }
    testWidgets('renders normal Login state without unsupported affordances', (
      tester,
    ) async {
      await _pumpLoginPage(tester, viewSize: const Size(390, 844));

      expect(find.byKey(const Key('loginDemoCredentialHint')), findsNothing);
      expect(find.byKey(const Key('useDemoCredentialsButton')), findsNothing);
      expect(find.textContaining('demo@nexlingo.app'), findsNothing);
      expect(find.textContaining('English1'), findsNothing);
      expect(find.byKey(const Key('loginSubmitButton')), findsOneWidget);
      expect(find.text('Create an account'), findsOneWidget);
      expect(find.text('Forgot password?'), findsNothing);
    });

    testWidgets(
      'keeps field validation inline and shows an authentication banner',
      (tester) async {
        final errors = <FlutterErrorDetails>[];
        final previousOnError = FlutterError.onError;
        FlutterError.onError = errors.add;
        final semantics = tester.ensureSemantics();
        try {
          await _pumpLoginPage(tester);

          await tester.tap(find.byKey(const Key('loginSubmitButton')));
          await tester.pumpAndSettle();
          expect(find.text('This field is required.'), findsOneWidget);
          expect(find.text('Password is required.'), findsOneWidget);
          expect(find.byKey(const Key('appNotificationBanner')), findsNothing);

          await tester.enterText(
            find.byKey(const Key('loginEmailField')),
            _validEmail,
          );
          await tester.enterText(
            find.byKey(const Key('loginPasswordField')),
            'Wrong123',
          );
          await tester.tap(find.byKey(const Key('loginSubmitButton')));
          await tester.pumpAndSettle();

          expect(find.byKey(const Key('loginErrorNotice')), findsOneWidget);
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
          expect(find.textContaining('Invalid credentials'), findsNothing);
          expect(find.byKey(const ValueKey<String>('loading')), findsNothing);
          expect(
            tester
                .widget<FilledButton>(
                  find.byKey(const Key('loginSubmitButton')),
                )
                .onPressed,
            isNotNull,
          );
          expect(
            tester
                .widget<TextField>(find.byKey(const Key('loginEmailField')))
                .controller
                ?.text,
            _validEmail,
          );
          expect(
            tester
                .widget<TextField>(find.byKey(const Key('loginPasswordField')))
                .controller
                ?.text,
            'Wrong123',
          );
          expect(errors, isEmpty);
          AppNotification.removeCurrent();
          await tester.pump();
        } finally {
          FlutterError.onError = previousOnError;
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

      await tester.ensureVisible(find.byKey(const Key('loginEmailField')));
      await tester.ensureVisible(find.byKey(const Key('loginPasswordField')));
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
      expect(find.byKey(const Key('loginDemoCredentialHint')), findsNothing);
    });

    testWidgets('renders redesigned login fields and secondary Google action', (
      tester,
    ) async {
      var registerPressed = false;
      await _pumpLoginPage(
        tester,
        onRegisterPressed: () => registerPressed = true,
      );

      expect(find.byKey(const Key('login-background')), findsOneWidget);
      final googleLogo = tester.widget<SvgPicture>(find.byType(SvgPicture));
      expect(
        (googleLogo.bytesLoader as SvgAssetLoader).assetName,
        'assets/svg/ic_google.svg',
      );
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.byKey(const Key('loginEmailField')), findsOneWidget);
      expect(find.byKey(const Key('loginPasswordField')), findsOneWidget);
      expect(find.text('Continue your English learning path.'), findsWidgets);
      expect(find.text('Or login with'), findsNothing);

      await tester.ensureVisible(find.text('Create an account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create an account'));
      expect(registerPressed, isTrue);
    });

    testWidgets('shows empty fields without demo credential guidance', (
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
      expect(find.byKey(const Key('loginDemoCredentialHint')), findsNothing);
      expect(find.byKey(const Key('useDemoCredentialsButton')), findsNothing);
      expect(find.text('Forgot password?'), findsNothing);
    });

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
      expect(fixture.remoteDataSource.loginCount, 0);
      expect(fixture.storage.writeCount, 0);
      expect(fixture.sessionBloc.state, isNot(isA<SessionAuthenticated>()));
    });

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
        _validEmail,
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
        _validPassword,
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
          _validEmail,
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
        expect(find.byKey(const Key('loginErrorNotice')), findsOneWidget);
        expect(find.textContaining('Invalid credentials'), findsNothing);

        await tester.enterText(
          find.byKey(const Key('loginPasswordField')),
          _validPassword,
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Login failed. Check your credentials and try again.'),
          findsNothing,
        );
        expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
      },
    );

    testWidgets('rapid duplicate login failures do not stack notices', (
      tester,
    ) async {
      final fixture = await _pumpLoginPage(tester);

      await tester.enterText(
        find.byKey(const Key('loginEmailField')),
        _validEmail,
      );
      await tester.enterText(
        find.byKey(const Key('loginPasswordField')),
        'Wrong123',
      );
      await tester.tap(find.byKey(const Key('loginSubmitButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('loginSubmitButton')));
      await tester.pumpAndSettle();

      expect(fixture.remoteDataSource.loginCount, 2);
      expect(find.byKey(const Key('loginErrorNotice')), findsOneWidget);
      expect(
        find.text('Login failed. Check your credentials and try again.'),
        findsOneWidget,
      );
      AppNotification.removeCurrent();
      await tester.pump();
    });

    testWidgets('loading prevents duplicate submit and credential editing', (
      tester,
    ) async {
      final repository = _PendingLoginRepository();
      await _pumpLoginPage(tester, repository: repository);

      await tester.enterText(
        find.byKey(const Key('loginEmailField')),
        _validEmail,
      );
      await tester.enterText(
        find.byKey(const Key('loginPasswordField')),
        _validPassword,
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

      await tester.tap(
        find.byKey(const Key('loginSubmitButton')),
        warnIfMissed: false,
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(repository.loginCount, 1);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('loginEmailField')))
            .controller
            ?.text,
        _validEmail,
      );

      repository.completeSuccess();
      await tester.pumpAndSettle();
    });

    testWidgets('valid credentials authenticate through LoginBloc', (
      tester,
    ) async {
      final fixture = await _pumpLoginPage(tester);

      await tester.enterText(
        find.byKey(const Key('loginEmailField')),
        _validEmail,
      );
      await tester.enterText(
        find.byKey(const Key('loginPasswordField')),
        _validPassword,
      );
      await tester.ensureVisible(find.byKey(const Key('loginSubmitButton')));
      await tester.tap(find.byKey(const Key('loginSubmitButton')));
      await tester.pumpAndSettle();

      expect(fixture.remoteDataSource.loginCount, 1);
      expect(fixture.storage.writeCount, 1);
      expect(fixture.sessionBloc.state, isA<SessionAuthenticated>());
      expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
      final state = fixture.sessionBloc.state as SessionAuthenticated;
      expect(state.user.email, _validEmail);
    });

    testWidgets('password done dismisses without submitting credentials', (
      tester,
    ) async {
      final fixture = await _pumpLoginPage(tester);

      await tester.enterText(
        find.byKey(const Key('loginEmailField')),
        _validEmail,
      );
      await tester.enterText(
        find.byKey(const Key('loginPasswordField')),
        _validPassword,
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(fixture.remoteDataSource.loginCount, 0);
      expect(fixture.storage.writeCount, 0);
      expect(fixture.sessionBloc.state, isNot(isA<SessionAuthenticated>()));
      expect(tester.testTextInput.isVisible, isFalse);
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
  ValueChanged<String>? onForgotPasswordPressed,
  TextScaler? textScaler,
  EdgeInsets viewInsets = EdgeInsets.zero,
  AuthenticationRepository? repository,
  Size? viewSize,
  OAuthBrowser? oauthBrowser,
  bool dark = false,
  GlobalKey? captureKey,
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
  final remoteDataSource = _LoginRemoteDataSource();
  final authRepository =
      repository ??
      AuthenticationRepositoryImpl(
        remoteDataSource: remoteDataSource,
        tokenManager: TokenManager(storage),
      );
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
  if (locale != null) {
    await localeCubit.setLocale(locale);
  }
  final themeCubit = ThemeCubit(ThemeModeStorage(preferences));
  final loginBloc = LoginBloc(
    login: LoginUseCase(authRepository),
    oauthBrowser: oauthBrowser,
    exchangeOAuthCode: ExchangeOAuthCodeUseCase(authRepository),
  );
  AppNotification.removeCurrent();

  await tester.pumpWidget(
    RepaintBoundary(
      key: captureKey,
      child: WidgetTestApp(
        sessionBloc: sessionBloc,
        themeCubit: themeCubit,
        localeCubit: localeCubit,
        scaffoldMessengerKey: AppNotification.scaffoldMessengerKey,
        child: MediaQuery(
          data: MediaQueryData(
            textScaler: textScaler ?? TextScaler.noScaling,
            viewInsets: viewInsets,
          ),
          child: Theme(
            data: navigationCaptureTheme(
              dark ? AppTheme.dark() : AppTheme.light(),
            ),
            child: AuthenticationFlow(
              loginBloc: loginBloc,
              sessionBloc: sessionBloc,
              oauthBrowser: oauthBrowser,
              child: LoginPage(
                loginBloc: loginBloc,
                onRegisterPressed: onRegisterPressed,
                onForgotPasswordPressed: onForgotPasswordPressed,
              ),
            ),
          ),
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
    remoteDataSource: remoteDataSource,
  );
}

final class _LoginPageFixture {
  const _LoginPageFixture({
    required this.sessionBloc,
    required this.loginBloc,
    required this.storage,
    required this.remoteDataSource,
  });

  final SessionBloc sessionBloc;
  final LoginBloc loginBloc;
  final FakeTokenStorage storage;
  final _LoginRemoteDataSource remoteDataSource;
}

final class _LoginRemoteDataSource implements AuthenticationRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected OTP fixture call');
  @override
  Future<void> forgotPassword(String email) => throw UnimplementedError();

  @override
  Future<void> deleteAccount(String refreshToken) => throw UnimplementedError();

  @override
  Future<AuthSessionDto> exchangeOAuthCode(String code) =>
      throw UnimplementedError('OAuth is not configured in this fixture.');
  int loginCount = 0;

  @override
  Future<AuthSessionDto> login(LoginRequestDto request) async {
    loginCount += 1;
    if (request.email.trim().toLowerCase() != _validEmail ||
        request.password != _validPassword) {
      throw StateError('Invalid credentials');
    }
    return const AuthSessionDto(
      user: UserDto(id: '42', fullName: 'Test Learner', email: _validEmail),
      tokenPair: TokenPairDto(
        accessToken: 'access-token',
        refreshToken: 'refresh-token',
      ),
    );
  }

  @override
  Future<RegisterOtpResponseDto> register(RegisterRequestDto request) {
    throw UnimplementedError('register is not used by LoginPage tests.');
  }

  @override
  Future<UserResponseDto> me() {
    throw UnimplementedError('me is not used by LoginPage tests.');
  }

  @override
  Future<void> logout(String refreshToken, {String? accessToken}) async {}

  @override
  Future<TokenPairDto> changePassword(ChangePasswordRequestDto request) {
    throw UnimplementedError('changePassword is not used by LoginPage tests.');
  }
}

final class _PendingLoginRepository implements AuthenticationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('Unexpected OTP fixture call');
  @override
  Future<Result<void>> forgotPassword(String email) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> deleteAccount() => throw UnimplementedError();

  @override
  Future<Result<AuthSession>> exchangeOAuthCode(String code) =>
      throw UnimplementedError('OAuth is not configured in this fixture.');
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
          user: AuthenticatedUser(
            id: '42',
            fullName: 'Test Learner',
            email: _validEmail,
          ),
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
}
