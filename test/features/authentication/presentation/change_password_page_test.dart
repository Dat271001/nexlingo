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
import 'package:nexlingo/features/authentication/domain/entities/auth_session.dart';
import 'package:nexlingo/features/authentication/domain/entities/otp_challenge.dart';
import 'package:nexlingo/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/change_password_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/change_password/change_password_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/pages/change_password_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fakes/fake_app_preferences.dart';
import '../../../helpers/fakes/fake_authentication_repository.dart';
import '../../../helpers/fakes/fake_onboarding_repository.dart';
import '../../../helpers/widget_test_app.dart';

void main() {
  group('ChangePasswordPage', () {
    testWidgets('renders localized password fields and action', (tester) async {
      await _pumpChangePasswordPage(tester);

      expect(find.text('Change password'), findsWidgets);
      expect(
        find.text('Update your password for this account.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('changePasswordCurrentPasswordField')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('changePasswordNewPasswordField')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('changePasswordConfirmPasswordField')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('changePasswordSubmitButton')),
        findsOneWidget,
      );
    });

    testWidgets('local validation blocks repository calls', (tester) async {
      final fixture = await _pumpChangePasswordPage(tester);

      await tester.ensureVisible(
        find.byKey(const Key('changePasswordSubmitButton')),
      );
      await tester.tap(find.byKey(const Key('changePasswordSubmitButton')));
      await tester.pumpAndSettle();

      expect(find.text('This field is required.'), findsOneWidget);
      expect(find.text('Password is required.'), findsOneWidget);
      expect(fixture.changePasswordCallCount, 0);
      expect(
        find.text(
          'Could not update your password. Check your details and try again.',
        ),
        findsNothing,
      );

      await tester.enterText(
        find.byKey(const Key('changePasswordCurrentPasswordField')),
        'Current1!',
      );
      await tester.enterText(
        find.byKey(const Key('changePasswordNewPasswordField')),
        'short',
      );
      await tester.enterText(
        find.byKey(const Key('changePasswordConfirmPasswordField')),
        'short',
      );
      await tester.tap(find.byKey(const Key('changePasswordSubmitButton')));
      await tester.pumpAndSettle();

      expect(
        find.text('Use at least 8 characters with letters and numbers.'),
        findsOneWidget,
      );
      expect(fixture.changePasswordCallCount, 0);

      await tester.enterText(
        find.byKey(const Key('changePasswordNewPasswordField')),
        'Password1!',
      );
      await tester.enterText(
        find.byKey(const Key('changePasswordConfirmPasswordField')),
        'Password2!',
      );
      await tester.tap(find.byKey(const Key('changePasswordSubmitButton')));
      await tester.pumpAndSettle();

      expect(find.text('Passwords do not match.'), findsOneWidget);
      expect(fixture.changePasswordCallCount, 0);
    });

    testWidgets('validation stays quiet until first submit then updates live', (
      tester,
    ) async {
      await _pumpChangePasswordPage(tester);

      await tester.enterText(
        find.byKey(const Key('changePasswordNewPasswordField')),
        'short',
      );
      await tester.pump();
      expect(
        find.text('Use at least 8 characters with letters and numbers.'),
        findsNothing,
      );

      await tester.tap(find.byKey(const Key('changePasswordSubmitButton')));
      await tester.pumpAndSettle();
      expect(find.text('This field is required.'), findsOneWidget);
      expect(
        find.text('Use at least 8 characters with letters and numbers.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('changePasswordCurrentPasswordField')),
        'Current1!',
      );
      await tester.enterText(
        find.byKey(const Key('changePasswordNewPasswordField')),
        'Password1!',
      );
      await tester.enterText(
        find.byKey(const Key('changePasswordConfirmPasswordField')),
        'Password2!',
      );
      await tester.pump();

      expect(find.text('This field is required.'), findsNothing);
      expect(
        find.text('Use at least 8 characters with letters and numbers.'),
        findsNothing,
      );
      expect(find.text('Passwords do not match.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('changePasswordConfirmPasswordField')),
        'Password1!',
      );
      await tester.pump();

      expect(find.text('Passwords do not match.'), findsNothing);
    });

    testWidgets('valid submit calls ChangePasswordUseCase once', (
      tester,
    ) async {
      final repository = _PendingChangePasswordRepository();
      await _pumpChangePasswordPage(tester, repository: repository);

      await _enterValidPasswordChange(tester);
      await tester.tap(find.byKey(const Key('changePasswordSubmitButton')));
      await tester.pump();

      expect(repository.changePasswordCallCount, 1);
      expect(repository.lastOldPassword, 'Current1!');
      expect(repository.lastNewPassword, 'Password1!');
      expect(repository.lastConfirmPassword, 'Password1!');

      repository.completeSuccess();
      await tester.pumpAndSettle();
    });

    testWidgets('keyboard done uses the same validated submit path', (
      tester,
    ) async {
      final repository = _PendingChangePasswordRepository();
      await _pumpChangePasswordPage(tester, repository: repository);

      await _enterValidPasswordChange(tester);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(repository.changePasswordCallCount, 1);

      repository.completeSuccess();
      await tester.pumpAndSettle();
    });

    testWidgets(
      'loading prevents duplicate submission and credential editing',
      (tester) async {
        final repository = _PendingChangePasswordRepository();
        await _pumpChangePasswordPage(tester, repository: repository);

        await _enterValidPasswordChange(tester);
        await tester.tap(find.byKey(const Key('changePasswordSubmitButton')));
        await tester.pump();

        expect(repository.changePasswordCallCount, 1);
        expect(find.byKey(const ValueKey<String>('loading')), findsOneWidget);
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const Key('changePasswordSubmitButton')),
              )
              .onPressed,
          isNull,
        );
        expect(
          tester
              .widget<TextField>(
                find.byKey(const Key('changePasswordCurrentPasswordField')),
              )
              .enabled,
          isFalse,
        );
        expect(
          tester
              .widget<TextField>(
                find.byKey(const Key('changePasswordNewPasswordField')),
              )
              .enabled,
          isFalse,
        );
        expect(
          tester
              .widget<TextField>(
                find.byKey(const Key('changePasswordConfirmPasswordField')),
              )
              .enabled,
          isFalse,
        );

        await tester.tap(
          find.byKey(const Key('changePasswordSubmitButton')),
          warnIfMissed: false,
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();

        expect(repository.changePasswordCallCount, 1);

        repository.completeSuccess();
        await tester.pumpAndSettle();
      },
    );

    testWidgets('authentication failure is generic and clears on edit', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await _pumpChangePasswordPage(
          tester,
          repository: FakeAuthenticationRepository(
            changePasswordResult: const Result<void>.failure(
              AppFailure(
                code: AppErrorCode.unauthorized,
                message: 'Old password is incorrect',
              ),
            ),
          ),
        );

        await _enterValidPasswordChange(tester);
        await tester.tap(find.byKey(const Key('changePasswordSubmitButton')));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Could not update your password. Check your details and try again.',
          ),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(
            'Could not update your password. Check your details and try again.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Old password is incorrect'), findsNothing);

        await tester.enterText(
          find.byKey(const Key('changePasswordCurrentPasswordField')),
          'Changed1!',
        );
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Could not update your password. Check your details and try again.',
          ),
          findsNothing,
        );
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('does not overflow on narrow and large-text rendered states', (
      tester,
    ) async {
      final errors = <FlutterErrorDetails>[];
      final previousOnError = FlutterError.onError;
      FlutterError.onError = errors.add;
      try {
        await _pumpChangePasswordPage(
          tester,
          viewSize: const Size(320, 568),
          textScaler: const TextScaler.linear(1.6),
        );

        await _dragListUntilVisible(
          tester,
          find.byKey(const Key('changePasswordSubmitButton')),
        );
        await tester.tap(find.byKey(const Key('changePasswordSubmitButton')));
        await tester.pumpAndSettle();
        await _dragListUntilVisible(
          tester,
          find.byKey(const Key('changePasswordSubmitButton')),
        );
      } finally {
        FlutterError.onError = previousOnError;
      }
      expect(errors, isEmpty);
    });

    testWidgets('does not overflow on tablet-width rendered state', (
      tester,
    ) async {
      final errors = <FlutterErrorDetails>[];
      final previousOnError = FlutterError.onError;
      FlutterError.onError = errors.add;
      try {
        await _pumpChangePasswordPage(tester, viewSize: const Size(1024, 768));

        await tester.ensureVisible(
          find.byKey(const Key('changePasswordSubmitButton')),
        );
      } finally {
        FlutterError.onError = previousOnError;
      }

      expect(errors, isEmpty);
    });
  });
}

