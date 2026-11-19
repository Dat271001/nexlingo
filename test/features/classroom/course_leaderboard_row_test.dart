import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/presentation/widgets/course_leaderboard_row.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../app/router/navigation_capture.dart';

CourseLeaderboardEntry _entry(int rank, {String? name, bool viewer = false}) =>
    CourseLeaderboardEntry(
      rank: rank,
      studentId: rank + 10,
      displayName: name ?? 'Learner $rank',
      submittedCount: 5,
      totalAssignments: 8,
      studyMinutes: 120,
      leaderboardScore: 95.5,
      isCurrentViewer: viewer,
    );

Future<GlobalKey> _mount(
  WidgetTester tester, {
  required List<CourseLeaderboardEntry> entries,
  double width = 390,
  double scale = 1,
  bool dark = false,
  String language = 'vi',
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
              for (final entry in entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CourseLeaderboardRow(entry: entry),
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

Finder _row(int rank) => find.ancestor(
  of: find.text('#$rank'),
  matching: find.byType(CourseLeaderboardRow),
);

Icon _trophy(WidgetTester tester, int rank) => tester.widget<Icon>(
  find.descendant(
    of: _row(rank),
    matching: find.byIcon(Icons.emoji_events_rounded),
  ),
);

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));

  testWidgets('gold silver bronze follow backend rank, not row position', (
    tester,
  ) async {
    await _mount(
      tester,
      entries: [_entry(4), _entry(3), _entry(1), _entry(2), _entry(0)],
    );
    expect(find.byIcon(Icons.emoji_events_rounded), findsNWidgets(3));
    expect(_trophy(tester, 1).color, const Color(0xFF9C6A00));
    expect(_trophy(tester, 2).color, const Color(0xFF61758B));
    expect(_trophy(tester, 3).color, const Color(0xFF9F5C32));
    expect(
      tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data)
          .where((text) => text?.startsWith('#') == true),
      ['#4', '#3', '#1', '#2', '#0'],
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('sparse and tied ranks keep actual rank and metadata', (
    tester,
  ) async {
    await _mount(tester, entries: [_entry(2), _entry(2)]);
    expect(find.text('#2'), findsNWidgets(2));
    expect(find.text('#1'), findsNothing);
    expect(find.text('#3'), findsNothing);
    expect(find.byIcon(Icons.emoji_events_rounded), findsNWidgets(2));
    expect(find.text('95.5'), findsNWidgets(2));
    final l = AppLocalizations.of(
      tester.element(find.byType(CourseLeaderboardRow).first),
    );
    expect(
      find.text('5/8 \u00b7 ${l.classroomStudyMinutes(120)}'),
      findsNWidgets(2),
    );
  });

  testWidgets('current viewer has no extra emphasis for any rank', (
    tester,
  ) async {
    for (final rank in [1, 2, 3, 4]) {
      await _mount(tester, entries: [_entry(rank, viewer: true), _entry(rank)]);
      final cards = tester
          .widgetList<NexLingoCard>(find.byType(NexLingoCard))
          .toList();
      expect(cards[0].border, cards[1].border);
      expect(cards[0].color, cards[1].color);
      expect(cards[0].border?.width, 1);
    }
  });

  for (final (width, scale, language, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 2.0, 'vi', false),
    (768.0, 1.0, 'en', true),
  ]) {
    testWidgets('medal rows fit $width/$scale/$language/$dark', (tester) async {
      final boundary = await _mount(
        tester,
        entries: [
          _entry(1, name: 'Nguy\u1ec5n B\u1ea3o Ng\u1ecdc'),
          _entry(2, name: 'Tr\u1ea7n Ho\u00e0ng Minh Anh', viewer: true),
          _entry(3, name: 'Alexandra Elizabeth Montgomery-Wellington'),
          _entry(4, name: 'Learner with a very long display name'),
        ],
        width: width,
        scale: scale,
        dark: dark,
        language: language,
      );
      expect(tester.takeException(), isNull);
      await captureNavigation(
        tester,
        boundary,
        'leaderboard-medals-$width-$scale-$language-$dark',
      );
      await tester.ensureVisible(find.text('#4'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
