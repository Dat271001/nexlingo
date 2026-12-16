import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/ai_tutor/domain/tutor.dart';
import 'package:nexlingo/features/ai_tutor/presentation/pages/tutor_workspace.dart';
import 'package:nexlingo/features/ai_tutor/presentation/widgets/tutor_waiting_indicator.dart';
import 'package:nexlingo/features/home/presentation/seasonal/seasonal_home_header.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../../app/router/navigation_capture.dart';
import 'tutor_fakes.dart';
import 'tutor_route_fixture.dart';
import 'tutor_widgets_test.dart' show mount;

void main() {
  setUpAll(() => loadNavigationCaptureFonts(force: true));
  tearDown(AppNotification.removeCurrent);
  testWidgets('draft is editable before config returns but cannot send yet', (
    tester,
  ) async {
    final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
    addTearDown(realtime.close);
    final config = Completer<Result<TutorConfig>>();
    repo.onConfig = () => config.future;
    await mount(tester, TutorWorkspace(repository: repo, realtime: realtime));
    expect(find.byType(NexLingoSkeleton), findsNothing);
    expect(find.text('Chào bạn!'), findsOneWidget);
    final prompt = find.text('Giúp tôi sửa một câu tiếng Anh.');
    await tester.tap(prompt);
    await tester.pump();
    final field = find.byKey(const Key('tutorComposer'));
    expect(
      tester.widget<TextField>(field).controller!.text,
      'Giúp tôi sửa một câu tiếng Anh.',
    );
    await tester.enterText(field, 'My own draft');
    await tester.pump();
    final send = find.widgetWithIcon(IconButton, Icons.send_rounded);
    expect(tester.widget<IconButton>(send).onPressed, isNull);
    config.complete(const Result.success(FakeTutorRepository.settings));
    await tester.pump();
    expect(tester.widget<TextField>(field).controller!.text, 'My own draft');
    expect(tester.widget<IconButton>(send).onPressed, isNotNull);
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(find.text('Chào bạn!'));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
    expect(tester.widget<TextField>(field).controller!.text, 'My own draft');
    expect(repo.creates, 0);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('system Back closes drawer then exits to Home from Practice', (
    tester,
  ) async {
    final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
    addTearDown(realtime.close);
    await mountTutorRoutes(
      tester,
      repo,
      realtime,
      initialLocation: '/practice',
    );
    await tester.tap(find.byKey(const Key('practiceEntry')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hội thoại'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing);
    expect(find.byKey(const Key('tutorComposer')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tutorComposer')), findsNothing);
    expect(find.byKey(const Key('launchTutor')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('reduced motion waiting settles without a visible status label', (
    tester,
  ) async {
    final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
    addTearDown(realtime.close);
    await mount(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: TutorWorkspace(repository: repo, realtime: realtime),
        ),
      ),
    );
    await tester.enterText(find.byKey(const Key('tutorComposer')), 'Hello');
    await tester.pump();
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pumpAndSettle();
    expect(find.byType(TutorWaitingIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('Home chat beside bell at 320/$scale', (tester) async {
      var taps = 0;
      final boundary = GlobalKey();
      await mount(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: SeasonalHomeHeader(
              artwork: null,
              onPersonalize: () {},
              onUpgrade: () {},
              onNotifications: () {},
              onChat: () => taps++,
            ),
          ),
        ),
        size: const Size(320, 640),
        scale: scale,
        boundary: boundary,
      );
      final action = find.byKey(const Key('homeTutorAction'));
      await tester.tap(action);
      expect(taps, 1);
      expect(tester.getRect(action).width, greaterThanOrEqualTo(48));
      final mascot = tester.widget<Image>(
        find.descendant(of: action, matching: find.byType(Image)),
      );
      final provider = mascot.image as ResizeImage;
      expect(provider.width, 96);
      expect(
        (provider.imageProvider as AssetImage).assetName,
        'assets/rive/image.png',
      );
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      await captureNavigation(tester, boundary, 'home-entry-$scale');
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets(
    'history selects its route and plus opens a fresh chat without stacking',
    (tester) async {
      final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
      addTearDown(realtime.close);
      repo.page = TutorConversationPage(
        [
          TutorConversation(
            id: 2,
            title: 'Past simple practice',
            updatedAt: DateTime(2026, 11, 26),
          ),
        ],
        0,
        1,
      );
      final router = await mountTutorRoutes(
        tester,
        repo,
        realtime,
        initialLocation: '/practice',
      );
      await tester.tap(find.byKey(const Key('practiceEntry')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Hội thoại'));
      await tester.pumpAndSettle();
      expect(find.byType(Drawer), findsOneWidget);
      repo.current = TutorConversation(id: 2, title: 'Past simple practice');
      repo.history = [
        tutorMessage(
          21,
          conversation: 2,
          content: 'Yesterday I visited London.',
          status: TutorMessageStatus.completed,
        ),
      ];
      final history = Completer<Result<List<TutorMessage>>>();
      repo.onMessages = (_) => history.future;
      await tester.tap(find.text('Past simple practice'));
      await tester.pump();
      await tester.pump();
      expect(router.state.uri.path, '/ai-tutor/2');
      expect(find.byType(NexLingoSkeleton), findsOneWidget);
      expect(find.text('Chào bạn!'), findsNothing);
      expect(find.text('Gia sư NexLingo'), findsOneWidget);
      history.complete(Result.success(repo.history));
      await tester.pumpAndSettle();
      expect(find.text('Past simple practice'), findsNothing);
      expect(find.text('Gia sư NexLingo'), findsOneWidget);
      final field = find.byKey(const Key('tutorComposer'));
      expect(
        tester.widget<TextField>(field).decoration?.hintText,
        'Hỏi gia sư ...',
      );
      expect(
        find.textContaining('Yesterday', findRichText: true),
        findsWidgets,
      );
      expect(repo.creates, 0);
      expect(router.state.uri.path, '/ai-tutor/2');
      expect(find.byIcon(Icons.add_rounded), findsNothing);
      await tester.tap(find.byTooltip('Hội thoại'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/ai-tutor/new');
      expect(repo.creates, 0);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('launchTutor')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('delete is only reached through the row menu and confirmation', (
    tester,
  ) async {
    final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
    addTearDown(realtime.close);
    repo.page = TutorConversationPage(
      [
        TutorConversation(id: 5, title: 'Saved lesson'),
        TutorConversation(id: 6, title: 'Second lesson'),
      ],
      0,
      1,
    );
    final boundary = GlobalKey();
    await mount(
      tester,
      TutorWorkspace(repository: repo, realtime: realtime),
      boundary: boundary,
    );
    await tester.tap(find.byTooltip('Hội thoại'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    expect(find.text('Xóa hội thoại'), findsNothing);
    expect(find.byIcon(Icons.more_horiz_rounded), findsNothing);
    await tester.longPress(find.text('Second lesson'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Saved lesson'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.more_horiz_rounded), findsOneWidget);
    expect(
      tester
          .widget<ListTile>(find.widgetWithText(ListTile, 'Saved lesson'))
          .selected,
      isTrue,
    );
    expect(
      tester
          .widget<ListTile>(find.widgetWithText(ListTile, 'Second lesson'))
          .selected,
      isFalse,
    );
    await captureNavigation(tester, boundary, 'history-selection');
    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa hội thoại'));
    await tester.pumpAndSettle();
    expect(find.byType(NexLingoDialog), findsOneWidget);
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.text('Saved lesson'), findsOneWidget);
    expect(repo.creates, 0);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'dots persist from send to completion; Copy only appears on final answer',
    (tester) async {
      final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
      addTearDown(realtime.close);
      final receipt = Completer<Result<TutorSendReceipt>>();
      repo.onSend = (_) => receipt.future;
      await mount(tester, TutorWorkspace(repository: repo, realtime: realtime));
      await tester.enterText(
        find.byKey(const Key('tutorComposer')),
        'Explain past simple',
      );
      await tester.pump();
      await tester.tap(find.byTooltip('Gửi'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byType(TutorWaitingIndicator), findsOneWidget);
      receipt.complete(
        const Result.success(
          TutorSendReceipt(10, 11, TutorMessageStatus.streaming),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(TutorWaitingIndicator), findsOneWidget);
      realtime.add(
        const TutorDelta(11, 1, 'Use past simple for completed actions.'),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(TutorWaitingIndicator), findsOneWidget);
      expect(find.byIcon(Icons.copy_outlined), findsNothing);
      expect(find.text('Đang trả lời'), findsNothing);
      expect(
        find.textContaining('Use past simple', findRichText: true),
        findsWidgets,
      );
      realtime.add(
        const TutorDone(11, TutorMessageStatus.completed, 'Final answer'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TutorWaitingIndicator), findsNothing);
      expect(find.byIcon(Icons.copy_outlined), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('session end clears private draft and disables composer', (
    tester,
  ) async {
    final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
    addTearDown(realtime.close);
    await mount(tester, TutorWorkspace(repository: repo, realtime: realtime));
    await tester.enterText(
      find.byKey(const Key('tutorComposer')),
      'Private draft',
    );
    realtime.add(const TutorSessionEnded());
    await tester.pumpAndSettle();
    expect(find.text('Private draft', skipOffstage: false), findsNothing);
    expect(
      tester.widget<TextField>(find.byKey(const Key('tutorComposer'))).enabled,
      isFalse,
    );
    await tester.pumpWidget(const SizedBox());
  });

  for (final config in [
    (const Size(390, 844), 1.0),
    (const Size(320, 640), 1.6),
    (const Size(800, 1000), 2.0),
  ]) {
    testWidgets('page drawer keyboard ${config.$1.width} ${config.$2}', (
      tester,
    ) async {
      final repo = FakeTutorRepository(), realtime = FakeTutorRealtime();
      addTearDown(realtime.close);
      final boundary = GlobalKey();
      repo.page = TutorConversationPage(
        [
          TutorConversation(
            id: 3,
            title: 'Phân biệt hiện tại hoàn thành và quá khứ đơn',
            updatedAt: DateTime(2026, 11, 26),
          ),
        ],
        0,
        1,
      );
      const insets = FakeViewPadding(top: 24);
      tester.view.padding = tester.view.viewPadding = insets;
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      final dark = config.$1.width == 800;
      void expectReadableStatusBar() {
        for (final x in [32.0, config.$1.width / 2]) {
          final style = tester.binding.renderViews.first.debugLayer!
              .find<SystemUiOverlayStyle>(Offset(x, 12));
          expect(
            style?.statusBarIconBrightness,
            dark ? Brightness.light : Brightness.dark,
          );
          expect(
            style?.statusBarBrightness,
            dark ? Brightness.dark : Brightness.light,
          );
        }
      }

      await mount(
        tester,
        TutorWorkspace(repository: repo, realtime: realtime),
        size: config.$1,
        scale: config.$2,
        dark: dark,
        boundary: boundary,
      );
      await tester.pumpAndSettle();
      await captureNavigation(tester, boundary, 'new-chat-${config.$1.width}');
      expectReadableStatusBar();
      await tester.tap(find.byTooltip('Hội thoại'));
      await tester.pumpAndSettle();
      await captureNavigation(tester, boundary, 'drawer-${config.$1.width}');
      expectReadableStatusBar();
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expectReadableStatusBar();
      await tester.enterText(
        find.byKey(const Key('tutorComposer')),
        'Explain this sentence',
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(
        tester.getBottomLeft(find.byKey(const Key('tutorComposer'))).dy,
        lessThan(config.$1.height - 240),
      );
      await captureNavigation(tester, boundary, 'keyboard-${config.$1.width}');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
