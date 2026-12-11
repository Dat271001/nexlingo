import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/classroom/data/dto/classroom_mapper.dart';
import 'package:nexlingo/features/classroom/domain/entities/classroom.dart';
import 'package:nexlingo/features/classroom/domain/use_cases/classroom_use_cases.dart';
import 'package:nexlingo/features/classroom/presentation/bloc/classroom_cubit.dart';
import 'package:nexlingo/features/classroom/presentation/pages/classroom_pages.dart';
import 'package:nexlingo/features/classroom/presentation/widgets/course_dashboard_widgets.dart';
import 'package:nexlingo/features/classroom/presentation/widgets/course_floating_chat.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_artistic_app_bar_background.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../app/router/navigation_capture.dart';
import 'classroom_fixtures.dart';

const _failure = AppFailure(code: AppErrorCode.unknown, message: 'Unavailable');
const _catalog = CourseCatalogItem(
  course: AvailableCourse(
    id: 20,
    name: 'Travel English',
    teacherName: 'Teacher Linh',
    cefrTarget: 'B1',
    description: 'Everyday English for travel and conversation.',
  ),
  ctaAction: 'REQUEST_ENROLLMENT',
);
const _request = EnrollmentRequestItem(
  id: 90,
  courseId: 20,
  courseName: 'Travel English',
  status: 'PENDING',
);

class _Fake extends ClassroomFake {
  _Fake() {
    classes = [];
    catalogItems = [_catalog];
  }
  int courseCalls = 0,
      requestCalls = 0,
      catalogCalls = 0,
      postCalls = 0,
      cancelCalls = 0;
  bool failCatalog = false, failRequests = false;
  Completer<Result<EnrollmentRequestItem>>? submitting;
  final catalogPages = <int>[];
  int pages = 1;

  @override
  Future<Result<ClassroomPage<StudentCourse>>> courses({int page = 0}) {
    courseCalls++;
    return super.courses(page: page);
  }

  @override
  Future<Result<ClassroomPage<CourseCatalogItem>>> catalog({
    int page = 0,
  }) async {
    catalogCalls++;
    catalogPages.add(page);
    if (failCatalog) return const Result.failure(_failure);
    return Result.success(
      ClassroomPage(
        items: page == 0
            ? catalogItems!
            : [
                const CourseCatalogItem(
                  course: AvailableCourse(id: 21, name: 'Next page course'),
                ),
              ],
        page: page,
        totalPages: pages,
        totalElements: catalogItems!.length + (pages > 1 ? 1 : 0),
      ),
    );
  }

  @override
  Future<Result<ClassroomPage<EnrollmentRequestItem>>> enrollmentRequests({
    String? status,
    int page = 0,
  }) {
    requestCalls++;
    if (failRequests) return Future.value(const Result.failure(_failure));
    return super.enrollmentRequests(status: status, page: page);
  }

  @override
  Future<Result<EnrollmentRequestItem>> requestEnrollment(
    int courseId, {
    String? message,
  }) async {
    postCalls++;
    final result =
        await (submitting?.future ??
            Future.value(
              const Result<EnrollmentRequestItem>.success(_request),
            ));
    if (result.isSuccess) requests = [result.dataOrNull!];
    return result;
  }

  @override
  Future<Result<void>> cancelEnrollmentRequest(int requestId) async {
    cancelCalls++;
    requests = [];
    return const Result.success(null);
  }
}

