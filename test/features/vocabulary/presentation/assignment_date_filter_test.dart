import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';
import 'package:nexlingo/features/vocabulary/domain/use_cases/read_assignment_page.dart';
import 'package:nexlingo/features/vocabulary/presentation/pages/round_catalog_pages.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../../app/router/navigation_capture.dart';
import '../round_fixtures.dart';

class _Assignments extends RoundFake {
  int courseReads = 0;

  @override
  Future<Result<VocabPage<WordAssignment>>> courseAssignments(
    int courseId, {
    int page = 0,
  }) async {
    courseReads++;
    return Result.success(
      VocabPage(
        items: [
          for (var day = 2; day <= 5; day++)
            WordAssignment(
              id: day,
              courseId: courseId,
              title: 'Task $day',
              moduleType: 'READING',
              deadlineAt: day == 5 ? null : DateTime(2026, 11, day, 23, 59),
              submissionStatus: day == 3 ? 'GRADED' : null,
            ),
        ],
        page: 0,
        totalPages: 1,
        totalElements: 4,
      ),
    );
  }
}

Future<void> _inputRange(WidgetTester tester) async {
  final context = tester.element(find.byType(DateRangePickerDialog));
  final localizations = MaterialLocalizations.of(context);
  await tester.tap(find.byTooltip(localizations.inputDateModeButtonLabel));
  await tester.pumpAndSettle();
  final fields = find.byType(TextField);
  expect(fields, findsNWidgets(2));
  await tester.enterText(fields.at(0), '11/02/2026');
  await tester.enterText(fields.at(1), '11/03/2026');
  await tester.tap(find.text(localizations.okButtonLabel));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));

  for (final (width, scale, dark) in [
    (390.0, 1.0, false),
    (320.0, 1.6, false),
    (768.0, 1.0, true),
  ]) {
    testWidgets(
      'deadline picker applies, reopens, cancels and clears $width/$scale/$dark',
      (tester) async {
        tester.view.physicalSize = Size(width, 850);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = _Assignments();
        final boundary = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: navigationCaptureTheme(
              dark ? AppTheme.dark() : AppTheme.light(),
              force: true,
            ),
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
              body: WordAssignmentsPage(
                repository: repo,
                courseId: 10,
                embedded: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final date = find.byKey(const Key('assignmentDatePicker'));
        final status = find.byKey(const Key('assignmentStatusMenu'));
        expect(
          tester.getCenter(date).dy,
          closeTo(tester.getCenter(status).dy, 1),
        );
        expect(tester.getSize(date).height, greaterThanOrEqualTo(48));
        await tester.ensureVisible(date);
        await tester.tap(date);
        await tester.pumpAndSettle();
        expect(find.byType(DateRangePickerDialog), findsOneWidget);
        await captureNavigation(
          tester,
          boundary,
          'date-picker-$width-$scale-$dark',
        );
        await _inputRange(tester);
        expect(find.byType(DateRangePickerDialog), findsNothing);
        expect(find.text('Task 2'), findsOneWidget);
        expect(find.text('Task 3'), findsOneWidget);
        expect(find.text('Task 4'), findsNothing);
        expect(find.text('Task 5'), findsNothing);
        await captureNavigation(
          tester,
          boundary,
          'date-selected-$width-$scale-$dark',
        );
        await tester.ensureVisible(date);
        await tester.tap(date);
        await tester.pumpAndSettle();
        final dialog = tester.widget<DateRangePickerDialog>(
          find.byType(DateRangePickerDialog),
        );
        expect(
          dialog.initialDateRange,
          DateTimeRange(
            start: DateTime(2026, 11, 2),
            end: DateTime(2026, 11, 3),
          ),
        );
        final reads = repo.courseReads;
        Navigator.of(tester.element(find.byType(DateRangePickerDialog))).pop();
        await tester.pumpAndSettle();
        expect(repo.courseReads, reads);

        await tester.ensureVisible(status);
        await tester.tap(status);
        await tester.pumpAndSettle();
        final l = AppLocalizations.of(
          tester.element(find.byType(WordAssignmentsPage)),
        );
        await tester.tap(
          find.widgetWithText(
            PopupMenuItem<AssignmentStatusFilter>,
            l.roundGraded,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Task 2'), findsNothing);
        expect(find.text('Task 3'), findsOneWidget);
        final clear = find.byKey(const Key('assignmentClearDates'));
        await tester.ensureVisible(clear);
        await tester.tap(clear);
        await tester.pumpAndSettle();
        expect(clear, findsNothing);
        expect(find.text('Task 3'), findsOneWidget);
        expect(find.text('Task 2'), findsNothing);
        await tester.ensureVisible(status);
        await tester.tap(status);
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(
            PopupMenuItem<AssignmentStatusFilter>,
            l.roundAll,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Task 2'), findsOneWidget);
        expect(find.text('Task 5'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
