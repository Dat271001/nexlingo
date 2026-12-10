import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/domain/use_cases/classroom_use_cases.dart';
import 'package:nexlingo/features/classroom/presentation/pages/classroom_pages.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../app/router/navigation_capture.dart';
import 'classroom_fixtures.dart';

const _networkFailure = AppFailure(
  code: AppErrorCode.unknown,
  message: 'Schedule unavailable',
);

List<CourseWeekDetail> _schedule({String status = 'LIVE_NOW'}) => [
  CourseWeekDetail(
    id: 1,
    courseId: 10,
    weekNumber: 1,
    title: 'Speaking week',
    activities: [
      CourseWeekActivity(
        id: 90,
        dayOfWeek: 1,
        sortOrder: 0,
        activityType: 'LIVE_SESSION',
        title: 'English conversation with your teacher',
        liveStatus: status,
        exactStartsAt: DateTime.utc(2026, 11, 16, 12),
      ),
      CourseWeekActivity(
        id: 91,
        dayOfWeek: 1,
        sortOrder: 1,
        activityType: 'MATERIAL',
        title: 'Conversation notes',
      ),
    ],
  ),
];

Future<GlobalKey> _mount(
  WidgetTester tester,
  _ScheduleRepository repository, {
  double width = 390,
  double scale = 1,
  String language = 'vi',
  bool dark = false,
}) async {
  tester.view.physicalSize = Size(width, 900);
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
      home: ClassroomDetailPage(
        useCases: ClassroomUseCases(repository),
        courseId: 10,
        assignmentsBuilder: (_, _) => const Text('Assignments content'),
        onTopic: (_, _) {},
        onUpgrade: () {},
      ),
    ),
  );
  await tester.pump();
  return boundary;
}

