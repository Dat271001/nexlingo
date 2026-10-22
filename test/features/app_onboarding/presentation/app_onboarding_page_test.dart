import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/app_onboarding/presentation/app_onboarding_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/constraints/shared_constraints.dart';

void main() {
  testWidgets(
    'intro Back and Skip use primary blue and remain disabled while completing',
    (tester) async {
      await tester.pumpOnboarding(hasStarted: true);
      final back = find.byKey(const Key('appOnboardingBackButton'));
      final skip = find.byKey(const Key('appOnboardingSkipButton'));
      final theme = Theme.of(tester.element(back));
      expect(tester.widget<IconButton>(back).color, theme.colorScheme.primary);
      final label = tester.widget<Text>(
        find.descendant(of: skip, matching: find.byType(Text)),
      );
      expect(label.style?.color, theme.colorScheme.primary);
      await tester.pumpOnboarding(hasStarted: true, isCompleting: true);
      expect(tester.widget<IconButton>(back).onPressed, isNull);
      expect(tester.widget<TextButton>(skip).onPressed, isNull);
    },
  );
  testWidgets(
    'renders Welcome first with localized Start and no slide content',
    (tester) async {
      var startCalls = 0;
      var completeCalls = 0;
      await tester.pumpOnboarding(
        hasStarted: false,
        onStartPressed: () => startCalls += 1,
        onCompleted: () => completeCalls += 1,
      );

      expect(find.byKey(const Key('appOnboardingWelcome')), findsOneWidget);
      expect(find.text('Welcome to Nexlingo'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
      expect(find.byKey(const Key('appOnboardingSlidePageView')), findsNothing);
      expect(find.byKey(const Key('appOnboardingSlide-0')), findsNothing);

      await tester.tap(find.byKey(const Key('appOnboardingStartButton')));
      await tester.pump();

      expect(startCalls, 1);
      expect(completeCalls, 0);
    },
  );

  testWidgets('Start requests persistence and then renders slide 1', (
    tester,
  ) async {
    var startCalls = 0;
    var completeCalls = 0;
    await tester.pumpOnboarding(
      hasStarted: false,
      onStartPressed: () => startCalls += 1,
      onCompleted: () => completeCalls += 1,
    );

    await tester.tap(find.byKey(const Key('appOnboardingStartButton')));
    await tester.pump();

    expect(startCalls, 1);
    expect(completeCalls, 0);

    await tester.pumpOnboarding(
      hasStarted: true,
      onStartPressed: () => startCalls += 1,
      onCompleted: () => completeCalls += 1,
    );

    expect(find.byKey(const Key('appOnboardingSlidePageView')), findsOneWidget);
    expect(find.byKey(const Key('appOnboardingSlide-0')), findsOneWidget);
    final title = tester.widget<Text>(
      find.byKey(const Key('appOnboardingSlideTitle-0')),
    );
    expect(title.semanticsLabel, 'Learn English Your Way');
    expect(title.textSpan?.toPlainText(), 'Learn English\nYour Way');
  });

  testWidgets('renders exactly three slides after Start', (tester) async {
    await tester.pumpOnboarding(hasStarted: true);

    expect(find.byKey(const Key('appOnboardingSlide-0')), findsOneWidget);
    expect(find.byKey(const Key('appOnboardingNextButton')), findsOneWidget);
    expect(find.byKey(const Key('appOnboardingFinishButton')), findsNothing);

    await tester.tap(find.byKey(const Key('appOnboardingNextButton')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('appOnboardingSlide-1')), findsOneWidget);
    expect(find.byKey(const Key('appOnboardingNextButton')), findsOneWidget);
    expect(find.byKey(const Key('appOnboardingFinishButton')), findsNothing);

    await tester.tap(find.byKey(const Key('appOnboardingNextButton')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('appOnboardingSlide-2')), findsOneWidget);
    expect(find.byKey(const Key('appOnboardingNextButton')), findsNothing);
    expect(find.byKey(const Key('appOnboardingFinishButton')), findsOneWidget);
  });

  testWidgets('Skip on each slide requests session continuation', (
    tester,
  ) async {
    for (var targetSlide = 0; targetSlide < 3; targetSlide += 1) {
      var completeCalls = 0;
      await tester.pumpOnboarding(
        hasStarted: true,
        onCompleted: () => completeCalls += 1,
      );
      for (var step = 0; step < targetSlide; step += 1) {
        await tester.tap(find.byKey(const Key('appOnboardingNextButton')));
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byKey(const Key('appOnboardingSkipButton')));
      await tester.pump();

      expect(completeCalls, 1);
    }
  });

  testWidgets('final slide action requests session continuation', (
    tester,
  ) async {
    var completeCalls = 0;
    await tester.pumpOnboarding(
      hasStarted: true,
      onCompleted: () => completeCalls += 1,
    );

    await tester.tap(find.byKey(const Key('appOnboardingNextButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('appOnboardingNextButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('appOnboardingFinishButton')));
    await tester.pump();

    expect(completeCalls, 1);
  });

  testWidgets('supports 320x568 large text without Flutter errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpOnboarding(
      hasStarted: true,
      textScaler: const TextScaler.linear(1.6),
    );

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(
      find.byKey(const Key('appOnboardingNextButton')),
    );
    expect(find.byKey(const Key('appOnboardingNextButton')), findsOneWidget);
  });

  testWidgets('keeps tablet slides constrained and Welcome edge-to-edge', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpOnboarding(hasStarted: false);

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byKey(const Key('appOnboardingWelcome'))).width,
      1024,
    );
    await tester.pumpOnboarding(hasStarted: true);
    expect(tester.takeException(), isNull);
    final contentSize = tester.getSize(
      find.byKey(const Key('appOnboardingContent')),
    );
    expect(
      contentSize.width,
      lessThanOrEqualTo(SharedConstraints.compactFormMaxWidth),
    );
  });

  testWidgets('does not render unsupported progress or streak claims', (
    tester,
  ) async {
    await tester.pumpOnboarding(hasStarted: true);

    expect(
      find.textContaining(RegExp('xp', caseSensitive: false)),
      findsNothing,
    );
    expect(
      find.textContaining(RegExp('streak', caseSensitive: false)),
      findsNothing,
    );
    expect(
      find.textContaining(RegExp('course progress', caseSensitive: false)),
      findsNothing,
    );
  });

  testWidgets(
    'uses verified Nexlingo brand/logo asset instead of a generic Material icon',
    (tester) async {
      await tester.pumpOnboarding(hasStarted: false);

      final logoFinder = find.byKey(const Key('appOnboardingBrandLogo'));
      expect(logoFinder, findsOneWidget);
      expect(find.byIcon(Icons.school_rounded), findsNothing);

      final logo = tester.widget<Image>(logoFinder);
      final imageProvider = logo.image;
      expect(imageProvider, isA<AssetImage>());
      expect(
        (imageProvider as AssetImage).assetName,
        'assets/logo/generated/nexlingo_splash_logo.png',
      );
    },
  );

  testWidgets('Next and Start stay compact at the footer right edge', (
    tester,
  ) async {
    await tester.pumpOnboarding(hasStarted: true);
    final content = tester.getRect(
      find.byKey(const Key('appOnboardingContent')),
    );
    for (var index = 0; index < 3; index++) {
      final action = find.byKey(
        Key(
          index == 2 ? 'appOnboardingFinishButton' : 'appOnboardingNextButton',
        ),
      );
      final button = tester.widget<FilledButton>(action);
      expect(button.style?.minimumSize?.resolve({})?.height, 42);
      expect(button.style?.tapTargetSize, MaterialTapTargetSize.padded);
      expect(tester.getRect(action).right, closeTo(content.right - 24, .1));
      if (index < 2) {
        await tester.tap(action);
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('each slide uses its own bounded decorative illustration', (
    tester,
  ) async {
    const assets = [
      'assets/images/onboarding_personalized.png',
      'assets/images/onboarding_practice.png',
      'assets/images/onboarding_feedback.png',
    ];
    await tester.pumpOnboarding(hasStarted: true);
    for (var index = 0; index < assets.length; index++) {
      final artwork = tester.widget<Image>(
        find.byKey(Key('appOnboardingArtwork-$index')),
      );
      expect(artwork.excludeFromSemantics, isTrue);
      final provider = artwork.image as ResizeImage;
      expect(provider.width, 1024);
      expect((provider.imageProvider as AssetImage).assetName, assets[index]);
      expect(artwork.width, artwork.height);
      final title = tester.widget<Text>(
        find.byKey(Key('appOnboardingSlideTitle-$index')),
      );
      expect(title.style?.color, AppColors.textPrimary);
      final emphasis = (title.textSpan! as TextSpan).children!.last;
      expect(emphasis.style?.color, AppColors.primary);
      if (index < 2) {
        await tester.tap(find.byKey(const Key('appOnboardingNextButton')));
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('Back returns to Welcome without repeating Start persistence', (
    tester,
  ) async {
    var startCalls = 0;
    await tester.pumpOnboarding(
      hasStarted: true,
      onStartPressed: () => startCalls++,
    );
    await tester.tap(find.byKey(const Key('appOnboardingBackButton')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('appOnboardingWelcome')), findsOneWidget);
    await tester.tap(find.byKey(const Key('appOnboardingStartButton')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('appOnboardingSlide-0')), findsOneWidget);
    expect(startCalls, 0);
  });

  testWidgets('swipes update the active dot and Back returns one slide', (
    tester,
  ) async {
    await tester.pumpOnboarding(hasStarted: true);
    final pager = find.byKey(const Key('appOnboardingSlidePageView'));
    await tester.drag(pager, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<AnimatedContainer>(
            find.byKey(const Key('appOnboardingDot-1')),
          )
          .constraints
          ?.maxWidth,
      26,
    );
    await tester.tap(find.byKey(const Key('appOnboardingBackButton')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<AnimatedContainer>(
            find.byKey(const Key('appOnboardingDot-0')),
          )
          .constraints
          ?.maxWidth,
      26,
    );
  });

  testWidgets('busy state disables all exit and advance controls', (
    tester,
  ) async {
    await tester.pumpOnboarding(hasStarted: true, isStarting: true);
    expect(
      tester
          .widget<TextButton>(find.byKey(const Key('appOnboardingSkipButton')))
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const Key('appOnboardingNextButton')),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<PageView>(find.byKey(const Key('appOnboardingSlidePageView')))
          .physics,
      isA<NeverScrollableScrollPhysics>(),
    );
  });

  for (final locale in ['vi', 'en']) {
    for (final size in [const Size(320, 568), const Size(568, 320)]) {
      testWidgets('all slides fit $locale at $size with large text', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpOnboarding(
          hasStarted: true,
          locale: Locale(locale),
          textScaler: const TextScaler.linear(2),
          disableAnimations: true,
        );
        for (var index = 0; index < 3; index++) {
          final action = find.byKey(
            Key(
              index == 2
                  ? 'appOnboardingFinishButton'
                  : 'appOnboardingNextButton',
            ),
          );
          final before = tester.getRect(action);
          expect(before.height, greaterThanOrEqualTo(48));
          expect(before.bottom, lessThanOrEqualTo(size.height));
          await tester.ensureVisible(
            find.byKey(Key('appOnboardingSlideDescription-$index')),
          );
          await tester.pumpAndSettle();
          expect(tester.getRect(action), before);
          expect(tester.takeException(), isNull);
          if (index < 2) {
            await tester.tap(action);
            await tester.pumpAndSettle();
          }
        }
      });
    }
  }

  testWidgets('artwork canvas retains readable contrast in dark mode', (
    tester,
  ) async {
    await tester.pumpOnboarding(hasStarted: true, dark: true);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      AppColors.white,
    );
    final title = tester.widget<Text>(
      find.byKey(const Key('appOnboardingSlideTitle-0')),
    );
    expect(title.style?.color, AppColors.textPrimary);
    expect(tester.takeException(), isNull);
  });
}

extension on WidgetTester {
  Future<void> pumpOnboarding({
    required bool hasStarted,
    bool isStarting = false,
    bool isCompleting = false,
    VoidCallback? onStartPressed,
    VoidCallback? onCompleted,
    TextScaler textScaler = TextScaler.noScaling,
    Locale locale = const Locale('en'),
    bool disableAnimations = false,
    bool dark = false,
  }) {
    return pumpWidget(
      MaterialApp(
        locale: locale,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: textScaler,
            disableAnimations: disableAnimations,
          ),
          child: child!,
        ),
        home: AppOnboardingPage(
          key: UniqueKey(),
          hasStarted: hasStarted,
          isStarting: isStarting,
          isCompleting: isCompleting,
          onStartPressed: onStartPressed ?? () {},
          onCompleted: onCompleted ?? () {},
        ),
      ),
    );
  }
}
