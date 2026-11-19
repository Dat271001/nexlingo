import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/presentation/widgets/home_classrooms.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../app/router/navigation_capture.dart';
import 'classroom_fixtures.dart';

void _homeTestWidgets(String description, WidgetTesterCallback test) {
  testWidgets(description, (tester) async {
    final previous = debugDisableShadows;
    try {
      debugDisableShadows = false;
      await test(tester);
    } finally {
      debugDisableShadows = previous;
    }
  });
}

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));
  for (final (width, scale, language, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 2.0, 'vi', false),
    (320.0, 1.6, 'en', false),
    (390.0, 1.0, 'vi', true),
    (360.0, 1.0, 'en', false),
  ]) {
    _homeTestWidgets(
      'Home course promotional banner fits $width/$scale/$language/$dark',
      (tester) async {
        tester.view.physicalSize = Size(width, 850);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final boundary = GlobalKey();
        final course = StudentCourse(
          id: 10,
          name: language == 'vi'
              ? 'Tiếng Anh Giao Tiếp Toàn Diện'
              : 'Comprehensive English Communication',
          active: true,
        );
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => Scaffold(
                body: SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: HomeClassrooms(
                      enabled: true,
                      result: Result.success(classroomPage([course])),
                    ),
                  ),
                ),
              ),
            ),
            GoRoute(
              path: '/classrooms',
              builder: (_, _) => const Scaffold(body: Text('All courses')),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: router,
            theme: navigationCaptureTheme(
              dark ? AppTheme.dark() : AppTheme.light(),
              force: true,
            ),
            locale: Locale(language),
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
          ),
        );
        await tester.pumpAndSettle();
        final l = AppLocalizations.of(
          tester.element(find.byType(HomeClassrooms)),
        );
        expect(find.text(l.homeCoursePromoTitle), findsOneWidget);
        expect(find.text(l.homeCoursePromoSubtitle), findsOneWidget);
        expect(find.text(l.homeCoursePromoCta), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          boundary,
          'home-class-$width-$scale-$language-$dark',
        );
        await tester.tap(find.byKey(const Key('homeClassroomCard')));
        await tester.pumpAndSettle();
        expect(find.text('All courses'), findsOneWidget);
        router.pop();
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('homeClassroomsSeeAll')));
        await tester.pumpAndSettle();
        expect(find.text('All courses'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
