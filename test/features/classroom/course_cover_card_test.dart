import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/domain/use_cases/classroom_use_cases.dart';
import 'package:nexlingo/features/classroom/presentation/pages/classroom_pages.dart';
import 'package:nexlingo/features/classroom/presentation/widgets/course_cover.dart';
import 'package:nexlingo/features/classroom/presentation/widgets/course_dashboard_widgets.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/app_network_image.dart';
import 'package:nexlingo/shared/widgets/nexlingo_artistic_app_bar_background.dart';

import '../../app/router/navigation_capture.dart';
import 'classroom_fixtures.dart';

const _course = StudentCourse(
  id: 10,
  name: 'Tiếng Anh Giao Tiếp Toàn Diện',
  active: true,
  teacherName: 'Thầy John Smith',
  cefr: 'A2',
);

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));
  for (final scale in [1.0, 2.0]) {
    testWidgets('enrolled cards reserve missing fields at scale $scale', (
      tester,
    ) async {
      final courses = [
        StudentCourse(
          id: 1,
          name: 'A long English course title that wraps across several lines',
          active: true,
          teacherName: 'John Smith',
          cefr: 'B2',
          thumbnailUrl: 'https://example.com/course.png',
          startDate: DateTime(2026, 1, 1),
          endDate: DateTime(2026, 12, 31),
        ),
        const StudentCourse(
          id: 2,
          name: 'Short',
          active: true,
          status: '',
          teacherName: '  ',
        ),
        StudentCourse(
          id: 3,
          name: 'No teacher',
          active: true,
          cefr: 'A1',
          startDate: DateTime(2026, 1, 1),
        ),
      ];
      await tester.pumpWidget(
        MaterialApp(
          theme: navigationCaptureTheme(AppTheme.light(), force: true),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: SingleChildScrollView(
                child: SizedBox(
                  width: 260,
                  child: Column(
                    children: [
                      for (final course in courses)
                        EnrolledCourseItem(course: course, onTap: () {}),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final cards = find.byType(EnrolledCourseItem);
      double top(int index, Finder child) =>
          tester
              .getTopLeft(find.descendant(of: cards.at(index), matching: child))
              .dy -
          tester.getTopLeft(cards.at(index)).dy;
      for (final i in [1, 2]) {
        expect(tester.getSize(cards.at(i)), tester.getSize(cards.first));
        expect(
          top(i, find.byType(Divider)),
          closeTo(top(0, find.byType(Divider)), .01),
        );
      }
      final calendar = find.byIcon(Icons.calendar_today_outlined);
      expect(top(2, calendar), closeTo(top(0, calendar), .01));
      expect(
        find.descendant(of: cards.at(1), matching: calendar),
        findsNothing,
      );
      expect(
        find.descendant(of: cards.at(1), matching: find.byType(Text)),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
  for (final (width, scale, language, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 1.0, 'vi', false),
    (320.0, 2.0, 'vi', false),
    (320.0, 1.6, 'en', false),
    (768.0, 2.0, 'en', true),
  ]) {
    testWidgets('data-backed course item $width/$scale/$language/$dark', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final boundary = GlobalKey();
      final router = GoRouter(
        initialLocation: '/classrooms',
        routes: [
          GoRoute(
            path: '/classrooms',
            builder: (_, _) => ClassroomsPage(
              useCases: ClassroomUseCases(
                ClassroomFake()
                  ..classes = [_course]
                  ..catalogItems = [],
              ),
            ),
          ),
          GoRoute(
            path: '/classrooms/:id',
            builder: (_, state) => Scaffold(
              appBar: AppBar(),
              body: Text('Detail ${state.pathParameters['id']}'),
            ),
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
      await tester.scrollUntilVisible(
        find.byType(EnrolledCourseItem),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.byType(EnrolledCourseItem), findsOneWidget);
      expect(find.byType(CourseCover), findsNothing);
      expect(find.byType(AppNetworkImage), findsNothing);
      expect(find.byType(NexLingoArtisticAppBarBackground), findsOneWidget);
      expect(find.byType(TabBar), findsNothing);
      expect(find.text('A2'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(appBar.foregroundColor, Colors.white);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'courses-dashboard-$width-$scale-$language-$dark',
      );
      final courseTitle = find.descendant(
        of: find.byType(EnrolledCourseItem),
        matching: find.text(_course.name),
      );
      await tester.ensureVisible(courseTitle);
      await tester.pumpAndSettle();
      await tester.tap(courseTitle);
      await tester.pumpAndSettle();
      expect(find.text('Detail 10'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(EnrolledCourseItem), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byType(CourseDiscoveryEmpty),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.text(
          AppLocalizations.of(
            tester.element(find.byType(ClassroomsPage)),
          ).classroomExploreEmptyBody,
        ),
      );
      await tester.pumpAndSettle();
      await captureNavigation(
        tester,
        boundary,
        'courses-discovery-empty-$width-$scale-$language-$dark',
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('course thumbnails are only rendered when supplied', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: EnrolledCourseItem(
            course: const StudentCourse(
              id: 42,
              name: 'English',
              active: true,
              thumbnailUrl: 'https://example.com/course.png',
            ),
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<AppNetworkImage>(find.byType(AppNetworkImage)).url,
      'https://example.com/course.png',
    );
    expect(find.byType(CourseCover), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
