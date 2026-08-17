import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/auth/session_expiration_notifier.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_storage.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_mode_storage.dart';
import 'package:nexlingo/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:nexlingo/features/authentication/domain/entities/authenticated_user.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/restore_session_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/home/presentation/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fakes/fake_onboarding_repository.dart';
import '../../../helpers/fakes/fake_token_storage.dart';
import '../../../helpers/widget_test_app.dart';

void main() {
  group('HomePage', () {
    testWidgets('renders truthful practice-first English copy', (tester) async {
      await _pumpHome(
        tester,
        locale: const Locale('en'),
        user: const AuthenticatedUser(
          id: 'u1',
          fullName: 'Mina Tran',
          email: 'mina@nexlingo.test',
        ),
      );

      expect(find.text('Hi, Mina Tran'), findsOneWidget);
      expect(find.text('What can you practice now?'), findsOneWidget);
      expect(find.text('Record a sentence and get feedback'), findsOneWidget);
      expect(find.text('Start sentence practice'), findsOneWidget);
      expect(find.text('Dialogue practice'), findsOneWidget);
      expect(find.text('View pronunciation history'), findsOneWidget);
    });

    testWidgets('uses fullName before email before generic greeting', (
      tester,
    ) async {
      await _pumpHome(
        tester,
        locale: const Locale('en'),
        user: const AuthenticatedUser(
          id: 'u1',
          fullName: 'Mina Tran',
          email: 'mina@nexlingo.test',
        ),
      );
      expect(find.text('Hi, Mina Tran'), findsOneWidget);

      await _pumpHome(
        tester,
        locale: const Locale('en'),
        user: const AuthenticatedUser(
          id: 'u2',
          fullName: '   ',
          email: 'learner@nexlingo.test',
        ),
      );
      expect(find.text('Hi, learner@nexlingo.test'), findsOneWidget);

      await _pumpHome(
        tester,
        locale: const Locale('en'),
        user: const AuthenticatedUser(id: 'u3', fullName: '', email: ''),
      );
      expect(find.text('Hi there'), findsOneWidget);
    });

    testWidgets('removes Vietnamese legacy unsupported Home claims', (
      tester,
    ) async {
      await _pumpHome(tester, locale: const Locale('vi'));

      for (final legacyText in <String>[
        'Từ vựng',
        'Ôn nhanh 10 từ hôm nay',
        'Mục tiêu hôm nay',
        '4/6',
        'Hoàn thành thêm 2 lượt hội thoại để giữ streak 7 ngày.',
        '2 phút/lượt',
        'AI Pronunciation Coach',
      ]) {
        expect(find.text(legacyText), findsNothing);
      }
      expect(find.byIcon(Icons.school_rounded), findsNothing);
      expect(find.text('Learning'), findsNothing);
    });
  });
}

Future<void> _pumpHome(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  AuthenticatedUser user = const AuthenticatedUser(
    id: 'u1',
    fullName: 'Mina Tran',
    email: 'mina@nexlingo.test',
  ),
  Size size = const Size(390, 844),
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues(<String, Object>{});
  final preferences = await SharedPreferences.getInstance();
  final repository = AuthenticationRepositoryImpl.demo(FakeTokenStorage());
  final sessionBloc = SessionBloc(
    restoreSession: RestoreSessionUseCase(repository),
    logout: LogoutUseCase(repository),
    onboardingRepository: FakeOnboardingRepository(),
    sessionExpirationNotifier: SessionExpirationNotifier(),
  )..add(SessionAuthenticatedDetected(user));
  final localeCubit = LocaleCubit(LocaleStorage(preferences));
  await localeCubit.setLocale(locale);
  final themeCubit = ThemeCubit(ThemeModeStorage(preferences));

  await tester.pumpWidget(
    WidgetTestApp(
      sessionBloc: sessionBloc,
      themeCubit: themeCubit,
      localeCubit: localeCubit,
      child: MediaQuery(
        data: MediaQueryData(size: size, textScaler: textScaler),
        child: const HomePage(),
      ),
    ),
  );
  await tester.pumpAndSettle();

  addTearDown(sessionBloc.close);
  addTearDown(localeCubit.close);
  addTearDown(themeCubit.close);
}
