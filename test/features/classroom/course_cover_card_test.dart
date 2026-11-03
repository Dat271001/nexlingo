import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/domain/use_cases/classroom_use_cases.dart';
import 'package:nexlingo/features/classroom/presentation/pages/classroom_pages.dart';
import 'package:nexlingo/features/classroom/presentation/widgets/classroom_widgets.dart';
import 'package:nexlingo/features/classroom/presentation/widgets/course_cover.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_artistic_app_bar_background.dart';

import '../../app/router/navigation_capture.dart';
import 'classroom_fixtures.dart';

void _coverTestWidgets(String description, WidgetTesterCallback test) {
  testWidgets(description, (tester) async {
    final oldShadows = debugDisableShadows;
    try {
      debugDisableShadows = false;
      await test(tester);
    } finally {
      debugDisableShadows = oldShadows;
    }
  });
}

final _course = StudentCourse(
  id: 10,
  name: 'Tiếng Anh Giao Tiếp Toàn Diện',
  active: true,
  teacherName: 'Thầy John Smith',
  cefr: 'A2',
  startDate: DateTime(2026, 9, 13),
  endDate: DateTime(2026, 11, 11),
);

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));
  for (final (width, scale, language, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 1.0, 'vi', false),
    (320.0, 2.0, 'vi', false),
    (320.0, 1.6, 'en', false),
    (768.0, 2.0, 'en', true),
  ]) {
    _coverTestWidgets('single class cover $width/$scale/$language/$dark', (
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
              useCases: ClassroomUseCases(ClassroomFake()..classes = [_course]),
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
      await tester.runAsync(() async {
        final coverImage = find.descendant(
          of: find.byType(CourseCover),
          matching: find.byType(Image),
        );
        final element = tester.element(coverImage);
        await precacheImage(tester.widget<Image>(coverImage).image, element);
      });
      await tester.pumpAndSettle();
      expect(find.byType(CourseTile), findsOneWidget);
      expect(find.byKey(const ValueKey(10)), findsOneWidget);
      expect(find.text('A2'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(CourseCover),
          matching: find.text('A2'),
        ),
        findsOneWidget,
      );
      final coverRect = tester.getRect(find.byType(CourseCover));
      final badgeRect = tester.getRect(
        find.byKey(const ValueKey('courseCoverLevel')),
      );
      expect(badgeRect.left - coverRect.left, closeTo(6, .01));
      expect(coverRect.bottom - badgeRect.bottom, closeTo(6, .01));
      expect(find.byType(NexLingoArtisticAppBarBackground), findsOneWidget);
      expect(find.text('13/09/2026 - 11/11/2026'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'course-cover-$width-$scale-$language-$dark',
      );
      await tester.tap(find.byType(CourseTile));
      await tester.pumpAndSettle();
      expect(find.text('Detail 10'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(CourseTile), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  _coverTestWidgets(
    'multiple classes resolve distinct covers with bounded decoding',
    (tester) async {
      tester.view.physicalSize = const Size(1170, 2550);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: navigationCaptureTheme(AppTheme.light(), force: true),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => RepaintBoundary(key: boundary, child: child!),
          home: ClassroomsPage(
            useCases: ClassroomUseCases(
              ClassroomFake()
                ..classes = [
                  _course,
                  const StudentCourse(
                    id: 11,
                    name: 'Tiếng Anh du lịch',
                    active: true,
                    cefr: 'B1',
                  ),
                  const StudentCourse(
                    id: 12,
                    name: 'Business English',
                    active: true,
                  ),
                  const StudentCourse(id: 13, name: 'IELTS', active: true),
                ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CourseTile), findsNWidgets(4));
      for (final category in ['communication', 'travel', 'business', 'exam']) {
        final image = tester.widget<Image>(
          find.byKey(ValueKey('assets/images/courses/$category.webp')),
        );
        expect(image.fit, BoxFit.cover);
        expect(image.image, isA<ResizeImage>());
        expect((image.image as ResizeImage).width, 432);
        await tester.runAsync(() async {
          await precacheImage(
            image.image,
            tester.element(find.byType(ClassroomsPage)),
          );
        });
      }
      await tester.pumpAndSettle();
      final rawImages = tester.widgetList<RawImage>(
        find.descendant(
          of: find.byType(CourseCover),
          matching: find.byType(RawImage),
        ),
      );
      expect(rawImages, hasLength(4));
      expect(rawImages.every((image) => image.image != null), isTrue);
      expect(tester.takeException(), isNull);
      await captureNavigation(tester, boundary, 'course-covers-multiple-dpr3');
    },
  );

  testWidgets('missing optional fields keep default cover and omit metadata', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ClassroomsPage(
          useCases: ClassroomUseCases(
            ClassroomFake()
              ..classes = [
                const StudentCourse(id: 42, name: 'English', active: true),
              ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('assets/images/courses/default.webp')),
      findsOneWidget,
    );
    expect(find.byType(ClassroomMetadata), findsNothing);
    expect(find.byIcon(Icons.calendar_today_outlined), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
