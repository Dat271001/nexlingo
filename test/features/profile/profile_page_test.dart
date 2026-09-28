import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:nexlingo/features/profile/presentation/profile_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_notice.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/router/navigation_capture.dart';
import '../../helpers/fakes/fake_app_preferences.dart';
import '../../helpers/fakes/fake_authentication_repository.dart';
import '../../helpers/fakes/fake_onboarding_repository.dart';

const _user = AuthenticatedUser(
  id: 'profile-fixture',
  fullName: 'Minh Anh',
  email: 'minhanh@example.test',
);
const _longUser = AuthenticatedUser(
  id: 'profile-fixture',
  fullName: 'Nguyen Thi Minh Anh Phuong',
  email: 'a.long.account.name.for.layout.checks@example.test',
);

void main() {
  setUpAll(loadNavigationCaptureFonts);

  for (final width in [320.0, 360.0, 390.0, 430.0, 768.0]) {
    for (final scale in [1.0, 1.6]) {
      for (final locale in ['en', 'vi']) {
        testWidgets('Profile $width/$scale/$locale fits and scrolls', (
          tester,
        ) async {
          final boundary = GlobalKey();
          await _pump(
            tester,
            width: width,
            scale: scale,
            locale: Locale(locale),
            boundary: boundary,
            dark: width == 430 && scale == 1 && locale == 'vi',
          );
          expect(find.byType(NexLingoNavigationRow), findsNWidgets(3));
          expect(find.text(_user.fullName), findsOneWidget);
          _expectTextFits(tester);
          await captureNavigation(
            tester,
            boundary,
            'profile-$width-$scale-$locale',
          );
          await tester.ensureVisible(find.byKey(const Key('profileLogout')));
          await tester.pumpAndSettle();
          if (width == 320 && scale == 1.6 && locale == 'vi') {
            await captureNavigation(
              tester,
              boundary,
              'profile-320-large-bottom',
            );
          }
          expect(
            find.byKey(const Key('profileLogout')).hitTestable(),
            findsOneWidget,
          );
          expect(
            tester.getSize(find.byKey(const Key('profileLogout'))).height,
            greaterThanOrEqualTo(52),
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  for (final dark in [false, true]) {
    testWidgets(
      'long identity and sheet remain readable at 320/1.6 dark=$dark',
      (tester) async {
        final boundary = GlobalKey();
        await _pump(
          tester,
          width: 320,
          scale: 1.6,
          locale: const Locale('vi'),
          user: _longUser,
          dark: dark,
          boundary: boundary,
        );
        _expectTextFits(tester);
        await captureNavigation(tester, boundary, 'profile-long-320-1.6-$dark');
        await _tap(tester, 'profileIdentityDetails');
        expect(
          find.byKey(const Key('profileInformationSheet')),
          findsOneWidget,
        );
        _expectTextFits(tester);
        await tester.ensureVisible(
          find.descendant(
            of: find.byKey(const Key('profileInformationSheet')),
            matching: find.text(_longUser.email),
          ),
        );
        await tester.pumpAndSettle();
        await captureNavigation(
          tester,
          boundary,
          'profile-sheet-320-1.6-$dark',
        );
        await _tap(tester, 'profileInformationClose');
        expect(find.byKey(const Key('profileInformationSheet')), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'both information entries open the same read-only live session fields',
    (tester) async {
      final (session, auth) = await _pump(tester);
      final page = tester.element(find.byType(ProfilePage));
      for (final key in [
        'profileIdentityDetails',
        'profilePersonalInformation',
      ]) {
        await _tap(tester, key);
        final sheet = find.byKey(const Key('profileInformationSheet'));
        expect(sheet, findsOneWidget);
        expect(
          find.descendant(of: sheet, matching: find.text(_user.email)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: sheet, matching: find.text(_user.fullName)),
          findsOneWidget,
        );
        expect(find.byType(TextField), findsNothing);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(sheet, findsNothing);
        expect(tester.element(find.byType(ProfilePage)), same(page));
      }
      await _tap(tester, 'profileIdentityDetails');
      session.add(const SessionUserUpdated(_longUser));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('profileInformationSheet')),
          matching: find.text(_longUser.fullName),
        ),
        findsOneWidget,
      );
      expect(auth.changePasswordCallCount, 0);
      expect(auth.logoutCallCount, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'logout cancellation preserves account; confirmation uses existing action once',
    (tester) async {
      final (_, auth) = await _pump(tester);
      await _tap(tester, 'profileLogout');
      expect(find.byKey(const Key('logoutConfirmationDialog')), findsOneWidget);
      await _tap(tester, 'logoutCancelButton');
      expect(auth.logoutCallCount, 0);
      expect(find.text(_user.fullName), findsOneWidget);
      await _tap(tester, 'profileLogout');
      await _tap(tester, 'logoutConfirmButton');
      expect(auth.logoutCallCount, 1);
      expect(find.byKey(const Key('logoutConfirmationDialog')), findsNothing);
    },
  );

  testWidgets(
    'missing identity does not invent name, employer, or account metadata',
    (tester) async {
      await _pump(
        tester,
        user: const AuthenticatedUser(
          id: 'profile-fixture',
          fullName: '',
          email: '',
        ),
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('profileDisplayName'))).data,
        'Profile',
      );
      await _tap(tester, 'profileIdentityDetails');
      expect(find.text('Not provided'), findsNWidgets(2));
      expect(find.text('profile-fixture'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'refresh failure retains account and navigation; retry recovers with session update',
    (tester) async {
      final repo = _Repository()..fail = true;
      final (session, _) = await _pump(tester, repository: repo);
      expect(repo.forces, [false]);
      expect(find.byType(NexLingoNotice), findsOneWidget);
      expect(find.text('private backend failure'), findsNothing);
      expect(find.text(_user.fullName), findsOneWidget);
      expect(find.byType(NexLingoNavigationRow), findsNWidgets(3));
      repo.fail = false;
      await tester.tap(
        find.descendant(
          of: find.byType(NexLingoNotice),
          matching: find.byType(TextButton),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.forces, [false, true]);
      expect(find.byType(NexLingoNotice), findsNothing);
      expect(find.text(_longUser.fullName), findsOneWidget);
      expect((session.state as SessionAuthenticated).user, _longUser);
    },
  );
}

void _expectTextFits(WidgetTester tester) {
  for (final element in find.byType(RichText).evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    expect(
      paragraph.didExceedMaxLines,
      isFalse,
      reason: paragraph.text.toPlainText(),
    );
    final painter = TextPainter(
      text: paragraph.text,
      textDirection: paragraph.textDirection,
      textScaler: paragraph.textScaler,
    )..layout(maxWidth: paragraph.size.width);
    for (final line in painter.computeLineMetrics()) {
      expect(
        line.width,
        lessThanOrEqualTo(paragraph.size.width + .1),
        reason: paragraph.text.toPlainText(),
      );
    }
    painter.dispose();
  }
  expect(tester.takeException(), isNull);
}

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<(SessionBloc, FakeAuthenticationRepository)> _pump(
  WidgetTester tester, {
  double width = 390,
  double scale = 1,
  Locale locale = const Locale('en'),
  bool dark = false,
  AuthenticatedUser user = _user,
  ProfileRepository? repository,
  GlobalKey? boundary,
}) async {
  tester.view.physicalSize = Size(width, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({});
  final cache = SharedPreferencesAccountSetupCache(
    await SharedPreferences.getInstance(),
  );
  await cache.write(
    AccountSetupCache.accountKeyFor(user)!,
    AccountSetupSnapshot(
      backendOnboardingCompleted: true,
      placementCompleted: true,
      goalCompleted: true,
      settingsCompleted: true,
      completionAcknowledged: true,
      cachedAt: DateTime.now().toUtc(),
    ),
  );
  final auth = FakeAuthenticationRepository(
    logoutResult: const Result.success(null),
  );
  final expiration = SessionExpirationNotifier();
  final session = SessionBloc(
    appPreferences: FakeAppPreferences(),
    restoreSession: RestoreSessionUseCase(auth),
    logout: LogoutUseCase(auth),
    accountSetupResolver: AccountSetupResolver(
      repository: FakeOnboardingRepository(),
      cache: cache,
    ),
    accountSetupCache: cache,
    sessionExpirationNotifier: expiration,
  );
  addTearDown(() async {
    await session.close();
    await expiration.dispose();
  });
  final ready = session.stream.firstWhere(
    (state) => state is SessionAuthenticated,
  );
  session.add(SessionAuthenticatedDetected(user));
  await ready;
  await tester.pumpWidget(
    BlocProvider.value(
      value: session,
      child: MaterialApp(
        theme: navigationCaptureTheme(
          dark ? AppTheme.dark() : AppTheme.light(),
        ),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => RepaintBoundary(
          key: boundary,
          child: MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
        ),
        home: ProfilePage(repository: repository),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (session, auth);
}

class _Repository implements ProfileRepository {
  bool fail = false;
  final forces = <bool>[];
  @override
  Stream<Result<AuthenticatedUser>> read({bool force = false}) {
    forces.add(force);
    return Stream.value(
      fail
          ? const Result.failure(
              AppFailure(
                code: AppErrorCode.timeout,
                message: 'private backend failure',
              ),
            )
          : const Result.success(_longUser),
    );
  }
}
