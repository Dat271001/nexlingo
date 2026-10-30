import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/notifications/domain/notification_target.dart';
import 'package:nexlingo/features/notifications/presentation/notification_cubit.dart';
import 'package:nexlingo/features/notifications/presentation/notification_navigation.dart';
import 'package:nexlingo/features/notifications/presentation/notification_page.dart';
import 'package:nexlingo/features/notifications/presentation/notification_widgets.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/word_assignment.dart';
import 'package:nexlingo/features/vocabulary/presentation/navigation/assignment_navigation.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';

import '../../app/router/navigation_capture.dart';
import '../../helpers/notification_test_support.dart';
import 'assignment_navigation_fake.dart';
import 'notification_fakes.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  setUpNotificationTests();
  late FakeNotificationRepository repo;
  late NotificationCubit cubit;
  setUp(() {
    repo = FakeNotificationRepository();
    cubit = NotificationCubit(repo)..bindAccount('a');
  });
  tearDown(() => cubit.close());

  Widget app(Widget child, {double scale = 1, bool detail = false}) =>
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: navigationCaptureTheme(AppTheme.light()),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => buildTestNotificationHost(
          context,
          child,
          textScaler: TextScaler.linear(scale),
        ),
        home: detail ? const Scaffold() : child,
        initialRoute: detail ? '/notifications' : '/',
        routes: {if (detail) '/notifications': (_) => child},
      );
  testWidgets('empty state has centered illustration and pull refresh', (
    tester,
  ) async {
    repo.items = [];
    repo.count = 0;
    await tester.pumpWidget(app(NotificationPage(cubit: cubit)));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có thông báo'), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsOneWidget);
    expect(find.byKey(const Key('notificationsReadAll')), findsNothing);
    expect(find.byKey(const Key('notificationsFilterAll')), findsNothing);
    expect(find.byIcon(Icons.notifications_paused_outlined), findsOneWidget);
    final empty = find.byKey(const Key('notificationsEmptyState'));
    final l = AppLocalizations.of(tester.element(empty));
    expect(find.text(l.notificationsEmptyBody), findsOneWidget);
    expect(
      tester.getRect(empty).center.dx,
      closeTo(
        tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
        1,
      ),
    );
  });
  testWidgets('unread filter is local and removes items after confirmed read', (
    tester,
  ) async {
    await tester.pumpWidget(app(NotificationPage(cubit: cubit)));
    await tester.pumpAndSettle();
    final calls = List<String>.of(repo.calls);
    await tester.tap(find.byKey(const Key('notificationsFilterUnread')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('notification-1-false')), findsOneWidget);
    expect(find.byKey(const ValueKey('notification-2-true')), findsNothing);
    expect(repo.calls, calls);
    await tester.tap(find.text('Practice reminder 1'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationItemTile), findsNothing);
    expect(find.byType(NotificationEmptyState), findsOneWidget);
    expect(find.byKey(const Key('notificationsFilterAll')), findsOneWidget);
    await tester.tap(find.byKey(const Key('notificationsFilterAll')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('notification-1-true')), findsOneWidget);
    expect(find.byKey(const ValueKey('notification-2-true')), findsOneWidget);
  });
  testWidgets(
    'unread filter keeps pagination when loaded page has no matches',
    (tester) async {
      repo.items = [notification(1, read: true)];
      repo.pages = 2;
      await tester.pumpWidget(app(NotificationPage(cubit: cubit)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('notificationsFilterUnread')));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationEmptyState), findsNothing);
      final more = find.byKey(const Key('notificationsLoadMore'));
      expect(more.hitTestable(), findsOneWidget);
      repo.items = [notification(2)];
      await tester.tap(more);
      await tester.pumpAndSettle();
      expect(repo.calls, contains('load:a:1'));
      expect(
        find.byKey(const ValueKey('notification-2-false')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('notification-1-true')), findsNothing);
      expect(find.byKey(const Key('notificationsLoadMore')), findsNothing);
    },
  );
  testWidgets('group headings use calendar dates and tolerate unknown dates', (
    tester,
  ) async {
    final now = DateTime(2026, 10, 21, 0, 5);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: Column(
            children: [
              NotificationDayHeading(date: now, now: now),
              NotificationDayHeading(
                date: DateTime(2026, 10, 20, 23, 59),
                now: now,
              ),
              NotificationDayHeading(date: null, now: now),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l = AppLocalizations.of(
      tester.element(find.byType(NotificationDayHeading).first),
    );
    expect(find.text(l.homeToday), findsOneWidget);
    expect(find.text(l.notificationsYesterday), findsOneWidget);
    expect(find.text(l.notificationsEarlier), findsOneWidget);
  });
  testWidgets('inbox retains primary app bar and flat unread rows', (
    tester,
  ) async {
    await tester.pumpWidget(app(NotificationPage(cubit: cubit)));
    await tester.pumpAndSettle();
    final bar = tester.element(find.byType(AppBar));
    final theme = Theme.of(bar);
    expect(theme.appBarTheme.backgroundColor, theme.colorScheme.primary);
    expect(
      find.byKey(const ValueKey('notificationUnreadDot-1')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('notificationUnreadDot-2')), findsNothing);
    final row = tester.widget<Material>(
      find.byKey(const ValueKey('notification-1-false')),
    );
    expect(row.shape, isNull);
    expect(
      tester.getSize(find.byType(NotificationItemTile).first).width,
      tester.view.physicalSize.width / tester.view.devicePixelRatio,
    );
    expect(find.byType(NotificationDayHeading), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byKey(const Key('notificationsMenu')),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('notificationsReadAll')), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('read-all menu is bounded and disabled when everything is read', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    repo.items = [notification(1, read: true)];
    repo.count = 0;
    final boundary = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: app(NotificationPage(cubit: cubit), scale: 2),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('notificationsMenu')));
    await tester.pumpAndSettle();
    final action = find.byKey(const Key('notificationsReadAll'));
    expect(tester.widget<PopupMenuItem<String>>(action).enabled, isFalse);
    expect(tester.getRect(action).right, lessThanOrEqualTo(320));
    expect(tester.takeException(), isNull);
    await captureNavigation(tester, boundary, 'notification-menu-large-text');
  });
  testWidgets('read/unread styles, read-all loading and successful update', (
    tester,
  ) async {
    await tester.pumpWidget(app(NotificationPage(cubit: cubit)));
    await tester.pumpAndSettle();
    final unread = tester.widget<Material>(
      find.byKey(const ValueKey('notification-1-false')),
    );
    final read = tester.widget<Material>(
      find.byKey(const ValueKey('notification-2-true')),
    );
    expect(unread.color, isNot(read.color));
    repo.pendingMutation = Completer();
    await tester.tap(find.byKey(const Key('notificationsMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('notificationsReadAll')));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester
          .widget<NotificationItemTile>(find.byType(NotificationItemTile).first)
          .onTap,
      isNull,
    );
    repo.pendingMutation!.complete(const Result.success(null));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('notification-1-true')), findsOneWidget);
  });
  testWidgets('mark-read failure is silent and retains unread item', (
    tester,
  ) async {
    repo.failMutation = true;
    await tester.pumpWidget(app(NotificationPage(cubit: cubit)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Practice reminder 1'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('notification-1-false')), findsOneWidget);
    expect(AppNotification.listenable.value, isNull);
    await tester.pumpWidget(const SizedBox());
    AppNotification.removeCurrent();
  });
  testWidgets('Home bell badge uses count and immediately opens inbox', (
    tester,
  ) async {
    var taps = 0;
    for (final count in [0, 1, 99, 100]) {
      repo.count = count;
      await cubit.refreshCount();
      await tester.pumpWidget(
        app(
          BlocProvider.value(
            value: cubit,
            child: Scaffold(body: NotificationBell(onPressed: () => taps++)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final bellSurface = tester.widget<Material>(
        find.descendant(
          of: find.byKey(const Key('homeNotifications')),
          matching: find.byType(Material),
        ),
      );
      expect(
        (bellSurface.shape! as OutlinedBorder).side.style,
        BorderStyle.none,
      );
      final badge = tester.widget<Badge>(
        find.byKey(const Key('notificationUnreadBadge')),
      );
      expect(badge.isLabelVisible, count > 0);
      if (count > 0) {
        expect(find.text(count > 99 ? '99+' : '$count'), findsOneWidget);
      }
    }
    await tester.tap(find.byKey(const Key('homeNotifications')));
    expect(taps, 1);
  });
  test('navigation accepts verified local paths only', () {
    for (final path in [
      AppRoutes.roadmap,
      AppRoutes.vocabularyTopic(1),
      AppRoutes.pronunciationIpaDetail(2),
    ]) {
      expect(notificationLocation(path), path);
    }
    for (final path in [
      null,
      '/assignment/1',
      'https://evil.example/roadmap',
      '//evil.example',
      '/roadmap?user=other',
      '/roadmap#x',
      '/learning/vocabulary/topics/-1',
    ]) {
      expect(notificationLocation(path), isNull);
    }
  });
  for (final success in [true, false]) {
    testWidgets(
      'assignment opens before mark-read settles ($success); Back keeps inbox',
      (tester) async {
        const target = NotificationTarget(
          NotificationRoute.assignment,
          10,
          assignmentId: 3,
        );
        const location = '/learning/assignments/10/3';
        repo.items = [notification(1, target: target)];
        repo.pendingMutation = Completer();
        final router = GoRouter(
          initialLocation: AppRoutes.notifications,
          routes: [
            GoRoute(
              path: AppRoutes.notifications,
              builder: (_, _) => NotificationPage(
                cubit: cubit,
                assignmentRepository: NotificationAssignmentFake(),
              ),
            ),
            GoRoute(
              path: location,
              builder: (_, _) =>
                  const Scaffold(body: Text('Assignment fixture')),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Practice reminder 1'));
        await tester.pumpAndSettle();
        expect(find.text('Assignment fixture'), findsOneWidget);
        expect(repo.calls.where((call) => call == 'read:a:1'), hasLength(1));
        expect(repo.pendingMutation!.isCompleted, isFalse);
        repo.pendingMutation!.complete(
          success
              ? const Result.success(null)
              : const Result.failure(notificationFailure),
        );
        await tester.pumpAndSettle();
        router.pop();
        await tester.pumpAndSettle();
        expect(find.byKey(ValueKey('notification-1-$success')), findsOneWidget);
        expect(AppNotification.listenable.value, isNull);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
  testWidgets(
    'pending assignment stays in inbox, locks taps and retries errors',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      repo.items = [
        notification(
          1,
          target: const NotificationTarget(
            NotificationRoute.assignment,
            10,
            assignmentId: 3,
          ),
        ),
      ];
      var pending = Completer<Result<VocabPage<WordAssignment>>>();
      final assignments = NotificationAssignmentFake()
        ..onLoad = (_) => pending.future;
      final data = notificationAssignmentPage('READING');
      final location = assignmentPracticeLocation(data.items.single)!;
      final boundary = GlobalKey();
      final router = GoRouter(
        initialLocation: AppRoutes.notifications,
        routes: [
          GoRoute(
            path: AppRoutes.notifications,
            builder: (_, _) => NotificationPage(
              cubit: cubit,
              assignmentRepository: assignments,
            ),
          ),
          GoRoute(
            path: Uri.parse(location).path,
            builder: (_, _) => const Scaffold(body: Text('Reading fixture')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          theme: navigationCaptureTheme(AppTheme.light()),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => RepaintBoundary(
            key: boundary,
            child: buildTestNotificationHost(context, child),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final tile = find.byType(NotificationItemTile);
      await tester.tap(tile);
      await tester.pump();
      expect(router.state.uri.path, AppRoutes.notifications);
      expect(tester.widget<NotificationItemTile>(tile).loading, isTrue);
      expect(tester.widget<NotificationItemTile>(tile).onTap, isNull);
      await tester.tap(tile);
      await tester.pump();
      expect(assignments.pages, [0]);
      await captureNavigation(
        tester,
        boundary,
        'notification-resolving-assignment',
      );
      pending.complete(const Result.failure(notificationFailure));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.notifications);
      expect(tester.widget<NotificationItemTile>(tile).loading, isFalse);
      expect(AppNotification.listenable.value, isNotNull);
      expect(AppNotification.listenable.value?.onAction, isNull);
      AppNotification.removeCurrent();
      pending = Completer<Result<VocabPage<WordAssignment>>>();
      await tester.tap(tile);
      await tester.pump();
      pending.complete(Result.success(data));
      await tester.pumpAndSettle();
      expect(router.state.uri.toString(), location);
      expect(find.text('Reading fixture'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.notifications);
      expect(tester.widget<NotificationItemTile>(tile).loading, isFalse);
      expect(assignments.pages, [0, 0]);
      expect(tester.takeException(), isNull);
    },
  );
  for (final (size, scale) in [
    (const Size(390, 844), 1.0),
    (const Size(320, 640), 2.0),
    (const Size(800, 400), 1.5),
  ]) {
    testWidgets('responsive inbox $size scale $scale', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: app(
            NotificationPage(cubit: cubit),
            scale: scale,
            detail: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(NotificationItemTile), findsWidgets);
      if (const bool.fromEnvironment('NOTIFICATION_CAPTURE')) {
        await tester.runAsync(() async {
          final image =
              await (boundary.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary)
                  .toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final file = File(
            'artifacts/ui-review/notifications-${size.width.toInt()}-$scale.png',
          );
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
    });
  }
}
