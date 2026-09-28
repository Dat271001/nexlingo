import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/register_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/register/register_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/pages/register_page.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_primary_button.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/pronunciation_home_screen.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../app/router/navigation_capture.dart';
import '../helpers/fakes/fake_authentication_repository.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  for (final width in [320.0, 360.0, 390.0, 430.0, 720.0]) {
    for (final scale in [1.0, 1.6]) {
      final locale = Locale(scale == 1 ? 'en' : 'vi');
      final dark = width == 430;
      final label = '$width-$scale-${locale.languageCode}';

      Future<GlobalKey> mount(WidgetTester tester, Widget page) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetViewInsets);
        final captureKey = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: captureKey,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: navigationCaptureTheme(
                dark ? AppTheme.dark() : AppTheme.light(),
              ),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: page,
            ),
          ),
        );
        await tester.pumpAndSettle();
        return captureKey;
      }

      testWidgets('premium register and keyboard remain usable $label', (
        tester,
      ) async {
        final repository = FakeAuthenticationRepository();
        final bloc = RegisterBloc(register: RegisterUseCase(repository));
        addTearDown(() {
          unawaited(bloc.close());
        });
        final key = await mount(
          tester,
          RegisterPage(registerBloc: bloc, onRegistrationSucceeded: () {}),
        );
        await captureNavigation(tester, key, 'register-$label');
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        await tester.pump();
        for (final field in [
          'registerFullNameField',
          'registerEmailField',
          'registerPasswordField',
          'registerConfirmPasswordField',
        ]) {
          final target = find.byKey(Key(field));
          await tester.ensureVisible(target);
          await tester.showKeyboard(target);
          await tester.pumpAndSettle();
          expect(target.hitTestable(), findsOneWidget);
          expect(tester.getRect(target).bottom, lessThanOrEqualTo(564));
        }
        await tester.ensureVisible(find.byType(AuthPrimaryButton));
        await tester.pumpAndSettle();
        expect(find.byType(AuthPrimaryButton).hitTestable(), findsOneWidget);
        expect(
          tester.getSize(find.byType(AuthPrimaryButton)).height,
          greaterThanOrEqualTo(48),
        );
        await captureNavigation(tester, key, 'register-$label-keyboard');
        expect(repository.registerCallCount, 0);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      });

      testWidgets('premium pronunciation overview remains reachable $label', (
        tester,
      ) async {
        final key = await mount(tester, const PronunciationHomeScreen());
        await captureNavigation(tester, key, 'pronunciation-$label');
        for (final id in [
          'pronunciationHomeIpaLibraryAction',
          'pronunciationHomeRulesAction',
          'pronunciationHomeMinimalPairsAction',
          'pronunciationHomeMasteryAction',
          'pronunciationHomeBookmarksAction',
        ]) {
          final target = find.byKey(Key(id));
          await tester.ensureVisible(target);
          await tester.pumpAndSettle();
          expect(target.hitTestable(), findsOneWidget);
          expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
        }
        await captureNavigation(tester, key, 'pronunciation-$label-bottom');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
