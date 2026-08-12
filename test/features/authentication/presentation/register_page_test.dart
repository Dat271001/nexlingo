import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/register/register_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/pages/register_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fakes/fake_onboarding_repository.dart';
import '../../../helpers/fakes/fake_token_storage.dart';
import '../../../helpers/widget_test_app.dart';

void main() {
  group('RegisterPage', () {
    testWidgets('renders redesigned register fields supported by API only', (
      tester,
    ) async {
      var loginPressed = false;
      await _pumpRegisterPage(
        tester,
        onLoginPressed: () => loginPressed = true,
      );

      expect(find.text('Start learning today'), findsOneWidget);
      expect(find.text('Create your account'), findsOneWidget);
      expect(find.text('Full name'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Confirm password'), findsOneWidget);
      expect(find.text('I agree to the terms'), findsOneWidget);
      expect(find.text('Or sign up with'), findsNothing);

      await tester.ensureVisible(find.text('Log in'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log in'));
      expect(loginPressed, isTrue);
    });

    testWidgets('shows validation errors for empty submit', (tester) async {
      final registerBloc = await _pumpRegisterPage(tester);
      final failureState = registerBloc.stream.firstWhere(
        (state) => state.status == RegisterStatus.failure,
      );

      await tester.ensureVisible(find.text('Create account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create account'));
      await tester.pump();
      await tester.runAsync(
        () => failureState.timeout(const Duration(seconds: 1)),
      );
      await tester.pump();

      expect(find.text('This field is required.'), findsOneWidget);
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(
        find.text('Use at least 8 characters with letters and numbers.'),
        findsOneWidget,
      );
    });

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
  });
}

Future<RegisterBloc> _pumpRegisterPage(
  WidgetTester tester, {
  VoidCallback? onLoginPressed,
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
  final themeCubit = ThemeCubit(ThemeModeStorage(preferences));
  final registerBloc = RegisterBloc(register: RegisterUseCase(repository));

  await tester.pumpWidget(
    WidgetTestApp(
      sessionBloc: sessionBloc,
      themeCubit: themeCubit,
      localeCubit: localeCubit,
      child: RegisterPage(
        registerBloc: registerBloc,
        onChallengeCreated: (_) {},
        onLoginPressed: onLoginPressed,
      ),
    ),
  );
  await tester.pump();
  addTearDown(sessionBloc.close);
  addTearDown(localeCubit.close);
  addTearDown(themeCubit.close);
  return registerBloc;
}