AppLocalizations _l(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(ClassroomDetailPage)));

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));

  testWidgets('nearest upcoming lesson and separate newest-first history', (
    tester,
  ) async {
    CourseWeekActivity lesson(int id, String status, int day) =>
        CourseWeekActivity(
          id: id,
          dayOfWeek: 1,
          sortOrder: id,
          activityType: 'LIVE_SESSION',
          title: 'Lesson $id',
          liveStatus: status,
          exactStartsAt: DateTime.utc(2026, 12, day),
        );
    final repository = _ScheduleRepository()
      ..weeks = [
        CourseWeekDetail(
          id: 1,
          courseId: 10,
          weekNumber: 1,
          title: 'Week',
          activities: [
            lesson(1, 'UPCOMING', 25),
            lesson(2, 'COMPLETED', 4),
            lesson(3, 'UPCOMING', 12),
            lesson(4, 'CANCELLED', 5),
          ],
        ),
      ];
    await _mount(tester, repository);
    await tester.pumpAndSettle();
    expect(find.text('Lesson 3'), findsOneWidget);
    for (final id in [1, 2, 4]) {
      expect(find.text('Lesson $id'), findsNothing);
    }
    await tester.tap(find.byKey(const ValueKey('liveSessionsHistory')));
    await tester.pumpAndSettle();
    final history = find.byKey(const ValueKey('liveSessionsHistoryList'));
    expect(
      find.descendant(of: history, matching: find.text('Lesson 4')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: history, matching: find.text('Lesson 2')),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.text('Lesson 4')).dy,
      lessThan(tester.getTopLeft(find.text('Lesson 2')).dy),
    );
    expect(repository.weekCalls, 1);
    expect(repository.joinCalls, 0);
    expect(tester.takeException(), isNull);
  });

  for (final (width, scale, language, dark, empty) in [
    (390.0, 1.0, 'vi', false, false),
    (390.0, 1.0, 'vi', false, true),
    (320.0, 2.0, 'vi', false, false),
    (320.0, 2.0, 'vi', false, true),
    (768.0, 1.0, 'en', true, true),
  ]) {
    testWidgets('online lessons fit $width/$scale/$language/$dark/$empty', (
      tester,
    ) async {
      final repository = _ScheduleRepository()
        ..weeks = empty ? [] : _schedule();
      final boundary = await _mount(
        tester,
        repository,
        width: width,
        scale: scale,
        language: language,
        dark: dark,
      );
      await tester.pumpAndSettle();
      final l = _l(tester);
      expect(repository.weekCalls, 1);
      expect(repository.joinCalls, 0);
      expect(find.text(l.classroomLiveSessions), findsOneWidget);
      expect(find.byKey(const ValueKey('refreshLiveSessions')), findsNothing);
      expect(find.byTooltip(l.classroomLiveSessionsRefresh), findsNothing);
      if (empty) {
        expect(find.byIcon(Icons.video_camera_front_outlined), findsNothing);
      }
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('courseLiveSessions')),
          matching: empty
              ? find.text(l.classroomNoUpcomingLiveSessions)
              : find.byKey(const ValueKey('joinLive-90')),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'course-live-$width-$scale-$language-$dark-$empty',
      );
      final outer = tester
          .state<NestedScrollViewState>(find.byType(NestedScrollView))
          .outerController;
      outer.jumpTo(outer.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(find.text('Assignments content'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Assignments content')).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.byType(TabBar)).dy),
      );
      expect(
        tester.getTopLeft(find.byType(TabBar)).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.byType(AppBar)).dy),
      );
      expect(tester.takeException(), isNull);
      if (scale > 1) {
        await captureNavigation(
          tester,
          boundary,
          'course-live-large-text-tabs',
        );
      }
    });
  }

  testWidgets('roadmap keeps non-live lessons without a duplicate join', (
    tester,
  ) async {
    final repository = _ScheduleRepository()
      ..weeks = [
        ..._schedule(),
        CourseWeekDetail(
          id: 2,
          courseId: 10,
          weekNumber: 2,
          title: 'Live-only week',
          activities: [
            CourseWeekActivity(
              id: 92,
              dayOfWeek: 1,
              sortOrder: 0,
              activityType: 'LIVE_SESSION',
              title: 'Second online lesson',
              liveStatus: 'UPCOMING',
            ),
          ],
        ),
      ];
    await _mount(tester, repository);
    await tester.pumpAndSettle();
    final tab = find.text(_l(tester).classroomSyllabus);
    await tester.ensureVisible(tab);
    await tester.tap(tab);
    await tester.pumpAndSettle();
    expect(find.text('Speaking week'), findsOneWidget);
    expect(find.text('Conversation notes'), findsOneWidget);
    expect(find.text('Live-only week'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(ListView),
        matching: find.byKey(const ValueKey('joinLive-90')),
      ),
      findsNothing,
    );
    tester
        .state<NestedScrollViewState>(find.byType(NestedScrollView))
        .outerController
        .jumpTo(0);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('joinLive-90')), findsOneWidget);
    expect(find.byKey(const ValueKey('joinLive-92')), findsNothing);
    expect(repository.weekCalls, 1);
    expect(repository.joinCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pending schedule is local, shared and not shown as empty', (
    tester,
  ) async {
    final response = Completer<Result<List<CourseWeekDetail>>>();
    final repository = _ScheduleRepository()..pending = response;
    await _mount(tester, repository);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('liveSessionsLoading')), findsOneWidget);
    expect(find.text(_l(tester).classroomNoUpcomingLiveSessions), findsNothing);
    expect(find.text('Assignments content'), findsOneWidget);
    final tab = find.text(_l(tester).classroomSyllabus);
    await tester.ensureVisible(tab);
    await tester.tap(tab);
    await tester.pump();
    expect(repository.weekCalls, 1);
    response.complete(const Result.success([]));
    await tester.pumpAndSettle();
    tester
        .state<NestedScrollViewState>(find.byType(NestedScrollView))
        .outerController
        .jumpTo(0);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('liveSessionsLoading')), findsNothing);
    expect(
      find.text(_l(tester).classroomNoUpcomingLiveSessions),
      findsOneWidget,
    );
  });

  testWidgets('failed schedule offers retry without claiming it is empty', (
    tester,
  ) async {
    final repository = _ScheduleRepository()
      ..result = const Result.failure(_networkFailure);
    await _mount(tester, repository);
    await tester.pumpAndSettle();
    expect(find.text(_l(tester).classroomNoUpcomingLiveSessions), findsNothing);
    expect(find.text('Assignments content'), findsOneWidget);
    repository.result = Result.success(_schedule());
    await tester.tap(find.text(_l(tester).vocabRetry));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('joinLive-90')), findsOneWidget);
    expect(repository.weekCalls, 2);
    expect(repository.joinCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('roadmap pull refresh retains lessons without a refresh button', (
    tester,
  ) async {
    final repository = _ScheduleRepository()..weeks = _schedule();
    await _mount(tester, repository);
    await tester.pumpAndSettle();
    final tab = find.text(_l(tester).classroomSyllabus);
    await tester.ensureVisible(tab);
    await tester.tap(tab);
    await tester.pumpAndSettle();
    final response = Completer<Result<List<CourseWeekDetail>>>();
    repository.pending = response;
    final refresh = tester.state<RefreshIndicatorState>(
      find.byType(RefreshIndicator),
    );
    unawaited(refresh.show());
    unawaited(refresh.show());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    final outer = tester
        .state<NestedScrollViewState>(find.byType(NestedScrollView))
        .outerController;
    outer.jumpTo(0);
    await tester.pump();
    expect(repository.weekCalls, 2);
    expect(find.byKey(const ValueKey('joinLive-90')), findsOneWidget);
    expect(find.byKey(const ValueKey('liveSessionsLoading')), findsNothing);
    expect(find.byKey(const ValueKey('refreshLiveSessions')), findsNothing);
    response.complete(const Result.failure(_networkFailure));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('joinLive-90')), findsOneWidget);
    expect(find.byKey(const ValueKey('refreshLiveSessions')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final (status, ended) in [
    ('LIVE_NOW', false),
    ('UPCOMING', false),
    ('COMPLETED', false),
    ('CANCELLED', false),
    ('LIVE_NOW', true),
  ]) {
    testWidgets('join eligibility remains backend-owned $status/$ended', (
      tester,
    ) async {
      final repository = _ScheduleRepository()
        ..weeks = _schedule(status: status);
      if (ended) {
        repository.courseResult = const Result.success(
          StudentCourse(
            id: 10,
            name: 'Ended course',
            active: false,
            status: 'ENDED',
          ),
        );
      }
      await _mount(tester, repository);
      await tester.pumpAndSettle();
      if (status == 'COMPLETED' || status == 'CANCELLED') {
        expect(find.byKey(const ValueKey('joinLive-90')), findsNothing);
        await tester.tap(find.byKey(const ValueKey('liveSessionsHistory')));
        await tester.pumpAndSettle();
      }
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('joinLive-90')))
            .onPressed,
        status == 'LIVE_NOW' && !ended ? isNotNull : isNull,
      );
      expect(repository.joinCalls, 0);
    });
  }

  testWidgets('denied course never reads protected schedule', (tester) async {
    final repository = _ScheduleRepository()
      ..courseResult = const Result.failure(
        AppFailure(
          code: AppErrorCode.unknown,
          message: 'Not enrolled',
          cause: ClassroomFailure(9007),
        ),
      );
    await _mount(tester, repository);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('courseLiveSessions')), findsNothing);
    expect(repository.weekCalls, 0);
    expect(repository.joinCalls, 0);
  });

  testWidgets('schedule access loss hides content and retry rechecks access', (
    tester,
  ) async {
    final repository = _ScheduleRepository()
      ..result = const Result.failure(
        AppFailure(
          code: AppErrorCode.unknown,
          message: 'Membership changed',
          cause: ClassroomFailure(9007),
        ),
      );
    await _mount(tester, repository);
    await tester.pumpAndSettle();
    expect(find.text('Assignments content'), findsNothing);
    expect(find.byKey(const ValueKey('courseLiveSessions')), findsNothing);
    repository.result = Result.success(_schedule());
    await tester.tap(find.text(_l(tester).vocabRetry));
    await tester.pumpAndSettle();
    expect(repository.weekCalls, 2);
    expect(find.byKey(const ValueKey('joinLive-90')), findsOneWidget);
    expect(find.text('Assignments content'), findsOneWidget);
  });
}

final class _ScheduleRepository extends ClassroomFake {
  int weekCalls = 0;
  int joinCalls = 0;
  Completer<Result<List<CourseWeekDetail>>>? pending;
  Result<List<CourseWeekDetail>>? result;

  @override
  Future<Result<List<CourseWeekDetail>>> weekDetails(int courseId) {
    expectSync(courseId, 10);
    weekCalls++;
    return pending?.future ?? Future.value(result ?? Result.success(weeks));
  }

  @override
  Future<Result<LiveSessionJoinResult>> joinLiveSession(
    int courseId,
    int activityId,
  ) {
    joinCalls++;
    return super.joinLiveSession(courseId, activityId);
  }
}
