import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/presentation/widgets/course_dashboard_widgets.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('catalog cards reserve equal slots at text scale $scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: SingleChildScrollView(
                child: SizedBox(
                  width: 320,
                  child: Column(
                    children: [
                      CatalogCourseItem(
                        busy: false,
                        onAction: () {},
                        item: const CourseCatalogItem(
                          course: AvailableCourse(id: 1, name: 'Short'),
                        ),
                      ),
                      CatalogCourseItem(
                        busy: false,
                        onAction: () {},
                        item: CourseCatalogItem(
                          course: AvailableCourse(
                            id: 2,
                            name: 'Long course title ' * 12,
                            description: 'Course description ' * 30,
                            teacherName: 'Teacher ' * 8,
                            cefrTarget: 'B2',
                            requiredPlan: 'PRO_MAX',
                            seatsLeft: 20,
                          ),
                          ctaAction: 'REQUEST_ENROLLMENT',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Course description'), findsNothing);
      final title = tester.widget<Text>(find.text('Long course title ' * 12));
      expect(title.maxLines, 1);
      expect(title.overflow, TextOverflow.ellipsis);
      expect(
        tester.getSize(find.byKey(const ValueKey('catalogCta-1'))),
        tester.getSize(find.byKey(const ValueKey('catalogCta-2'))),
      );
      if (scale == 1) {
        expect(
          tester.getSize(find.byKey(const ValueKey('catalogCta-1'))).height,
          lessThan(280),
        );
      }
      expect(tester.takeException(), isNull);
    });
  }
}
