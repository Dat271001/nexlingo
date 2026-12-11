import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/domain/use_cases/classroom_use_cases.dart';
import 'package:nexlingo/features/classroom/presentation/pages/classroom_pages.dart';
import 'package:nexlingo/features/classroom/presentation/widgets/course_dashboard_widgets.dart';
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
        ..weeks = [
          CourseWeekDetail(
            id: 1,
            courseId: 10,
            weekNumber: 1,
            title: 'Weekly plan',
            activities: [
              CourseWeekActivity(
                id: 9,
                dayOfWeek: 1,
                sortOrder: 0,
                activityType: 'VOCABULARY',
                title: lessonFixture.title,
                note: lessonFixture.description,
                refId: 4,
                materialIds: const [7],
              ),
            ],
          ),
        ]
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

      tester
          .state<NestedScrollViewState>(find.byType(NestedScrollView))
          .outerController
          .jumpTo(
            tester
                .state<NestedScrollViewState>(find.byType(NestedScrollView))
                .outerController
                .position
                .maxScrollExtent,
          );
      await tester.pumpAndSettle();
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
      final topic = find.text(l.classroomRelatedTopics);
      await tester.ensureVisible(topic);
      await tester.pumpAndSettle();
      await tester.tap(topic);
      expect(openedTopic, 4);
      await tester.ensureVisible(find.byTooltip(l.classroomAttachment));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l.classroomAttachment));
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
      await tester.scrollUntilVisible(
        find.text(courseFixture.name),
        180,
        scrollable: find.byType(Scrollable).first,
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
    expect(find.text('Manage your courses and keep learning'), findsOneWidget);
    expect(find.widgetWithText(CourseSectionHeading, 'Learning'), findsNothing);
    expect(find.text('Join'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'available courses, alumni banner, weekly roadmap, leaderboard and reviews render cleanly',
    (tester) async {
      final repository = ClassroomFake()
        ..courseResult = const Result.success(
          StudentCourse(
            id: 10,
            name: 'English Communication B1',
            active: false,
            status: 'ENDED',
            teacherName: 'Nguyen Minh Anh',
            cefr: 'B1',
          ),
        )
        ..weeks = [
          CourseWeekDetail(
            id: 101,
            courseId: 10,
            weekNumber: 1,
            title: 'Greetings & Small Talk',
            goal: 'Build daily speaking confidence',
            activities: [
              CourseWeekActivity(
                id: 501,
                dayOfWeek: 2,
                sortOrder: 1,
                activityType: 'LIVE_SESSION',
                title: 'Live Practice with Teacher',
                liveStatus: 'LIVE_NOW',
              ),
              CourseWeekActivity(
                id: 502,
                dayOfWeek: 2,
                sortOrder: 2,
                activityType: 'MATERIAL',
                title: 'Weekly practice notes',
              ),
            ],
          ),
        ]
        ..courseLeaderboard = CourseLeaderboard(
          courseId: 10,
          period: 'COURSE',
          rankings: const [
            CourseLeaderboardEntry(
              rank: 1,
              studentId: 77,
              displayName: 'Mina Tran',
              submittedCount: 5,
              totalAssignments: 5,
              leaderboardScore: 95.5,
              studyMinutes: 120,
              isCurrentViewer: true,
            ),
          ],
        )
        ..courseReviews = [
          CourseReview(
            id: 301,
            courseId: 10,
            periodType: 'WEEK',
            periodIndex: 1,
            overallRating: 5,
            reviewerName: 'Nguyen Minh Anh',
            commentText: 'Great pronunciation progress this week!',
            skillRatings: const {'speaking': 5, 'vocabulary': 4},
          ),
        ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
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
      expect(find.byKey(const Key('classroomAlumniBanner')), findsOneWidget);

      final l = AppLocalizations.of(
        tester.element(find.byType(ClassroomDetailPage)),
      );
      await tester.tap(find.text(l.classroomSyllabus));
      await tester.pumpAndSettle();
      expect(find.text('Greetings & Small Talk'), findsOneWidget);
      expect(find.text('Live Practice with Teacher'), findsOneWidget);

      await tester.ensureVisible(find.text(l.classroomLeaderboardTab));
      await tester.tap(find.text(l.classroomLeaderboardTab));
      await tester.pumpAndSettle();
      expect(find.text('Mina Tran'), findsOneWidget);
      expect(find.byIcon(Icons.emoji_events_rounded), findsOneWidget);
      expect(find.text('#1'), findsOneWidget);

      await tester.ensureVisible(find.text(l.classroomReviewsTab));
      await tester.tap(find.text(l.classroomReviewsTab));
      await tester.pumpAndSettle();
      expect(
        find.text('Great pronunciation progress this week!'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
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

  testWidgets(
    'live join is single-flight, refreshes and allows attended rejoin',
    (tester) async {
      const launcherChannel = MethodChannel('plugins.flutter.io/url_launcher');
      final launchedUrls = <String>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(launcherChannel, (call) async {
        if (call.method == 'launch') {
          launchedUrls.add((call.arguments as Map)['url'] as String);
        }
        return true;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(launcherChannel, null),
      );
      final repository = _PendingLiveRepository()
        ..weeks = [
          CourseWeekDetail(
            id: 1,
            courseId: 10,
            weekNumber: 1,
            title: 'Published week',
            activities: [
              CourseWeekActivity(
                id: 90,
                dayOfWeek: 1,
                sortOrder: 0,
                activityType: 'LIVE_SESSION',
                title: 'Live practice',
                liveStatus: 'LIVE_NOW',
                userAttended: true,
              ),
            ],
          ),
        ];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ClassroomDetailPage(
            useCases: ClassroomUseCases(repository),
            courseId: 10,
            assignmentsBuilder: (_, _) => const SizedBox.shrink(),
            onTopic: (_, _) {},
            onUpgrade: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(ClassroomDetailPage)),
      );
      final join = find.byKey(const ValueKey('joinLive-90'));
      expect(repository.weekCalls, 1);
      expect(repository.joinCalls, 0);
      expect(find.text(l.classroomLiveSessions), findsOneWidget);
      await tester.ensureVisible(join);
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(join).onPressed, isNotNull);
      await tester.tap(join);
      await tester.tap(join);
      await tester.pump();
      expect(repository.joinCalls, 1);
      expect(tester.widget<FilledButton>(join).onPressed, isNull);
      repository.pending.complete(
        const Result.success(
          LiveSessionJoinResult(
            activityId: 90,
            meetingUrl: 'https://meet.example.com/authorized',
            attendanceStatus: 'LATE',
            studyMinutes: 60,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(repository.weekCalls, 2);
      expect(launchedUrls, ['https://meet.example.com/authorized']);
      expect(find.text(l.classroomStudyMinutes(60)), findsOneWidget);
      expect(find.text(l.classroomAttendanceLate), findsOneWidget);
      expect(tester.widget<FilledButton>(join).onPressed, isNotNull);
      await tester.tap(join);
      await tester.pumpAndSettle();
      expect(repository.joinCalls, 2);
      expect(repository.weekCalls, 3);
      expect(launchedUrls, [
        'https://meet.example.com/authorized',
        'https://meet.example.com/authorized',
      ]);
      expect(find.text(l.classroomStudyMinutes(60)), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

final class _PendingLiveRepository extends ClassroomFake {
  final pending = Completer<Result<LiveSessionJoinResult>>();
  int joinCalls = 0;
  int weekCalls = 0;

  @override
  Future<Result<List<CourseWeekDetail>>> weekDetails(int courseId) {
    weekCalls++;
    return super.weekDetails(courseId);
  }

  @override
  Future<Result<LiveSessionJoinResult>> joinLiveSession(
    int courseId,
    int activityId,
  ) {
    joinCalls++;
    expect(courseId, 10);
    expect(activityId, 90);
    return pending.future;
  }
}
