import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/account_setup/account_setup_cache.dart';
import 'package:nexlingo/app/account_setup/account_setup_resolver.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/navigation/app_external_links.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:nexlingo/features/profile/presentation/personal_information_page.dart';
import 'package:nexlingo/features/profile/presentation/profile_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_host.dart';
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
  tearDown(AppNotification.removeCurrent);
  testWidgets(
    'logout confirmation stays busy during bounded notification cleanup',
    (tester) async {
      final cleanup = Completer<void>();
      final (_, auth) = await _pump(tester, beforeLogout: () => cleanup.future);
      await _tap(tester, 'profileLogout');
      final confirm = find.byKey(const Key('logoutConfirmButton'));
      await tester.tap(confirm);
      await tester.pump();
      await tester.pump();
      expect(auth.logoutCallCount, 0);
      expect(find.byKey(const Key('logoutConfirmationDialog')), findsOneWidget);
      expect(
        find.descendant(
          of: confirm,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(tester.widget<ButtonStyleButton>(confirm).onPressed, isNull);
      cleanup.complete();
      await tester.pumpAndSettle();
      expect(auth.logoutCallCount, 1);
      expect(find.byKey(const Key('logoutConfirmationDialog')), findsNothing);
    },
  );

  testWidgets('Profile press and hold leaves rows visually unchanged', (
    tester,
  ) async {
    final boundary = GlobalKey();
    await _pump(tester, boundary: boundary);
    final row = find.byKey(const Key('profilePersonalInformation'));
    final theme = Theme.of(tester.element(row));
    expect(theme.splashFactory, NoSplash.splashFactory);
    expect(theme.highlightColor, Colors.transparent);
    expect(find.byKey(const Key('profileIdentityDetails')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('profileIdentity')),
        matching: find.byType(IconButton),
      ),
      findsNothing,
    );

    Future<List<int>?> pixels() => tester.runAsync(() async {
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await render.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return data!.buffer.asUint8List().toList();
    });

    final before = await pixels();
    final gesture = await tester.startGesture(tester.getCenter(row));
    await tester.pump(const Duration(milliseconds: 700));
    expect(await pixels(), before);
    await captureNavigation(tester, boundary, 'profile-held-row');
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profileInformationPage')), findsNothing);
  });

  testWidgets('Other links open the supplied public URLs without auth changes', (
    tester,
  ) async {
    final opened = <Uri>[];
    final (session, auth) = await _pump(
      tester,
      openExternalLink: (uri) async {
        opened.add(uri);
        return true;
      },
    );
    for (final key in ['profileTerms', 'profilePrivacy', 'profileSupport']) {
      await _tap(tester, key);
    }
    const base =
        'https://english-app-backend-fvhdetejdng4aceg.japaneast-01.azurewebsites.net/legal';
    expect(opened.map((uri) => uri.toString()), [
      '$base/terms-of-service.html',
      '$base/privacy-policy.html',
      '$base/support.html',
    ]);
    expect(session.state, isA<SessionAuthenticated>());
    expect(auth.logoutCallCount, 0);
    expect(auth.deleteAccountCallCount, 0);
    expect(AppNotification.listenable.value, isNull);
  });

  for (final throws in [false, true]) {
    testWidgets('link failure notifies and permits retry, throws=$throws', (
      tester,
    ) async {
      var calls = 0;
      await _pump(
        tester,
        openExternalLink: (_) async {
          calls++;
          if (calls > 1) return true;
          if (throws) throw StateError('browser unavailable');
          return false;
        },
      );
      await _tap(tester, 'profileTerms');
      expect(
        AppNotification.listenable.value?.message,
        'Could not open the page. Please try again.',
      );
      AppNotification.removeCurrent();
      await _tap(tester, 'profileTerms');
      expect(calls, 2);
      expect(AppNotification.listenable.value, isNull);
    });
  }

  testWidgets('pending browser launch ignores duplicate taps and disposal', (
    tester,
  ) async {
    final pending = Completer<bool>();
    var calls = 0;
    await _pump(
      tester,
      openExternalLink: (_) {
        calls++;
        return pending.future;
      },
    );
    await tester.ensureVisible(find.byKey(const Key('profileTerms')));
    await tester.pumpAndSettle();
    final action = tester
        .widget<NexLingoNavigationRow>(find.byKey(const Key('profileTerms')))
        .onTap!;
    action();
    action();
    await tester.pump();
    expect(calls, 1);
    for (final key in ['profileTerms', 'profilePrivacy', 'profileSupport']) {
      expect(
        tester.widget<NexLingoNavigationRow>(find.byKey(Key(key))).onTap,
        isNull,
      );
    }
    await tester.pumpWidget(const SizedBox.shrink());
    pending.complete(false);
    await tester.pumpAndSettle();
    expect(AppNotification.listenable.value, isNull);
    expect(tester.takeException(), isNull);
  });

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
          expect(find.byType(NexLingoNavigationRow), findsNWidgets(8));
          expect(
            find.descendant(
              of: find.byType(AppBar),
              matching: find.text(locale == 'vi' ? 'Hồ sơ' : 'Profile'),
            ),
            findsOneWidget,
          );
          expect(find.text(locale == 'vi' ? 'Khác' : 'Other'), findsOneWidget);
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
            greaterThanOrEqualTo(48),
          );
          expect(tester.takeException(), isNull);
          await tester.ensureVisible(
            find.byKey(const Key('profileDeleteAccount')),
          );
          await tester.pumpAndSettle();
          expect(
            find.byKey(const Key('profileDeleteAccount')).hitTestable(),
            findsOneWidget,
          );
          _expectTextFits(tester);
          if (locale == 'vi' &&
              (width == 390 && scale == 1 || width == 320 && scale == 1.6)) {
            await captureNavigation(
              tester,
              boundary,
              'profile-delete-$width-$scale',
            );
          }
        });
      }
    }
  }

  for (final dark in [false, true]) {
    testWidgets('Personal information compact account layout dark=$dark', (
      tester,
    ) async {
      final boundary = GlobalKey();
      await _pump(
        tester,
        locale: const Locale('vi'),
        dark: dark,
        boundary: boundary,
      );
      await _tap(tester, 'profilePersonalInformation');
      expect(find.byKey(const Key('profileInformationAvatar')), findsOneWidget);
      expect(find.byType(SelectableText), findsNWidgets(2));
      expect(find.text('Tài khoản'), findsOneWidget);
      _expectTextFits(tester);
      await captureNavigation(tester, boundary, 'personal-information-$dark');
    });
  }

  for (final dark in [false, true]) {
    testWidgets(
      'long identity and page remain readable at 320/1.6 dark=$dark',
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
        await _tap(tester, 'profilePersonalInformation');
        expect(find.byKey(const Key('profileInformationPage')), findsOneWidget);
        _expectTextFits(tester);
        await tester.ensureVisible(
          find.descendant(
            of: find.byKey(const Key('profileInformationPage')),
            matching: find.text(_longUser.email),
          ),
        );
        await tester.pumpAndSettle();
        await captureNavigation(
          tester,
          boundary,
          'profile-details-320-1.6-$dark',
        );
        await _tap(tester, 'profileInformationBack');
        expect(find.byKey(const Key('profileInformationPage')), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'information row opens read-only live session fields without identity button',
    (tester) async {
      final (session, auth) = await _pump(tester);
      final page = tester.element(find.byType(ProfilePage));
      expect(find.byKey(const Key('profileIdentityDetails')), findsNothing);
      await _tap(tester, 'profilePersonalInformation');
      final sheet = find.byKey(const Key('profileInformationPage'));
      expect(sheet, findsOneWidget);
      expect(
        find.descendant(of: sheet, matching: find.text(_user.email)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sheet, matching: find.text(_user.fullName)),
        findsNWidgets(2),
      );
      expect(find.byType(SelectableText), findsNWidgets(2));
      expect(find.byType(TextFormField), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(tester.element(find.byType(ProfilePage)), same(page));
      await _tap(tester, 'profilePersonalInformation');
      session.add(const SessionUserUpdated(_longUser));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('profileInformationPage')),
          matching: find.text(_longUser.fullName),
        ),
        findsNWidgets(2),
      );
      expect(auth.changePasswordCallCount, 0);
      expect(auth.logoutCallCount, 0);
      expect(tester.takeException(), isNull);
    },
  );

  for (final dark in [false, true]) {
    testWidgets('delete confirmation cancels and fits at 320/1.6 dark=$dark', (
      tester,
    ) async {
      final boundary = GlobalKey();
      final (session, auth) = await _pump(
        tester,
        width: 320,
        scale: 1.6,
        locale: const Locale('vi'),
        dark: dark,
        boundary: boundary,
      );
      await _tap(tester, 'profileDeleteAccount');
      expect(auth.deleteAccountCallCount, 0);
      _expectTextFits(tester);
      await captureNavigation(
        tester,
        boundary,
        'delete-account-confirm-320-$dark',
      );
      await _tap(tester, 'deleteAccountCancelButton');
      expect(session.state, isA<SessionAuthenticated>());
      expect(auth.deleteAccountCallCount, 0);
      await _tap(tester, 'profileDeleteAccount');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(auth.deleteAccountCallCount, 0);
    });
  }

  testWidgets(
    'delete loading locks actions, failure notifies, explicit retry succeeds',
    (tester) async {
      final boundary = GlobalKey();
      final (session, auth) = await _pump(tester, boundary: boundary);
      final pending = Completer<Result<void>>();
      auth.onDeleteAccount = () => pending.future;
      await _tap(tester, 'profileDeleteAccount');
      final confirm = find.byKey(const Key('deleteAccountConfirmButton'));
      final bounds = tester.getRect(confirm);
      await tester.tap(confirm);
      await tester.tap(confirm);
      await tester.pump();
      await tester.pump();
      expect(auth.deleteAccountCallCount, 1);
      expect(tester.getRect(confirm), bounds);
      expect(tester.widget<ButtonStyleButton>(confirm).onPressed, isNull);
      expect(
        find.descendant(
          of: confirm,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await tester.tapAt(const Offset(5, 5));
      await tester.pump(const Duration(milliseconds: 250));
      expect(confirm, findsOneWidget);
      await captureNavigation(tester, boundary, 'delete-account-pending');
      expect(
        tester
            .widget<NexLingoNavigationRow>(
              find.byKey(const Key('profileDeleteAccount')),
            )
            .onTap,
        isNull,
      );
      expect(
        tester
            .widget<NexLingoNavigationRow>(
              find.byKey(const Key('profileLogout')),
            )
            .onTap,
        isNull,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('profileDeleteAccount')),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      pending.complete(
        const Result.failure(
          AppFailure(
            code: AppErrorCode.timeout,
            message: 'private backend diagnostic',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(session.state, isA<SessionAuthenticated>());
      expect(
        AppNotification.listenable.value?.message,
        'Could not confirm your account deletion request. Please check your connection and try again.',
      );
      expect(find.text('private backend diagnostic'), findsNothing);
      AppNotification.removeCurrent();
      auth.onDeleteAccount = null;
      expect(tester.widget<ButtonStyleButton>(confirm).onPressed, isNotNull);
      await _tap(tester, 'deleteAccountConfirmButton');
      expect(auth.deleteAccountCallCount, 2);
      expect(auth.logoutCallCount, 0);
      expect(session.state, isA<SessionUnauthenticated>());
    },
  );

  testWidgets(
    'logout cancellation preserves account; confirmation uses existing action once',
    (tester) async {
      final boundary = GlobalKey();
      final (_, auth) = await _pump(tester, boundary: boundary);
      await _tap(tester, 'profileLogout');
      expect(find.byKey(const Key('logoutConfirmationDialog')), findsOneWidget);
      await _tap(tester, 'logoutCancelButton');
      expect(auth.logoutCallCount, 0);
      expect(find.text(_user.fullName), findsOneWidget);
      await _tap(tester, 'profileLogout');
      final confirm = find.byKey(const Key('logoutConfirmButton'));
      await tester.tap(confirm);
      await tester.tap(confirm);
      expect(auth.logoutCallCount, 0);
      await tester.pump();
      expect(
        find.descendant(
          of: confirm,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      await captureNavigation(tester, boundary, 'logout-confirm-pending');
      await tester.pumpAndSettle();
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
      await _tap(tester, 'profilePersonalInformation');
      expect(find.text('Not provided'), findsNWidgets(2));
      expect(find.text('profile-fixture'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'refresh failure retains account and navigation; retry recovers with session update',
    (tester) async {
      final repo = _Repository()..fail = true;
      final boundary = GlobalKey();
      final (session, _) = await _pump(
        tester,
        repository: repo,
        boundary: boundary,
      );
      expect(repo.forces, [false]);
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      expect(find.text('private backend failure'), findsNothing);
      expect(find.text(_user.fullName), findsOneWidget);
      expect(find.byType(NexLingoNavigationRow), findsNWidgets(8));
      await captureNavigation(tester, boundary, 'profile-error-banner');
      repo.fail = false;
      expect(
        find.byKey(const Key('appNotificationActionButton')),
        findsNothing,
      );
      await tester
          .state<RefreshIndicatorState>(find.byType(RefreshIndicator))
          .widget
          .onRefresh();
      await tester.pumpAndSettle();
      expect(repo.forces, [false, true]);
      expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
      expect(find.text(_longUser.fullName), findsOneWidget);
      expect((session.state as SessionAuthenticated).user, _longUser);
    },
  );

  testWidgets('profile error expires without moving account actions', (
    tester,
  ) async {
    final boundary = GlobalKey();
    await _pump(
      tester,
      repository: _Repository()..fail = true,
      boundary: boundary,
    );
    final actions = find.byType(NexLingoNavigationRow).first;
    final position = tester.getRect(actions);
    expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 4500));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
    expect(tester.getRect(actions), position);
    expect(find.text(_user.fullName), findsOneWidget);
    await captureNavigation(tester, boundary, 'profile-error-expired');
  });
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
  Future<bool> Function(Uri) openExternalLink = openAppExternalLink,
  GlobalKey? boundary,
  Future<void> Function()? beforeLogout,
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
    beforeLogout: beforeLogout,
    appPreferences: FakeAppPreferences(),
    restoreSession: RestoreSessionUseCase(auth),
    deleteAccount: DeleteAccountUseCase(auth),
    logout: LogoutUseCase(auth),
    accountSetupResolver: AccountSetupResolver(
      repository: FakeOnboardingRepository(),
      cache: cache,
    ),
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
  final router = GoRouter(
    initialLocation: AppRoutes.profile,
    routes: [
      GoRoute(
        path: AppRoutes.profile,
        builder: (_, _) => ProfilePage(
          repository: repository,
          openExternalLink: openExternalLink,
        ),
      ),
      GoRoute(
        path: AppRoutes.profileInformation,
        builder: (_, _) => const PersonalInformationPage(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    BlocProvider.value(
      value: session,
      child: MaterialApp.router(
        routerConfig: router,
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
            child: AppNotificationHost(child: child!),
          ),
        ),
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