Future<void> _enterValidPasswordChange(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const Key('changePasswordCurrentPasswordField')),
    'Current1!',
  );
  await tester.enterText(
    find.byKey(const Key('changePasswordNewPasswordField')),
    'Password1!',
  );
  await tester.enterText(
    find.byKey(const Key('changePasswordConfirmPasswordField')),
    'Password1!',
  );
}

Future<void> _dragListUntilVisible(WidgetTester tester, Finder finder) async {
  for (var attempt = 0; attempt < 12 && finder.evaluate().isEmpty; attempt++) {
    await tester.drag(find.byType(ListView), const Offset(0, -120));
    await tester.pump();
  }
  expect(finder, findsOneWidget);
  await tester.ensureVisible(finder);
}

Future<_ChangePasswordPageFixture> _pumpChangePasswordPage(
  WidgetTester tester, {
  AuthenticationRepository? repository,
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
  final fakeRepository = repository == null
      ? FakeAuthenticationRepository()
      : null;
  final authRepository = repository ?? fakeRepository!;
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
  final changePasswordBloc = ChangePasswordBloc(
    changePassword: ChangePasswordUseCase(authRepository),
  );

  await tester.pumpWidget(
    WidgetTestApp(
      sessionBloc: sessionBloc,
      themeCubit: themeCubit,
      localeCubit: localeCubit,
      child: MediaQuery(
        data: MediaQueryData(textScaler: textScaler ?? TextScaler.noScaling),
        child: ChangePasswordPage(changePasswordBloc: changePasswordBloc),
      ),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(() {
    unawaited(changePasswordBloc.close());
  });
  addTearDown(sessionBloc.close);
  addTearDown(localeCubit.close);
  addTearDown(themeCubit.close);
  return _ChangePasswordPageFixture(repository: fakeRepository);
}

final class _ChangePasswordPageFixture {
  const _ChangePasswordPageFixture({required this.repository});

  final FakeAuthenticationRepository? repository;

  int get changePasswordCallCount =>
      repository?.changePasswordCallCount ??
      (throw StateError('This fixture does not own the repository fake.'));
}

final class _PendingChangePasswordRepository
    implements AuthenticationRepository {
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
  final Completer<Result<void>> _changePasswordCompleter =
      Completer<Result<void>>();
  int changePasswordCallCount = 0;
  String? lastOldPassword;
  String? lastNewPassword;
  String? lastConfirmPassword;

  @override
  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    changePasswordCallCount += 1;
    lastOldPassword = oldPassword;
    lastNewPassword = newPassword;
    lastConfirmPassword = confirmPassword;
    return _changePasswordCompleter.future;
  }

  void completeSuccess() {
    _changePasswordCompleter.complete(const Result<void>.success(null));
  }

  @override
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) {
    throw UnimplementedError('login is not used by ChangePasswordPage tests.');
  }

  @override
  Future<Result<OtpChallenge>> register({
    required String fullName,
    required String email,
    required String password,
  }) {
    throw UnimplementedError(
      'register is not used by ChangePasswordPage tests.',
    );
  }

  @override
  Future<Result<AuthSession?>> restoreSession() {
    throw UnimplementedError(
      'restoreSession is not used by ChangePasswordPage tests.',
    );
  }

  @override
  Future<Result<void>> logout() async => const Result<void>.success(null);
}
