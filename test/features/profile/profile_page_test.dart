import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
import 'package:nexlingo/core/navigation/app_external_links.dart';
import 'package:nexlingo/core/preferences/ai_sharing_consent.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/learner_profile.dart';
import 'package:nexlingo/features/adaptive_learning/domain/entities/today_plan.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/delete_account_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/profile/domain/profile_avatar.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:nexlingo/features/profile/presentation/personal_information_page.dart';
import 'package:nexlingo/features/profile/presentation/profile_page.dart';
import 'package:nexlingo/features/progress/domain/learning_progress.dart';
import 'package:nexlingo/features/settings/presentation/settings_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_host.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/router/navigation_capture.dart';
import '../../helpers/fakes/fake_app_preferences.dart';
import '../../helpers/fakes/fake_authentication_repository.dart';
import '../../helpers/fakes/fake_onboarding_repository.dart';
import '../progress/progress_fixtures.dart';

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
  setUpAll(() => loadNavigationCaptureFonts(force: true));
  tearDown(AppNotification.removeCurrent);
  testWidgets(
    'iOS settings allow granting and withdrawing AI sharing consent',
    (tester) async {
      await _pump(tester, withConsent: true);
      await _tap(tester, 'profileSettings');
      await _tap(tester, 'settingsAiSharing');
      await _tap(tester, 'aiSharingAllow');
      expect(find.text('Allowed on this device'), findsOneWidget);
      await _tap(tester, 'settingsAiSharing');
      await _tap(tester, 'aiSharingDecline');
      expect(find.text('Not allowed on this device'), findsOneWidget);
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );
  testWidgets(
    'personal information waits for the whole profile before revealing fields',
    (tester) async {
      final repo = _EditableProfile()..loadPending = Completer();
      await _pump(tester, informationRepository: repo);
      await _tap(tester, 'profileSettings');
      await tester.tap(find.byKey(const Key('profilePersonalInformation')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.byKey(const Key('profileInformationLoading')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('profileInformationFrame')), findsNothing);
      expect(find.byKey(const Key('profileChooseAvatar')), findsNothing);
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('profileEditButton')))
            .onPressed,
        isNull,
      );
      repo.loadPending!.complete(const Result.success(_user));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('profileInformationLoading')), findsNothing);
      expect(find.byKey(const Key('profileInformationFrame')), findsOneWidget);
      expect(find.byKey(const Key('profileChooseAvatar')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('profileInformationFrame')),
          matching: find.byType(InputDecorator),
        ),
        findsNothing,
      );
      expect(find.text('Account information'), findsOneWidget);
      expect(find.text(_user.email), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  for (final dark in [false, true]) {
    testWidgets('personal edit save retry and responsive form dark=$dark', (
      tester,
    ) async {
      final repo = _EditableProfile();
      final boundary = GlobalKey();
      final (session, _) = await _pump(
        tester,
        informationRepository: repo,
        dark: dark,
        width: dark ? 320 : 390,
        scale: dark ? 1.6 : 1,
        locale: const Locale('vi'),
        boundary: boundary,
      );
      await _tap(tester, 'profilePersonalInformation');
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byKey(const Key('profileEditButton')),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('profileInformationFrame')), findsOneWidget);
      expect(find.byKey(const Key('profileChooseAvatar')), findsOneWidget);
      expect(find.text('Đổi ảnh đại diện'), findsNothing);
      await captureNavigation(tester, boundary, 'personal-view-$dark');
      await _tap(tester, 'profileEditButton');
      final name = find.byKey(const Key('profileNameInput'));
      final phone = find.byKey(const Key('profilePhoneInput'));
      final save = find.byKey(const Key('profileSaveButton'));
      final input = tester.widget<TextField>(
        find.descendant(of: name, matching: find.byType(TextField)),
      );
      expect(
        input.decoration!.fillColor,
        Theme.of(tester.element(name)).colorScheme.surface,
      );
      expect(find.byIcon(Icons.lock_outline_rounded), findsNothing);
      final phoneInput = tester.widget<TextField>(
        find.descendant(of: phone, matching: find.byType(TextField)),
      );
      expect(
        phoneInput.decoration!.contentPadding,
        input.decoration!.contentPadding,
      );
      expect(
        phoneInput.decoration!.enabledBorder,
        input.decoration!.enabledBorder,
      );
      expect(phoneInput.decoration!.fillColor, input.decoration!.fillColor);
      await tester.enterText(name, '');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(repo.saves, 0);
      await tester.enterText(name, 'New learner');
      await tester.enterText(phone, '0901234567');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await captureNavigation(tester, boundary, 'personal-edit-$dark');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pump();
      expect(repo.saves, 1);
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.tap(find.byKey(const Key('profileInformationBack')));
      await tester.pump();
      expect(find.byKey(const Key('profileInformationPage')), findsOneWidget);
      repo.pending.complete(
        const Result.failure(
          AppFailure(code: AppErrorCode.networkUnavailable, message: 'offline'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextFormField>(name).controller!.text,
        'New learner',
      );
      expect(
        tester.widget<TextFormField>(phone).controller!.text,
        '0901234567',
      );
      repo.pending = Completer();
      await tester.tap(save);
      await tester.pump();
      repo.pending.complete(
        const Result.success(
          AuthenticatedUser(
            id: 'profile-fixture',
            fullName: 'Server learner',
            email: 'minhanh@example.test',
            phone: '0901234567',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        (session.state as SessionAuthenticated).user.fullName,
        'Server learner',
      );
      expect(find.byType(TextFormField), findsNothing);
      expect(find.text('0901234567'), findsOneWidget);
      AppNotification.removeCurrent();
      await tester.pumpAndSettle();
      await captureNavigation(tester, boundary, 'personal-saved-$dark');
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('avatar overlay enters editing and blocks duplicate selection', (
    tester,
  ) async {
    final repo = _EditableProfile()..avatarPending = Completer();
    await _pump(tester, informationRepository: repo);
    await _tap(tester, 'profilePersonalInformation');
    await tester.tap(find.byKey(const Key('profileChooseAvatar')));
    await tester.pump();
    expect(repo.avatarChoices, 1);
    expect(find.byKey(const Key('profileNameInput')), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('profileChooseAvatar')))
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('profileEditButton')))
          .onPressed,
      isNull,
    );
    repo.avatarPending!.complete(const Result.success(null));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('profileNameInput')))
          .controller!
          .text,
      'Minh Anh',
    );
    expect(repo.saves, 0);
    expect(tester.takeException(), isNull);
  });
  testWidgets('dirty personal information back asks before discarding', (
    tester,
  ) async {
    await _pump(tester, informationRepository: _EditableProfile());
    await _tap(tester, 'profilePersonalInformation');
    await _tap(tester, 'profileEditButton');
    await tester.enterText(find.byKey(const Key('profileNameInput')), 'Draft');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profileInformationBack')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profileDiscardDialog')), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Draft'), findsOneWidget);
    await tester.tap(find.byKey(const Key('profileInformationBack')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profileInformationPage')), findsNothing);
  });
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
    await _tap(tester, 'profileSettings');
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
    await _tap(tester, 'profileSettings');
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
          expect(find.byType(NexLingoNavigationRow), findsNothing);
          expect(
            find.descendant(
              of: find.byKey(const Key('profileHeader')),
              matching: find.text(locale == 'vi' ? 'Hồ sơ' : 'Profile'),
            ),
            findsOneWidget,
          );
          expect(find.text(_user.fullName), findsOneWidget);
          final avatar = find.byKey(const Key('profileIdentityAvatar'));
          final name = find.byKey(const Key('profileDisplayName'));
          final email = find.byKey(const Key('profileIdentityEmail'));
          final l10n = AppLocalizations.of(tester.element(name));
          expect(find.text(l10n.homeGreeting), findsNothing);
          expect(
            tester.getRect(avatar).right,
            lessThan(tester.getRect(name).left),
          );
          expect(tester.getRect(name).left, tester.getRect(email).left);
          if (scale == 1) {
            expect(
              tester.getSize(find.byKey(const Key('profileIdentity'))).height,
              lessThanOrEqualTo(64),
            );
          }
          _expectTextFits(tester);
          await _tap(tester, 'profileSettings');
          expect(find.byType(NexLingoNavigationRow), findsNWidgets(10));
          expect(
            find.text(locale == 'vi' ? 'Hỗ trợ' : 'Support'),
            findsOneWidget,
          );
          expect(find.text(_user.email), findsNothing);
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
      expect(find.byKey(const Key('profileInformationAvatar')), findsNothing);
      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(appBar.centerTitle, isTrue);
      expect(appBar.titleTextStyle?.color, Colors.white);
      expect(appBar.titleTextStyle?.fontSize, 18);
      expect(
        tester.getCenter(find.text('Thông tin cá nhân')).dx,
        closeTo(195, 1),
      );
      expect(find.byType(SelectableText), findsNWidgets(2));
      expect(find.text('Thông tin tài khoản'), findsOneWidget);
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
        findsOneWidget,
      );
      expect(find.byType(SelectableText), findsNWidgets(2));
      expect(find.byType(TextFormField), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(find.byType(SettingsPage), findsOneWidget);
      expect(
        tester.element(find.byType(ProfilePage, skipOffstage: false)),
        same(page),
      );
      await _tap(tester, 'profilePersonalInformation');
      session.add(const SessionUserUpdated(_longUser));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('profileInformationPage')),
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
    'iOS deletion offers Apple management without deleting the account',
    (tester) async {
      final opened = <Uri>[];
      final (_, auth) = await _pump(
        tester,
        width: 320,
        scale: 1.6,
        locale: const Locale('vi'),
        openExternalLink: (uri) async {
          opened.add(uri);
          return true;
        },
      );
      await _tap(tester, 'profileDeleteAccount');
      expect(find.textContaining('App Store'), findsOneWidget);
      await _tap(tester, 'deleteAccountManageSubscriptions');
      expect(
        opened.single.toString(),
        'https://apps.apple.com/account/subscriptions',
      );
      expect(auth.deleteAccountCallCount, 0);
      expect(
        find.byKey(const Key('deleteAccountConfirmButton')),
        findsOneWidget,
      );
      await _tap(tester, 'deleteAccountCancelButton');
      expect(auth.deleteAccountCallCount, 0);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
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
      expect(
        find.byKey(const Key('deleteAccountManageSubscriptions')),
        findsNothing,
      );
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
      expect(find.byType(SettingsPage), findsOneWidget);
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
      expect(find.byType(NexLingoNavigationRow), findsNothing);
      expect(find.byKey(const Key('profileSettings')), findsOneWidget);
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
    final actions = find.byKey(const Key('profileSettings'));
    final position = tester.getRect(actions);
    expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 4500));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
    expect(tester.getRect(actions), position);
    expect(find.text(_user.fullName), findsOneWidget);
    await captureNavigation(tester, boundary, 'profile-error-expired');
  });

  for (final (width, scale, locale, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 1.0, 'vi', false),
    (320.0, 2.0, 'vi', false),
    (390.0, 1.0, 'en', true),
    (768.0, 1.6, 'en', false),
  ]) {
    testWidgets('learner portfolio fits $width/$scale/$locale/$dark', (
      tester,
    ) async {
      final repo = ProgressFake();
      final boundary = GlobalKey();
      await _pump(
        tester,
        width: width,
        scale: scale,
        locale: Locale(locale),
        dark: dark,
        learningRepository: repo,
        boundary: boundary,
      );
      expect(repo.profileCalls, 1);
      expect(repo.summaryCalls, 1);
      final systemUi = tester
          .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
            find
                .descendant(
                  of: find.byType(ProfilePage),
                  matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
                )
                .first,
          )
          .value;
      expect(
        systemUi.statusBarIconBrightness,
        dark ? Brightness.light : Brightness.dark,
      );
      expect(
        systemUi.systemNavigationBarIconBrightness,
        dark ? Brightness.light : Brightness.dark,
      );
      expect(repo.historyCalls, isEmpty);
      expect(repo.milestoneCalls, 0);
      for (final key in [
        'profilePersonalInformation',
        'profileSubscription',
        'profileTerms',
        'profilePrivacy',
        'profileSupport',
        'profileLogout',
        'profileDeleteAccount',
        'settingsChangePasswordAction',
        'profileFocus',
        'profileSkill-reading',
      ]) {
        expect(find.byKey(Key(key)), findsNothing);
      }
      expect(find.byKey(const Key('profileSkillsDetails')), findsNothing);
      expect(find.text('A2'), findsOneWidget);
      expect(find.textContaining('13/10/2026'), findsOneWidget);
      expect(find.byKey(const Key('profileLearningSkeleton')), findsNothing);
      _expectTextFits(tester);
      await captureNavigation(
        tester,
        boundary,
        'learner-profile-$width-$scale-$locale-$dark',
      );
      await tester.ensureVisible(find.byKey(const Key('profileAbilityCard')));
      await tester.pumpAndSettle();
      _expectTextFits(tester);
      await captureNavigation(
        tester,
        boundary,
        'learner-profile-lower-$width-$scale-$locale-$dark',
      );
      await _tap(tester, 'profileSettings');
      expect(find.byType(SettingsPage), findsOneWidget);
      _expectTextFits(tester);
      await captureNavigation(
        tester,
        boundary,
        'settings-$width-$scale-$locale-$dark',
      );
      await _tap(tester, 'profileSubscription');
      expect(find.text('Destination ${AppRoutes.premium}'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await _tap(tester, 'profileLogout');
      expect(find.byKey(const Key('logoutConfirmationDialog')), findsOneWidget);
      await _tap(tester, 'logoutCancelButton');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'Premium shortcut preserves Back and does not load extra learning data',
    (tester) async {
      final repo = ProgressFake();
      final boundary = GlobalKey();
      await _pump(
        tester,
        learningRepository: repo,
        locale: const Locale('vi'),
        boundary: boundary,
      );
      for (final (key, destination) in [
        ('profilePremium', AppRoutes.premium),
      ]) {
        await tester.ensureVisible(find.byKey(Key(key)));
        await tester.pumpAndSettle();
        _expectTextFits(tester);
        await captureNavigation(tester, boundary, 'reference-$key');
        await _tap(tester, key);
        expect(find.text('Destination $destination'), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('profileAbilityCard')), findsOneWidget);
      }
      expect(repo.historyCalls, isEmpty);
      expect(repo.milestoneCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  for (final scale in [1.0, 2.0]) {
    testWidgets('Profile toolbar stays fixed while content scrolls at $scale', (
      tester,
    ) async {
      final boundary = GlobalKey();
      await _pump(
        tester,
        width: 320,
        scale: scale,
        learningRepository: ProgressFake(),
        boundary: boundary,
      );
      final toolbar = find.byKey(const Key('profileHeader'));
      final gear = find.byKey(const Key('profileSettings'));
      final before = tester.getRect(toolbar);
      final identityBefore = tester.getTopLeft(
        find.byKey(const Key('profileIdentity')),
      );
      final ability = find.byKey(const Key('profileAbilityCard'));
      final abilityBefore = tester.getTopLeft(ability);
      final pull = await tester.startGesture(
        abilityBefore + const Offset(24, 12),
      );
      await pull.moveBy(const Offset(0, 25));
      await pull.moveBy(const Offset(0, 50));
      await tester.pump();
      expect(tester.getTopLeft(ability).dy, greaterThan(abilityBefore.dy));
      expect(
        tester.getTopLeft(find.byKey(const Key('profileIdentity'))),
        identityBefore,
      );
      await pull.up();
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.getRect(toolbar), before);
      expect(
        tester.getTopLeft(find.byKey(const Key('profileIdentity'))).dy,
        identityBefore.dy,
      );
      expect(gear.hitTestable(), findsOneWidget);
      _expectTextFits(tester);
      await captureNavigation(
        tester,
        boundary,
        'profile-pinned-toolbar-$scale',
      );
      await tester.tap(gear);
      await tester.pumpAndSettle();
      expect(find.byType(SettingsPage), findsOneWidget);
    });
  }

  testWidgets('learner first load keeps identity/settings and shows skeleton', (
    tester,
  ) async {
    final repo = ProgressFake()
      ..pendingProfile = Completer<Result<LearnerProfile>>()
      ..pendingSummary = Completer<Result<LearningProgressSummary>>();
    final boundary = GlobalKey();
    await _pump(
      tester,
      learningRepository: repo,
      settle: false,
      boundary: boundary,
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('profileLearningSkeleton')), findsOneWidget);
    expect(find.byKey(const Key('profileSettings')), findsOneWidget);
    expect(find.text(_user.fullName), findsOneWidget);
    await captureNavigation(tester, boundary, 'learner-profile-loading');
    await tester.pumpWidget(const SizedBox());
    repo.pendingProfile!.complete(Result.success(repo.learner));
    repo.pendingSummary!.complete(Result.success(repo.overview));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('unassessed portfolio invents no level, score or zero counts', (
    tester,
  ) async {
    final repo = ProgressFake()
      ..learner = LearnerProfile(
        cefrSource: LearnerEvidenceSource.unknown,
        skills: [],
      )
      ..overview = const LearningProgressSummary();
    final boundary = GlobalKey();
    await _pump(tester, learningRepository: repo, boundary: boundary);
    expect(find.text('No assessment yet'), findsOneWidget);
    expect(find.byKey(const Key('profileMastery')), findsNothing);
    expect(find.byKey(const Key('profileFocus')), findsNothing);
    expect(find.text('0'), findsNothing);
    await captureNavigation(tester, boundary, 'learner-profile-unassessed');
    await _tap(tester, 'profileAssessmentAction');
    expect(find.text('Destination ${AppRoutes.practice}'), findsOneWidget);
  });

  testWidgets(
    'network failures use one banner and page retry, never fake assessment',
    (tester) async {
      final repo = ProgressFake()
        ..pendingProfile = (Completer<Result<LearnerProfile>>()
          ..complete(const Result.failure(progressNetworkFailure)))
        ..summaryFailure = progressNetworkFailure;
      final boundary = GlobalKey();
      await _pump(tester, learningRepository: repo, boundary: boundary);
      expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
      expect(
        find.byKey(const Key('appNotificationActionButton')),
        findsNothing,
      );
      expect(find.byKey(const Key('profileAssessmentAction')), findsNothing);
      expect(find.text('private backend error'), findsNothing);
      await captureNavigation(tester, boundary, 'learner-profile-error');
      repo.pendingProfile = null;
      repo.summaryFailure = null;
      await _tap(tester, 'profileLearningRetry');
      expect(find.text('A2'), findsOneWidget);
      expect(repo.profileCalls, 2);
      expect(repo.summaryCalls, 2);
      expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
    },
  );

  testWidgets('refresh retains assessment and coalesces concurrent reads', (
    tester,
  ) async {
    final repo = ProgressFake();
    await _pump(tester, learningRepository: repo);
    repo.pendingProfile = Completer<Result<LearnerProfile>>();
    repo.pendingSummary = Completer<Result<LearningProgressSummary>>();
    final refresh = tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh;
    final first = refresh();
    final duplicate = refresh();
    await tester.pump();
    expect(find.text('A2'), findsOneWidget);
    expect(find.byKey(const Key('profileLearningSkeleton')), findsNothing);
    expect(repo.profileCalls, 2);
    expect(repo.summaryCalls, 2);
    repo.pendingProfile!.complete(const Result.failure(progressNetworkFailure));
    repo.pendingSummary!.complete(const Result.failure(progressNetworkFailure));
    await Future.wait([first, duplicate]);
    await tester.pumpAndSettle();
    expect(find.text('A2'), findsOneWidget);
    expect(find.byKey(const Key('appNotificationBanner')), findsOneWidget);
  });

  testWidgets(
    'placement-required hides assessment and uses existing recovery',
    (tester) async {
      var recoveryCalls = 0;
      final repo = ProgressFake()
        ..summaryFailure = const AppFailure(
          code: AppErrorCode.unknown,
          message: 'placement required',
          cause: ProgressFailureDetails(5017),
        );
      await _pump(
        tester,
        learningRepository: repo,
        onPlacementRequired: () => recoveryCalls++,
      );
      expect(find.text('A2'), findsNothing);
      expect(find.byKey(const Key('profileMastery')), findsNothing);
      expect(find.byKey(const Key('appNotificationBanner')), findsNothing);
      await _tap(tester, 'profileAssessmentAction');
      expect(recoveryCalls, 1);
    },
  );

  testWidgets('summary CEFR does not inherit unrelated profile evidence', (
    tester,
  ) async {
    final repo = ProgressFake()
      ..learner = LearnerProfile(
        cefrSource: LearnerEvidenceSource.placement,
        cefrAssessedAt: DateTime(2026, 10, 13),
        skills: const [],
      );
    await _pump(tester, learningRepository: repo);
    expect(find.text('A2'), findsOneWidget);
    expect(find.textContaining('13/10/2026'), findsNothing);
    expect(find.text('Placement assessment'), findsNothing);
  });

  testWidgets('zero mastery stays zero and unknown focus is not guessed', (
    tester,
  ) async {
    final repo = ProgressFake()
      ..learner = LearnerProfile(
        cefrSource: LearnerEvidenceSource.unknown,
        overallMastery: 0,
        totalActivities: 0,
        skills: [
          const LearnerSkill(
            skill: LearnerSkillType.reading,
            source: LearnerEvidenceSource.practice,
            trend: LearnerTrend.unknown,
            mastery: 0,
          ),
          const LearnerSkill(
            skill: LearnerSkillType.listening,
            source: LearnerEvidenceSource.unknown,
            trend: LearnerTrend.unknown,
          ),
        ],
      )
      ..overview = const LearningProgressSummary(
        streak: 0,
        focusSkills: [LearnerSkillType.unknown],
      );
    await _pump(tester, learningRepository: repo);
    expect(find.text('0 / 100'), findsOneWidget);
    expect(find.text('No assessment yet'), findsWidgets);
    expect(find.byKey(const Key('profileFocus')), findsNothing);
    expect(find.text('0'), findsNothing);
    expect(find.text('Placement assessment'), findsNothing);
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
  const accountKeys = {
    'profilePersonalInformation',
    'profileSubscription',
    'profileTerms',
    'profilePrivacy',
    'profileSupport',
    'profileLogout',
    'profileDeleteAccount',
  };
  if (accountKeys.contains(key) &&
      find.byType(SettingsPage).evaluate().isEmpty) {
    await tester.tap(find.byKey(const Key('profileSettings')));
    await tester.pumpAndSettle();
  }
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
  bool withConsent = false,
  ProfileRepository? repository,
  ProfileRepository? informationRepository,
  LearningProgressRepository? learningRepository,
  VoidCallback? onPlacementRequired,
  bool settle = true,
  Future<bool> Function(Uri) openExternalLink = openAppExternalLink,
  GlobalKey? boundary,
  Future<void> Function()? beforeLogout,
}) async {
  tester.view.physicalSize = Size(width, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  final localeCubit = LocaleCubit(LocaleStorage(preferences));
  final themeCubit = ThemeCubit(ThemeModeStorage(preferences));
  await localeCubit.setLocale(locale);
  await themeCubit.setThemeMode(dark ? ThemeMode.dark : ThemeMode.light);
  addTearDown(localeCubit.close);
  addTearDown(themeCubit.close);
  final cache = SharedPreferencesAccountSetupCache(preferences);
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
          learningRepository: learningRepository,
          onPlacementRequired: onPlacementRequired,
        ),
      ),
      GoRoute(
        path: AppRoutes.profileInformation,
        builder: (_, _) =>
            PersonalInformationPage(repository: informationRepository),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, _) => SettingsPage(openExternalLink: openExternalLink),
      ),
      for (final route in [
        AppRoutes.premium,
        AppRoutes.roadmap,
        AppRoutes.progressSkills,
        AppRoutes.progressActivity,
        AppRoutes.practice,
      ])
        GoRoute(
          path: route,
          builder: (_, _) =>
              Scaffold(appBar: AppBar(), body: Text('Destination $route')),
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        if (withConsent)
          RepositoryProvider<AiSharingConsent>.value(
            value: AiSharingConsent(preferences),
          ),
        BlocProvider.value(value: session),
        BlocProvider.value(value: localeCubit),
        BlocProvider.value(value: themeCubit),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: navigationCaptureTheme(
          dark ? AppTheme.dark() : AppTheme.light(),
          force: true,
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
  if (settle) await tester.pumpAndSettle();
  return (session, auth);
}

class _Repository implements ProfileRepository {
  @override
  Future<Result<ProfileAvatar?>> chooseAvatar() async =>
      const Result.success(null);
  @override
  Future<Result<AuthenticatedUser>> update({
    required AuthenticatedUser current,
    required String fullName,
    required String phone,
    ProfileAvatar? avatar,
  }) => throw UnimplementedError();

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

class _EditableProfile implements ProfileRepository {
  Completer<Result<AuthenticatedUser>>? loadPending;
  int avatarChoices = 0;
  Completer<Result<ProfileAvatar?>>? avatarPending;
  @override
  Future<Result<ProfileAvatar?>> chooseAvatar() async {
    avatarChoices++;
    return avatarPending?.future ?? const Result.success(null);
  }

  int saves = 0;
  Completer<Result<AuthenticatedUser>> pending = Completer();
  @override
  Stream<Result<AuthenticatedUser>> read({bool force = false}) =>
      loadPending != null
      ? Stream.fromFuture(loadPending!.future)
      : Stream.value(
          const Result.success(
            AuthenticatedUser(
              id: 'profile-fixture',
              fullName: 'Minh Anh',
              email: 'minhanh@example.test',
              phone: '0123',
            ),
          ),
        );
  @override
  Future<Result<AuthenticatedUser>> update({
    required AuthenticatedUser current,
    required String fullName,
    required String phone,
    ProfileAvatar? avatar,
  }) {
    saves++;
    return pending.future;
  }
}
