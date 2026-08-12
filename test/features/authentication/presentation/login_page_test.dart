import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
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

    testWidgets('authenticates immediately without field validation', (
      tester,
    ) async {
      final sessionBloc = await _pumpLoginPage(tester);

      await tester.tap(find.byKey(const Key('loginSubmitButton')));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address.'), findsNothing);
      expect(
        find.text('Use at least 8 characters with letters and numbers.'),
        findsNothing,
      );
      expect(sessionBloc.state, isA<SessionAuthenticated>());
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

    testWidgets('keeps login button enabled during temporary auth bypass', (
      tester,
    ) async {
      await _pumpLoginPage(tester);

      await tester.enterText(
        find.byKey(const Key('loginEmailField')),
        'demo@nexlingo.app',
      );
      await tester.enterText(
        find.byKey(const Key('loginPasswordField')),
        'English1',
      );
      await tester.tap(find.byKey(const Key('loginSubmitButton')));
      await tester.pump();

      final button = tester.widget<FilledButton>(
        find.byKey(const Key('loginSubmitButton')),
      );
      expect(button.onPressed, isNotNull);
      await tester.pumpAndSettle();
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

Future<SessionBloc> _pumpLoginPage(
  WidgetTester tester, {
  Locale? locale,
  VoidCallback? onRegisterPressed,
  TextScaler? textScaler,
  EdgeInsets viewInsets = EdgeInsets.zero,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final preferences = await SharedPreferences.getInstance();
  final storage = FakeTokenStorage();
  final repository = AuthenticationRepositoryImpl.demo(storage);
  final sessionBloc = SessionBloc(
    restoreSession: RestoreSessionUseCase(repository),
    logout: LogoutUseCase(repository),
    onboardingRepository: FakeOnboardingRepository(),
    sessionExpirationNotifier: SessionExpirationNotifier(),
  );
  final localeCubit = LocaleCubit(LocaleStorage(preferences));
  if (locale != null) {
    await localeCubit.setLocale(locale);
  }
  final themeCubit = ThemeCubit(ThemeModeStorage(preferences));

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
          loginBloc: LoginBloc(login: LoginUseCase(repository)),
          onRegisterPressed: onRegisterPressed,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(sessionBloc.close);
  addTearDown(localeCubit.close);
  addTearDown(themeCubit.close);
  return sessionBloc;
}
