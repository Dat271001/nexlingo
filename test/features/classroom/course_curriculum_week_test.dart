import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/presentation/widgets/course_curriculum_week.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../app/router/navigation_capture.dart';

CourseWeekDetail _week({
  String title = 'Tu\u1ea7n 1',
  List<CourseWeekActivity>? activities,
}) => CourseWeekDetail(
  id: 1,
  courseId: 10,
  weekNumber: 1,
  title: title,
  activities:
      activities ??
      [
        CourseWeekActivity(
          id: 10,
          dayOfWeek: 1,
          sortOrder: 0,
          activityType: 'VOCABULARY',
          title: 'Travel and everyday conversations',
          note: 'Practise words and useful expressions for your next trip.',
          refId: 4,
          materialIds: const [7],
        ),
        CourseWeekActivity(
          id: 11,
          dayOfWeek: 2,
          sortOrder: 1,
          activityType: 'LISTENING',
          title: 'At the airport: asking for directions',
          hasAssignment: true,
          assignmentId: 20,
          effectiveDeadlineAt: DateTime.utc(2026, 11, 20, 16, 59),
        ),
      ],
);

Future<GlobalKey> _mount(
  WidgetTester tester, {
  required CourseWeekDetail week,
  String language = 'vi',
  double width = 390,
  double scale = 1,
  bool dark = false,
  ValueChanged<int>? onAssignment,
  ValueChanged<int>? onTopic,
  ValueChanged<int>? onMaterial,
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
      home: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              CourseCurriculumWeek(
                week: week,
                onAssignment: onAssignment ?? (_) {},
                onMaterial: onMaterial ?? (_) {},
                onTopic: onTopic ?? (_) {},
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return boundary;
}

AppLocalizations _l(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(CourseCurriculumWeek)));

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));

  for (final (language, title) in [
    ('vi', 'Tu\u1ea7n 1'),
    ('vi', 'Tu\u1ea7n 1: Giao ti\u1ebfp c\u01a1 b\u1ea3n'),
    ('vi', 'Tu\u1ea7n th\u1ee9 hai'),
    ('en', 'Week 1'),
    ('en', 'Week1 - Travel'),
  ]) {
    testWidgets('backend week title is not repeated $language/$title', (
      tester,
    ) async {
      await _mount(
        tester,
        week: _week(title: title),
        language: language,
      );
      final weekWord = _l(tester).classroomWeek.toLowerCase();
      final labels = tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data ?? '')
          .where((text) => text.toLowerCase().startsWith(weekWord));
      expect(labels, [title]);
      expect(find.text(title), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('descriptive title keeps week context and actual metadata', (
    tester,
  ) async {
    await _mount(
      tester,
      week: CourseWeekDetail(
        id: 1,
        courseId: 10,
        weekNumber: 1,
        title: 'Travel conversations',
        goal: 'Build confidence in everyday conversations.',
        startDate: DateTime(2026, 11, 16),
        endDate: DateTime(2026, 11, 22),
        activityCount: 100,
        activities: [
          ..._week().activities,
          CourseWeekActivity(
            id: 19,
            dayOfWeek: 3,
            sortOrder: 2,
            activityType: 'LIVE_SESSION',
            title: 'Separate online lesson',
          ),
        ],
      ),
    );
    expect(find.text('${_l(tester).classroomWeek} 1'), findsOneWidget);
    expect(find.text('Travel conversations'), findsOneWidget);
    expect(
      find.text('Build confidence in everyday conversations.'),
      findsOneWidget,
    );
    expect(find.text('16/11 - 22/11'), findsOneWidget);
    expect(find.text(_l(tester).classroomActivityCount(2)), findsOneWidget);
    expect(find.text('Separate online lesson'), findsNothing);
    expect(find.text('100'), findsNothing);
    expect(find.text('H\u1ea1n n\u1ed9p: 20/11/2026 23:59'), findsOneWidget);
  });

  testWidgets('activity actions retain the exact backend identifiers', (
    tester,
  ) async {
    int? assignment;
    int? topic;
    int? material;
    await _mount(
      tester,
      week: _week(),
      onAssignment: (id) => assignment = id,
      onTopic: (id) => topic = id,
      onMaterial: (id) => material = id,
    );
    await tester.tap(find.text(_l(tester).classroomRelatedTopics));
    await tester.tap(find.byTooltip(_l(tester).classroomAttachment));
    final assignmentAction = find.byKey(
      const ValueKey('openCurriculumAssignment-11'),
    );
    await tester.ensureVisible(assignmentAction);
    await tester.tap(assignmentAction);
    expect(topic, 4);
    expect(material, 7);
    expect(assignment, 20);
  });

  testWidgets('collapse and reopen keep the same assignment action', (
    tester,
  ) async {
    int? selected;
    await _mount(tester, week: _week(), onAssignment: (id) => selected = id);
    final header = find.text(_week().title);
    final action = find.byKey(const ValueKey('openCurriculumAssignment-11'));
    expect(action, findsOneWidget);
    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(action, findsNothing);
    await tester.tap(header);
    await tester.pumpAndSettle();
    await tester.ensureVisible(action);
    await tester.tap(action);
    expect(selected, 20);
  });

  testWidgets('missing assignment ID does not guess a navigation action', (
    tester,
  ) async {
    await _mount(
      tester,
      week: _week(
        activities: [
          CourseWeekActivity(
            id: 12,
            dayOfWeek: 1,
            sortOrder: 0,
            activityType: 'VOCABULARY',
            title: 'Waiting for the published assignment',
            hasAssignment: true,
            refId: 4,
          ),
          CourseWeekActivity(
            id: 13,
            dayOfWeek: 1,
            sortOrder: 1,
            activityType: 'MATERIAL',
            title: 'Course notes',
          ),
        ],
      ),
    );
    expect(find.text(_l(tester).classroomAssignmentComingSoon), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
    expect(find.text(_l(tester).classroomRelatedTopics), findsNothing);
    expect(find.text(_l(tester).roundDeadline), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final (width, scale, language, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 2.0, 'vi', false),
    (768.0, 1.0, 'en', true),
  ]) {
    testWidgets('curriculum fits $width/$scale/$language/$dark', (
      tester,
    ) async {
      final boundary = await _mount(
        tester,
        week: _week(
          title: language == 'vi'
              ? 'Tu\u1ea7n 1: Giao ti\u1ebfp v\u00e0 kh\u00e1m ph\u00e1'
              : 'Travel and everyday communication',
        ),
        width: width,
        scale: scale,
        language: language,
        dark: dark,
      );
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'curriculum-$width-$scale-$language-$dark',
      );
      final action = find.byKey(const ValueKey('openCurriculumAssignment-11'));
      await tester.ensureVisible(action);
      await tester.pumpAndSettle();
      expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
      if (scale > 1) {
        await captureNavigation(
          tester,
          boundary,
          'curriculum-large-text-actions',
        );
      }
    });
  }
}
