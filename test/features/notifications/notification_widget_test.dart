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
import 'package:nexlingo/features/notifications/presentation/notification_cubit.dart';
import 'package:nexlingo/features/notifications/presentation/notification_navigation.dart';
import 'package:nexlingo/features/notifications/presentation/notification_page.dart';
import 'package:nexlingo/features/notifications/presentation/notification_widgets.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';

import '../../app/router/navigation_capture.dart';
import '../../helpers/notification_test_support.dart';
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
  testWidgets('empty state has pull refresh and mark-all disabled at zero', (
    tester,
  ) async {
    repo.items = [];
    repo.count = 0;
    await tester.pumpWidget(app(NotificationPage(cubit: cubit)));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có thông báo'), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.byKey(const Key('notificationsReadAll')))
          .onPressed,
      isNull,
    );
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
  testWidgets('mutation error uses transient banner, retains unread item', (
    tester,
  ) async {
    repo.failMutation = true;
    await tester.pumpWidget(app(NotificationPage(cubit: cubit)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Practice reminder 1'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('notification-1-false')), findsOneWidget);
    expect(AppNotification.listenable.value?.type, AppNotificationType.error);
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
  testWidgets(
    'item navigates only after successful mark-read; Back keeps inbox',
    (tester) async {
      repo.items = [notification(1, refUrl: AppRoutes.roadmap)];
      repo.pendingMutation = Completer();
      final router = GoRouter(
        initialLocation: AppRoutes.notifications,
        routes: [
          GoRoute(
            path: AppRoutes.notifications,
            builder: (_, _) => NotificationPage(cubit: cubit),
          ),
          GoRoute(
            path: AppRoutes.roadmap,
            builder: (_, _) => const Scaffold(body: Text('Roadmap fixture')),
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
      await tester.pump();
      expect(find.text('Roadmap fixture'), findsNothing);
      repo.pendingMutation!.complete(const Result.success(null));
      await tester.pumpAndSettle();
      expect(find.text('Roadmap fixture'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('notification-1-true')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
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
