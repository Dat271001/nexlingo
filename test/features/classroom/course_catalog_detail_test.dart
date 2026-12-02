import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/presentation/pages/course_catalog_detail_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

void main() {
  for (final (width, scale, dark) in [
    (320.0, 2.0, false),
    (390.0, 1.0, false),
    (840.0, 1.6, true),
  ]) {
    testWidgets(
      'catalog detail full description and action fit $width/$scale/$dark',
      (tester) async {
        tester.view.physicalSize = Size(width, 850);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final description = List.filled(
          10,
          'Real course information from the catalog.',
        ).join('\n\n');
        var taps = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? AppTheme.dark() : AppTheme.light(),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MediaQuery(
              data: MediaQueryData(
                size: Size(width, 850),
                textScaler: TextScaler.linear(scale),
              ),
              child: CourseCatalogDetailPage(
                item: CourseCatalogItem(
                  course: AvailableCourse(
                    id: 1,
                    name:
                        'English communication for travel and everyday conversations',
                    description: description,
                    teacherName: 'Teacher Alexandra',
                    cefrTarget: 'B1',
                    startDate: DateTime(2026, 12, 10),
                    endDate: DateTime(2027, 3, 10),
                    seatsLeft: 4,
                  ),
                  ctaAction: 'REQUEST_ENROLLMENT',
                ),
                busy: false,
                onAction: () => taps++,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<SelectableText>(find.byType(SelectableText)).data,
          description,
        );
        final button = find.byKey(const Key('catalogDetailAction'));
        expect(button.hitTestable(), findsOneWidget);
        await tester.tap(button);
        expect(taps, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