Future<GoRouter> _mount(
  WidgetTester tester,
  _Fake fake, {
  GlobalKey? boundary,
  double scale = 1,
  String language = 'en',
  bool dark = false,
  Widget? messagesAction,
  String initialLocation = '/classrooms',
}) async {
  final router = GoRouter(
    initialLocation: initialLocation,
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
        builder: (_, state) => ClassroomsPage(
          useCases: ClassroomUseCases(fake),
          messagesAction: messagesAction,
          collection: ClassroomLocations.collectionFromUri(state.uri),
          invalidation: state.extra is CourseDashboardInvalidation
              ? state.extra! as CourseDashboardInvalidation
              : null,
        ),
      ),
      GoRoute(
        path: '/classrooms/:id',
        builder: (_, state) => Scaffold(
          appBar: AppBar(),
          body: Text('Detail ${state.pathParameters['id']}'),
        ),
      ),
      GoRoute(
        path: '/premium',
        builder: (_, _) => const Scaffold(body: Text('Upgrade')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      theme: navigationCaptureTheme(dark ? AppTheme.dark() : AppTheme.light()),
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
  return router;
}

void _courseTestWidgets(String description, WidgetTesterCallback test) {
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
  tearDown(AppNotification.removeCurrent);
  setUpAll(loadNavigationCaptureFonts);

  testWidgets('reading detail and Back preserve catalog without refetch', (
    tester,
  ) async {
    final fake = _Fake();
    final router = await _mount(tester, fake);
    final card = find.byKey(const ValueKey('catalogCta-20'));
    await tester.scrollUntilVisible(
      card,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    final offset = position.pixels;
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, ClassroomLocations.catalogDetail(20));
    expect(find.text(_catalog.course.description!), findsOneWidget);
    expect(fake.postCalls, 0);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(position.pixels, offset);
    expect([fake.courseCalls, fake.catalogCalls, fake.requestCalls], [1, 1, 1]);
  });

  testWidgets('failed submission retains detail and allows deliberate retry', (
    tester,
  ) async {
    final fake = _Fake()..submitting = Completer();
    await _mount(tester, fake);
    final card = find.byKey(const ValueKey('catalogCta-20'));
    await tester.scrollUntilVisible(
      card,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
    final action = find.byKey(const Key('catalogDetailAction'));
    await tester.tap(action);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit request'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.widget<FilledButton>(action).onPressed, isNull);
    fake.submitting!.complete(const Result.failure(_failure));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('courseCatalogDetail')), findsOneWidget);
    expect(tester.widget<FilledButton>(action).onPressed, isNotNull);
    expect(fake.postCalls, 1);
    expect(fake.catalogCalls, 1);
    expect(tester.takeException(), isNull);
    AppNotification.removeCurrent();
  });

  testWidgets(
    'single discovery fills the viewport and opens detail before confirmation',
    (tester) async {
      tester.view.physicalSize = const Size(390, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final fake = _Fake();
      await _mount(tester, fake);
      final card = find.byKey(const ValueKey('catalogCta-20'));
      await tester.scrollUntilVisible(
        card,
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(card).width, closeTo(358, 1));
      expect(
        find.descendant(of: card, matching: find.byType(ButtonStyleButton)),
        findsNothing,
      );
      await tester.tap(find.text('Travel English'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('courseCatalogDetail')), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(fake.catalogCalls, 1);
      expect(fake.courseCalls, 1);
      expect(fake.postCalls, 0);
      await tester.tap(find.byKey(const Key('catalogDetailAction')));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(fake.postCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  _courseTestWidgets(
    'legacy discovery entry opens the branded course overview',
    (tester) async {
      tester.view.physicalSize = const Size(390, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final boundary = GlobalKey();
      final fake = _Fake()
        ..catalogItems = const [
          CourseCatalogItem(
            course: AvailableCourse(
              id: 10,
              name: 'Khóa học B1',
              teacherName: 'Thầy John Smith',
              cefrTarget: 'B1',
              requiredPlan: 'PRO_MAX',
              seatsLeft: 29,
              requestId: 501,
            ),
            ctaAction: 'VIEW_REQUEST',
            ctaLabel: 'Yêu cầu đang chờ duyệt',
          ),
        ];
      await _mount(
        tester,
        fake,
        boundary: boundary,
        language: 'vi',
        initialLocation: ClassroomLocations.explore,
        messagesAction: IconButton.filled(
          onPressed: () {},
          icon: const Icon(Icons.chat_bubble_rounded),
        ),
      );
      expect(find.text('Khóa học của tôi'), findsOneWidget);
      expect(find.byType(CourseDashboardIntro), findsOneWidget);
      expect(find.byType(NexLingoArtisticAppBarBackground), findsOneWidget);
      expect(
        tester.widget<AppBar>(find.byType(AppBar)).toolbarHeight,
        isNot(72),
      );
      expect(find.byType(CourseDashboardStats), findsOneWidget);
      expect(find.byType(NexLingoCard), findsOneWidget);
      expect(find.byType(CourseFloatingChat), findsOneWidget);
      expect(fake.courseCalls, 1);
      expect(fake.requestCalls, 1);
      expect(fake.catalogCalls, 1);
      expect(tester.takeException(), isNull);
      await captureNavigation(tester, boundary, 'courses-legacy-entry-390');
    },
  );

  test(
    'catalog see-all has an explicit collection URL, separate from entry',
    () {
      expect(
        ClassroomLocations.collectionFromUri(
          Uri.parse(ClassroomLocations.explore),
        ),
        isNull,
      );
      expect(
        ClassroomLocations.collectionFromUri(
          Uri.parse(ClassroomLocations.collection(ClassroomCollection.catalog)),
        ),
        ClassroomCollection.catalog,
      );
    },
  );

  testWidgets(
    'summary uses actual catalog totals and navigates to collections',
    (tester) async {
      final fake = _Fake()..pages = 2;
      final router = await _mount(tester, fake);
      final summary = find.byType(CourseDashboardStats);
      expect(
        find.descendant(of: summary, matching: find.text('2')),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(of: summary, matching: find.text('Explore')),
      );
      await tester.pumpAndSettle();
      expect(router.state.uri.queryParameters['view'], 'catalog');
      expect(fake.catalogPages, [0, 0]);
    },
  );

  test(
    'post-mutation refresh waits for an older read before fetching fresh state',
    () async {
      final oldRead = Completer<Result<ClassroomPage<int>>>();
      var reads = 0;
      final cubit = ClassroomListCubit<int>((page) {
        reads++;
        return reads == 1
            ? oldRead.future
            : Future.value(Result.success(classroomPage([2])));
      });
      final initial = cubit.load();
      cubit.upsert(30, (item) => item == 30);
      final emitted = <List<int>>[];
      final subscription = cubit.stream.listen(
        (state) => emitted.add(state.items),
      );
      final refresh = cubit.refreshAfterCurrent();
      expect(reads, 1);
      oldRead.complete(Result.success(classroomPage([1])));
      await Future.wait([initial, refresh]);
      expect(reads, 2);
      expect(cubit.state.items, [2]);
      expect(emitted.any((items) => items.contains(1)), isFalse);
      cubit.upsert(3, (item) => item == 3);
      cubit.upsert(20, (item) => item == 2);
      expect(cubit.state.items, [20, 3]);
      expect(cubit.state.loaded, isTrue);
      await subscription.cancel();
      await cubit.close();
    },
  );

  test('an accepted mutation never suppresses a later access denial', () async {
    final result = Completer<Result<ClassroomPage<int>>>();
    final cubit = ClassroomListCubit<int>((_) => result.future);
    final loading = cubit.load();
    cubit.upsert(30, (item) => item == 30);
    result.complete(
      const Result.failure(
        AppFailure(
          code: AppErrorCode.unauthorized,
          message: 'Denied',
          cause: ClassroomFailure(9007),
        ),
      ),
    );
    await loading;
    expect(cubit.state.items, isEmpty);
    expect(cubit.state.failure, isNotNull);
    await cubit.close();
  });

  for (final (width, scale, language, dark) in [
    (390.0, 1.0, 'vi', false),
    (320.0, 2.0, 'vi', false),
    (320.0, 2.0, 'en', true),
  ]) {
    _courseTestWidgets(
      'adaptive sections render cleanly $width/$scale/$language',
      (tester) async {
        tester.view.physicalSize = Size(width, 850);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final boundary = GlobalKey();
        final fake = _Fake()
          ..classes = [courseFixture]
          ..requests = [_request]
          ..catalogItems = const [
            CourseCatalogItem(
              course: AvailableCourse(
                id: 40,
                name: 'Business English',
                teacherName: 'Teacher An',
                cefrTarget: 'B2',
                requiredPlan: 'PRO_MAX',
                description:
                    'English for clear, confident conversations at work.',
              ),
              ctaAction: 'UPGRADE_PLAN',
            ),
          ];
        await _mount(
          tester,
          fake,
          boundary: boundary,
          scale: scale,
          language: language,
          dark: dark,
          messagesAction: IconButton.filled(
            onPressed: () {},
            icon: const Icon(Icons.chat_bubble_outline_rounded),
          ),
        );
        expect(find.byType(TabBar), findsNothing);
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          boundary,
          'courses-mixed-$width-$scale-$language',
        );
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('availableCourse-40')),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await captureNavigation(
          tester,
          boundary,
          'courses-discovery-$width-$scale-$language',
        );
        final cta = find.byKey(const ValueKey('catalogCta-40'));
        await tester.ensureVisible(cta);
        await tester.pumpAndSettle();
        final handle = find.byKey(const Key('courseChatDragHandle'));
        // The action is now the whole card, not a small trailing button.
        expect(tester.getRect(handle).contains(tester.getCenter(cta)), isFalse);
        await tester.drag(handle, Offset(-width, 0));
        await tester.pumpAndSettle();
        expect(tester.getRect(handle).contains(tester.getCenter(cta)), isFalse);
      },
    );
  }

  testWidgets(
    'Courses preserves chat position when the system keyboard opens and closes',
    (tester) async {
      await _mount(
        tester,
        _Fake(),
        messagesAction: IconButton(
          onPressed: () {},
          icon: const Icon(Icons.chat),
        ),
      );
      final handle = find.byKey(const Key('courseChatDragHandle'));
      await tester.drag(handle, const Offset(-900, -160));
      await tester.pumpAndSettle();
      final before = tester.getRect(handle);
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(find.byType(CourseFloatingChat), findsOneWidget);
      expect(handle, findsNothing);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(tester.getRect(handle), before);
    },
  );

  test('enrolled mapper preserves only supplied course artwork', () {
    final course = ClassroomMapper.course({
      'id': 5,
      'name': 'English',
      'isActive': true,
      'thumbnailUrl': 'https://example.com/real.png',
    });
    expect(course.thumbnailUrl, 'https://example.com/real.png');
    expect(
      ClassroomMapper.course({
        'id': 6,
        'name': 'Other',
        'isActive': true,
      }).thumbnailUrl,
      isNull,
    );
  });

  testWidgets(
    'no enrollment retains its empty section and course discovery without tabs',
    (tester) async {
      final fake = _Fake();
      await _mount(tester, fake);
      expect(
        find.widgetWithText(CourseSectionHeading, 'Enrolled courses'),
        findsOneWidget,
      );
      expect(find.text('Enrollment requests'), findsNothing);
      expect(find.byType(TabBar), findsNothing);
      await tester.scrollUntilVisible(
        find.byType(CatalogCourseItem),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byType(CatalogCourseItem), findsOneWidget);
      expect(fake.catalogPages, [0]);
      expect(fake.courseCalls, 1);
      expect(fake.requestCalls, 1);
    },
  );

  testWidgets(
    'active course, pending request and decision history retain real data',
    (tester) async {
      final fake = _Fake()
        ..classes = [courseFixture]
        ..requests = [
          const EnrollmentRequestItem(
            id: 89,
            courseId: 30,
            courseName: 'Earlier decision',
            status: 'REJECTED',
            decisionNote: 'Server decision',
          ),
          _request,
        ];
      final router = await _mount(tester, fake);
      expect(find.byType(EnrolledCourseItem), findsOneWidget);
      expect(find.text('Nguyen Minh Anh'), findsNothing);
      expect(find.text('Teacher: Nguyen Minh Anh'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.byType(CatalogCourseItem), findsNothing);
      expect(find.byType(EnrollmentRequestRow), findsNothing);
      await tester.tap(find.byKey(const Key('courseRequestsAction')));
      await tester.pumpAndSettle();
      final request = find.byKey(const ValueKey('enrollmentRequest-90'));
      await tester.tap(request);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('enrollmentRequestDetails-90')),
        findsOneWidget,
      );
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Earlier decision'), findsOneWidget);
      await tester.tap(find.text('Earlier decision'));
      await tester.pumpAndSettle();
      expect(find.text('Server decision'), findsOneWidget);
      expect(fake.postCalls, 0);
    },
  );

  _courseTestWidgets(
    'several active courses retain backend order and open individually',
    (tester) async {
      tester.view.physicalSize = const Size(390, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final boundary = GlobalKey();
      final fake = _Fake()
        ..classes = [
          courseFixture,
          const StudentCourse(
            id: 22,
            name: 'Pronunciation IPA',
            teacherName: 'Emma Wilson',
            cefr: 'A2',
            active: true,
          ),
          const StudentCourse(
            id: 23,
            name: 'Business English',
            teacherName: 'Michael Brown',
            cefr: 'B2',
            active: true,
          ),
        ];
      final router = await _mount(tester, fake, boundary: boundary);
      expect(find.byType(EnrolledCourseItem), findsNWidgets(2));
      expect(
        find.descendant(
          of: find.byType(CourseDashboardStats),
          matching: find.text('3'),
        ),
        findsOneWidget,
      );
      final preview = find.byKey(const ValueKey('enrolledPreview'));
      await tester.ensureVisible(preview);
      await tester.drag(preview, const Offset(-350, 0));
      await tester.pumpAndSettle();
      final second = find.byKey(const ValueKey('enrolledCourse-22'));
      await captureNavigation(tester, boundary, 'courses-several-active-390');
      await tester.tap(
        find.descendant(of: second, matching: find.text('Pronunciation IPA')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Detail 22'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      final seeAll = find.descendant(
        of: find.widgetWithText(CourseSectionHeading, 'Enrolled courses'),
        matching: find.byType(TextButton),
      );
      final dashboard = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      dashboard.jumpTo(0);
      await tester.pumpAndSettle();
      await tester.ensureVisible(seeAll);
      await tester.tap(seeAll);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Business English'), 180);
      await tester.tap(find.text('Business English'));
      await tester.pumpAndSettle();
      expect(find.text('Detail 23'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'pending-only learner keeps the enrolled section with an empty state',
    (tester) async {
      await _mount(tester, _Fake()..requests = [_request]);
      expect(
        find.widgetWithText(CourseSectionHeading, 'Enrolled courses'),
        findsOneWidget,
      );
      expect(find.byType(CourseDashboardIntro), findsOneWidget);
      expect(find.byKey(const Key('courseRequestsAction')), findsOneWidget);
      expect(find.byType(EnrollmentRequestRow), findsNothing);
    },
  );

  testWidgets(
    'partial catalog failure retains enrolled courses and request access; retry is independent',
    (tester) async {
      final fake = _Fake()
        ..classes = [courseFixture]
        ..requests = [_request]
        ..failCatalog = true;
      await _mount(tester, fake);
      expect(find.byType(EnrolledCourseItem), findsOneWidget);
      expect(find.byKey(const Key('courseRequestsAction')), findsOneWidget);
      expect(find.byType(EnrollmentRequestRow), findsNothing);
      fake.failCatalog = false;
      await tester.scrollUntilVisible(
        find.widgetWithText(TextButton, 'Try again'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Try again'), findsWidgets);
      final retry = find.widgetWithText(TextButton, 'Try again').last;
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(fake.courseCalls, 1);
      expect(fake.requestCalls, 1);
      expect(fake.catalogCalls, 2);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('request failure does not block course discovery', (
    tester,
  ) async {
    await _mount(tester, _Fake()..failRequests = true);
    await tester.scrollUntilVisible(
      find.byType(CatalogCourseItem),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(CatalogCourseItem), findsOneWidget);
    expect(find.byKey(const ValueKey('catalogCta-20')), findsOneWidget);
  });

  testWidgets(
    'accepted enrollment and cancellation refresh related datasets only',
    (tester) async {
      final fake = _Fake()..submitting = Completer();
      await _mount(tester, fake);
      final cta = find.byKey(const ValueKey('catalogCta-20'));
      await tester.scrollUntilVisible(
        cta.hitTestable(),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(cta);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('catalogDetailAction')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit request'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(fake.postCalls, 1);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('catalogDetailAction')))
            .onPressed,
        isNull,
      );
      fake.submitting!.complete(const Result.success(_request));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('courseCatalogDetail')), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(fake.courseCalls, 1);
      expect(fake.catalogCalls, 2);
      expect(fake.requestCalls, 2);
      expect(find.byType(CatalogCourseItem), findsNothing);
      await tester.tap(find.byKey(const Key('courseRequestsAction')));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(EnrollmentRequestRow));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel request'));
      await tester.pumpAndSettle();
      expect(fake.cancelCalls, 1);
      expect(fake.courseCalls, 1);
      expect(find.byType(EnrollmentRequestRow), findsNothing);
      final context = tester.element(find.byType(ClassroomsPage).last);
      GoRouter.of(context).pop();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byType(CatalogCourseItem),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byType(CatalogCourseItem), findsOneWidget);
      expect(tester.takeException(), isNull);
      AppNotification.removeCurrent();
    },
  );

  testWidgets(
    'see all catalog paginates lazily, Back retains main scroll and avoids read-only refetch',
    (tester) async {
      final fake = _Fake()..pages = 2;
      final router = await _mount(tester, fake);
      final heading = find.widgetWithText(
        CourseSectionHeading,
        'Explore courses',
      );
      final seeAll = find.descendant(
        of: heading,
        matching: find.byType(TextButton),
      );
      final scroll = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      await tester.ensureVisible(seeAll);
      final before = scroll.pixels;
      await tester.tap(seeAll);
      await tester.pumpAndSettle();
      expect(fake.catalogPages, [0, 0]);
      await tester.scrollUntilVisible(find.text('Load more'), 300);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Load more'));
      await tester.pumpAndSettle();
      expect(fake.catalogPages, [0, 0, 1]);
      expect(find.text('Next page course'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(fake.catalogPages, [0, 0, 1]);
      expect(scroll.pixels, before);
      expect(find.byType(TabBar), findsNothing);
    },
  );

  testWidgets('warm refresh preserves scroll and content when catalog fails', (
    tester,
  ) async {
    final fake = _Fake()
      ..catalogItems = List.generate(
        8,
        (i) => CourseCatalogItem(
          course: AvailableCourse(
            id: 100 + i,
            name: 'Course $i',
            description: 'Real description. ' * 12,
          ),
        ),
      );
    await _mount(tester, fake);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -250));
    await tester.pumpAndSettle();
    final scroll = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    final before = scroll.pixels;
    fake.failCatalog = true;
    final refresh = tester.widget<RefreshIndicator>(
      find.byType(RefreshIndicator),
    );
    await refresh.onRefresh();
    await tester.pumpAndSettle();
    expect(find.byType(CatalogCourseItem), findsWidgets);
    expect(scroll.pixels, closeTo(before, .01));
    expect(tester.takeException(), isNull);
  });
}
