import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/tutor_routes.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';
import 'package:nexlingo/features/ai_tutor/presentation/navigation/tutor_presentation.dart';
import 'package:nexlingo/features/chat/presentation/chat_inbox_cubit.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import '../../app/router/navigation_capture.dart';
import '../chat/chat_fakes.dart';

Future<GoRouter> mountTutorRoutes(
  WidgetTester tester,
  TutorRepository repo,
  TutorRealtime realtime, {
  String initialLocation = '/home',
  Size size = const Size(390, 844),
  double scale = 1,
  bool dark = false,
  GlobalKey? boundary,
}) async {
  getIt.pushNewScope(
    init: (scope) {
      scope.registerSingleton<TutorRepository>(repo);
      scope.registerSingleton<TutorRealtime>(realtime);
    },
  );
  addTearDown(getIt.popScope);
  final socket = ChatRealtimeFake();
  final inbox = ChatInboxCubit(ChatFake(), socket)..bind('56');
  addTearDown(() async {
    await inbox.close();
    await socket.dispose();
  });
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/home',
        builder: (context, _) => Scaffold(
          body: IconButton(
            key: const Key('launchTutor'),
            onPressed: () => context.push(TutorLocations.root),
            icon: const Icon(Icons.chat_bubble_outline),
          ),
        ),
      ),
      GoRoute(
        path: '/practice',
        builder: (context, _) => Scaffold(
          body: IconButton(
            key: const Key('practiceEntry'),
            icon: const Icon(Icons.chat_outlined),
            onPressed: () => context.push(TutorLocations.root),
          ),
        ),
      ),
      ...tutorRoutes(),
    ],
  );
  addTearDown(router.dispose);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    BlocProvider.value(
      value: inbox,
      child: MaterialApp.router(
        routerConfig: router,
        theme: navigationCaptureTheme(
          dark ? AppTheme.dark() : AppTheme.light(),
          force: true,
        ),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: RepaintBoundary(key: boundary, child: child!),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}
