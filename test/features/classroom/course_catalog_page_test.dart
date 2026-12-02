import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/domain/use_cases/classroom_use_cases.dart';
import 'package:nexlingo/features/classroom/presentation/pages/classroom_pages.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/app_network_image.dart';

import '../../app/router/navigation_capture.dart';
import 'classroom_fixtures.dart';

class _CatalogFake extends ClassroomFake {
  int enrollCalls = 0, availableCalls = 0;
  Completer<Result<EnrollmentRequestItem>>? pendingEnrollment;
  @override
  Future<Result<List<AvailableCourse>>> availableCourses() async {
    availableCalls++;
    return super.availableCourses();
  }

  @override
  Future<Result<EnrollmentRequestItem>> requestEnrollment(
    int courseId, {
    String? message,
  }) {
    enrollCalls++;
    return pendingEnrollment?.future ??
        super.requestEnrollment(courseId, message: message);
  }
}

void main() {
  tearDown(AppNotification.removeCurrent);
  setUpAll(loadNavigationCaptureFonts);
  for (final action in [
    'REQUEST_ENROLLMENT',
    'VIEW_REQUEST',
    'UPGRADE_PLAN',
    'NOT_AVAILABLE',
    'FUTURE_ACTION',
  ]) {
    testWidgets('BASIC discovery obeys backend action $action', (tester) async {
      final fake = _CatalogFake()
        ..pendingEnrollment = Completer()
        ..catalogItems = [
          CourseCatalogItem(
            course: const AvailableCourse(
              id: 10,
              name: 'Real catalog course',
              requiredPlan: 'PRO_MAX',
              full: true,
              canRequest: false,
              requestStatus: 'WAITLISTED',
              requestId: 501,
            ),
            planEligible: false,
            ctaAction: action,
            ctaLabel: 'Backend CTA',
          ),
        ]
        ..requests = [
          const EnrollmentRequestItem(
            id: 501,
            courseId: 10,
            courseName: 'Real catalog course',
            status: 'WAITLISTED',
          ),
        ];
      final key = GlobalKey();
      final router = GoRouter(
        initialLocation: '/classrooms',
        routes: [
          GoRoute(
            path: '/classrooms/catalog/:courseId',
            builder: (_, state) {
              final preview = state.extra! as CourseCatalogPreview;
              return ClassroomsPage(
                useCases: ClassroomUseCases(fake),
                catalogPreview: preview.item,
                invalidation: preview.changes,
              );
            },
          ),
          GoRoute(
            path: '/classrooms',
            builder: (_, _) => ClassroomsPage(
              useCases: ClassroomUseCases(fake),
              initialTab: 1,
            ),
          ),
          GoRoute(
            path: '/premium',
            builder: (_, _) =>
                const Scaffold(body: Text('Upgrade destination')),
          ),
        ],
      );
      addTearDown(router.dispose);
      tester.view.physicalSize = const Size(320, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          theme: navigationCaptureTheme(AppTheme.light()),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => RepaintBoundary(key: key, child: child!),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Real catalog course'), findsOneWidget);
      expect(find.byType(AppNetworkImage), findsNothing);
      expect(fake.availableCalls, 0);
      final card = find.byKey(const ValueKey('catalogCta-10'));
      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('courseCatalogDetail')), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(fake.enrollCalls, 0);
      final button = find.byKey(const Key('catalogDetailAction'));
      if (action == 'NOT_AVAILABLE' || action == 'FUTURE_ACTION') {
        expect(tester.widget<FilledButton>(button).onPressed, isNull);
      } else {
        await tester.tap(button);
        if (action == 'REQUEST_ENROLLMENT') {
          await tester.pumpAndSettle();
          expect(find.byType(BottomSheet), findsOneWidget);
          await tester.tap(find.text('Gửi yêu cầu'));
          await tester.pump(const Duration(milliseconds: 500));
          expect(fake.enrollCalls, 1);
          fake.pendingEnrollment!.complete(
            const Result.success(
              EnrollmentRequestItem(
                id: 501,
                courseId: 10,
                courseName: 'Real catalog course',
                status: 'WAITLISTED',
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(fake.enrollCalls, 1);
        } else if (action == 'UPGRADE_PLAN') {
          await tester.pumpAndSettle();
          expect(find.text('Upgrade destination'), findsOneWidget);
          expect(fake.enrollCalls, 0);
        } else {
          await tester.pumpAndSettle();
          expect(find.byType(BottomSheet), findsOneWidget);
          expect(find.text('Danh sách chờ'), findsWidgets);
          expect(fake.enrollCalls, 0);
        }
      }
      if (action == 'NOT_AVAILABLE') {
        await captureNavigation(tester, key, 'catalog-basic-320');
      }
      expect(tester.takeException(), isNull);
      AppNotification.removeCurrent();
      await tester.pumpWidget(const SizedBox());
    });
  }
}
