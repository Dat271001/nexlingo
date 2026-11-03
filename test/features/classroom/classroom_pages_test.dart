import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/domain/use_cases/classroom_use_cases.dart';
import 'package:nexlingo/features/classroom/presentation/pages/classroom_pages.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/round_catalog_pages.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_artistic_app_bar_background.dart';

import '../../app/router/navigation_capture.dart';
import '../vocabulary/round_fixtures.dart';
import 'classroom_fixtures.dart';

void _classroomTestWidgets(String description, WidgetTesterCallback test) {
  testWidgets(description, (tester) async {
    final previous = debugDisableShadows;
    try {
      if (const bool.fromEnvironment('NAVIGATION_CAPTURE')) {
        debugDisableShadows = false;
      }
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
    (768.0, 1.0, 'en', true),
  ]) {
    _classroomTestWidgets('class detail tabs fit $width/$scale/$language/$dark', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = ClassroomFake()
        ..courseResult = Result.success(
          StudentCourse(
            id: 10,
            name: language == 'vi'
                ? 'Tiếng Anh Giao Tiếp Toàn Diện'
                : courseFixture.name,
            active: true,
            teacherName: 'John Smith',
            cefr: 'A2',
            startDate: DateTime(2026, 9, 13),
            endDate: DateTime(2026, 11, 11),
            description: language == 'vi'
                ? 'Khóa học tập trung phản xạ giao tiếp đời sống, du lịch và thói quen hằng ngày.'
                : courseFixture.description,
          ),
        );
      int? openedTopic;
      final boundary = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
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
          home: ClassroomDetailPage(
            useCases: ClassroomUseCases(repository),
            courseId: 10,
            assignmentsBuilder: (_, id) => WordAssignmentsPage(
              repository: RoundFake(),
              courseId: id,
              embedded: true,
            ),
            onTopic: (_, id) => openedTopic = id,
            onUpgrade: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(ClassroomDetailPage)),
      );
      expect(find.text(l.classroomDetailTitle), findsOneWidget);
      expect(find.text(l.classroomTitle), findsNothing);
      final appBarTheme = Theme.of(tester.element(find.byType(AppBar)));
      expect(
        appBarTheme.appBarTheme.backgroundColor,
        appBarTheme.colorScheme.primary,
      );
      expect(
        tester.widget<AppBar>(find.byType(AppBar)).foregroundColor,
        Colors.white,
      );
      expect(find.byType(NexLingoArtisticAppBarBackground), findsOneWidget);
      expect(tester.getSize(find.byKey(const Key('classroomTabs'))).height, 48);
      expect(
        tester.getSize(find.byKey(const Key('assignmentStatusMenu'))).height,
        greaterThanOrEqualTo(48),
      );
      if (scale == 1) {
        expect(
          tester
              .getSize(find.byKey(const Key('assignmentStatusOutline')))
              .height,
          36,
        );
      }
      expect(find.text('Vocabulary assignment'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'classroom-assignments-$width-$scale-$language-$dark',
      );
      final filter = find.byKey(const Key('assignmentStatusFilter'));
      await tester.ensureVisible(filter);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('assignmentStatusMenu')));
      await tester.pumpAndSettle();
      await captureNavigation(
        tester,
        boundary,
        'classroom-filter-$width-$scale-$language-$dark',
      );
      await tester.tap(find.text(l.roundGraded));
      await tester.pumpAndSettle();
      expect(find.text(l.roundNoAssignments), findsOneWidget);
      expect(find.text('Vocabulary assignment'), findsNothing);
      await tester.tap(find.byKey(const Key('assignmentStatusMenu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.roundAll));
      await tester.pumpAndSettle();
      expect(find.text('Vocabulary assignment'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text(l.classroomSyllabus));
      await tester.tap(find.text(l.classroomSyllabus));
      await tester.pumpAndSettle();
      expect(find.text(lessonFixture.title), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(TabBar)).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.byType(AppBar)).dy),
      );
      expect(tester.takeException(), isNull);
      if (scale == 1) {
        tester
            .state<NestedScrollViewState>(find.byType(NestedScrollView))
            .outerController
            .jumpTo(0);
        await tester.pumpAndSettle();
      }
      await captureNavigation(
        tester,
        boundary,
        'classroom-syllabus-$width-$scale-$language-$dark',
      );
      final topic = find.text(
        language == 'vi' ? 'Gioi thieu' : 'Introductions',
      );
      await tester.ensureVisible(topic);
      await tester.pumpAndSettle();
      await tester.tap(topic);
      expect(openedTopic, 4);
      await tester.ensureVisible(find.text(l.classroomAttachment));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.classroomAttachment));
      await tester.pumpAndSettle();
      expect(find.text(materialFixture.title), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip(l.classroomOpen));
      await tester.pumpAndSettle();
      expect(repository.opened, 1);
      if (scale == 1) {
        tester
            .state<NestedScrollViewState>(find.byType(NestedScrollView))
            .outerController
            .jumpTo(0);
        await tester.pumpAndSettle();
      }
      await captureNavigation(
        tester,
        boundary,
        'classroom-materials-$width-$scale-$language-$dark',
      );
    });
    _classroomTestWidgets('class list fits $width/$scale/$language/$dark', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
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
          home: ClassroomsPage(
            useCases: ClassroomUseCases(
              ClassroomFake()
                ..classes = [
                  StudentCourse(
                    id: 11,
                    name:
                        'English Communication: Everyday Conversations and Pronunciation',
                    active: true,
                    teacherName: 'Nguyen Minh Anh',
                    cefr: 'B1',
                    startDate: DateTime(2026, 10, 10),
                  ),
                  courseFixture,
                ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(courseFixture.name), findsOneWidget);
      final l = AppLocalizations.of(
        tester.element(find.byType(ClassroomsPage)),
      );
      expect(find.text(l.classroomTitle), findsOneWidget);
      expect(find.text(l.classroomDetailTitle), findsNothing);
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'classroom-list-$width-$scale-$language-$dark',
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets('unenrolled students see empty state without join action', (
    tester,
  ) async {
    final repository = ClassroomFake()..classes = [];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ClassroomsPage(useCases: ClassroomUseCases(repository)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No classes yet'), findsOneWidget);
    expect(find.text('Join'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  for (final code in [9001, 9007, 9008, 9013]) {
    testWidgets('detail denial $code hides content and retry reloads detail', (
      tester,
    ) async {
      final repository = ClassroomFake()
        ..courseResult = Result.failure(
          AppFailure(
            code: AppErrorCode.unknown,
            message: 'Access denied',
            cause: ClassroomFailure(code),
          ),
        );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ClassroomDetailPage(
            useCases: ClassroomUseCases(repository),
            courseId: 10,
            assignmentsBuilder: (_, _) => const Text('Assignments content'),
            onTopic: (_, _) {},
            onUpgrade: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(ClassroomDetailPage)),
      );
      expect(find.text(courseFixture.name), findsNothing);
      expect(find.text('Assignments content'), findsNothing);
      expect(
        find.text(l.billingBuy),
        code == 9013 ? findsOneWidget : findsNothing,
      );
      repository.courseResult = const Result.success(courseFixture);
      await tester.tap(find.text(l.vocabRetry));
      await tester.pumpAndSettle();
      expect(find.text(courseFixture.name), findsOneWidget);
      expect(find.text('Assignments content'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
