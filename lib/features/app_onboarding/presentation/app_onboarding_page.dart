import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/constraints/shared_constraints.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';

const String _brandLogoAsset = 'assets/logo/generated/nexlingo_splash_logo.png';
const _introAssets = [
  'assets/images/onboarding_personalized.png',
  'assets/images/onboarding_practice.png',
  'assets/images/onboarding_feedback.png',
];
const _introDecodeWidth = 1024;

final class AppOnboardingPage extends StatefulWidget {
  const AppOnboardingPage({
    required this.hasStarted,
    required this.isStarting,
    required this.isCompleting,
    required this.onStartPressed,
    required this.onCompleted,
    super.key,
  });

  /// State lấy từ BLoC.
  final bool hasStarted;
  final bool isStarting;
  final bool isCompleting;

  /// Event/action do parent BLoC xử lý.
  final VoidCallback onStartPressed;
  final VoidCallback onCompleted;

  @override
  State<AppOnboardingPage> createState() => _AppOnboardingPageState();
}

final class _AppOnboardingPageState extends State<AppOnboardingPage> {
  static const int _pageCount = 3;

  late final PageController _pageController;

  int _currentPage = 0;
  final Set<String> _warmedAssets = {};

  /// Dùng để cho phép Back từ page đầu quay lại màn Welcome
  /// mà không cần thay đổi business state hasStarted trong BLoC.
  bool _showWelcomeOverride = false;

  bool get _isBusy => widget.isStarting || widget.isCompleting;

  bool get _showPager => widget.hasStarted && !_showWelcomeOverride;

  bool get _isFirstPage => _currentPage == 0;

  bool get _isFinalPage => _currentPage == _pageCount - 1;
  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _warmArtwork(_currentPage);
  }

  void _warmArtwork(int page) {
    // Decode the current and next slide before a swipe, at a bounded size.
    for (final asset in _introAssets.skip(page).take(2)) {
      if (!_warmedAssets.add(asset)) continue;
      unawaited(
        precacheImage(
          ResizeImage(AssetImage(asset), width: _introDecodeWidth),
          context,
          onError: (error, stackTrace) {},
        ),
      );
    }
  }

  @override
  void didUpdateWidget(covariant AppOnboardingPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    // BLoC vừa xử lý Start thành công.
    if (!oldWidget.hasStarted && widget.hasStarted) {
      _showWelcomeOverride = false;
      _currentPage = 0;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pageController.hasClients) {
          _pageController.jumpToPage(0);
        }
      });
    }

    // BLoC reset onboarding.
    if (!widget.hasStarted) {
      _showWelcomeOverride = false;
      _currentPage = 0;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onStartPressed() {
    if (_isBusy) return;

    // Nếu business state đã start rồi nhưng user vừa Back về Welcome,
    // chỉ mở lại pager, không gọi Start API/event lần nữa.
    if (widget.hasStarted) {
      setState(() {
        _showWelcomeOverride = false;
      });
      return;
    }

    widget.onStartPressed();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
    _warmArtwork(page);
  }

  void _onBackPressed() {
    if (_isBusy) return;

    if (!_isFirstPage) {
      _goToPage(_currentPage - 1);
      return;
    }

    setState(() {
      _showWelcomeOverride = true;
    });
  }

  void _onNextPressed() {
    if (_isBusy) return;

    if (_isFinalPage) {
      widget.onCompleted();
      return;
    }

    _goToPage(_currentPage + 1);
  }

  void _goToPage(int page) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(page);
      return;
    }
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeInOut,
    );
  }

  void _onSkipPressed() {
    if (_isBusy) return;
    widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    // Welcome cần edge-to-edge. Pager vẫn dùng layout giới hạn chiều rộng.
    const welcomeStatusBarColor = Color(0xFFDCEBFF);

    return StatusBarRegion(
      backgroundColor: _showPager ? AppColors.white : welcomeStatusBarColor,
      iconBrightness: Brightness.dark,
      child: Scaffold(
        backgroundColor: _showPager ? AppColors.white : welcomeStatusBarColor,
        body: AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: _showPager
              ? _buildPagerContent(context)
              : _WelcomePage(
                  key: const ValueKey('appOnboardingWelcome'),
                  isStarting: widget.isStarting,
                  onStartPressed: _onStartPressed,
                ),
        ),
      ),
    );
  }

  Widget _buildPagerContent(BuildContext context) {
    return SafeArea(
      key: const ValueKey('appOnboardingPager'),
      child: Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            brightness: Brightness.light,
            primary: AppColors.primary,
            onPrimary: AppColors.white,
            surface: AppColors.white,
            onSurface: AppColors.textPrimary,
            onSurfaceVariant: AppColors.textSecondary,
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: ConstrainedBox(
                key: const Key('appOnboardingContent'),
                constraints: const BoxConstraints(
                  maxWidth: SharedConstraints.compactFormMaxWidth,
                ),
                child: SizedBox(
                  height: constraints.maxHeight,
                  child: _OnboardingPager(
                    controller: _pageController,
                    currentPage: _currentPage,
                    slides: _slides(context),
                    isBusy: _isBusy,
                    isCompleting: widget.isCompleting,
                    onPageChanged: _onPageChanged,
                    onBackPressed: _onBackPressed,
                    onSkipPressed: _onSkipPressed,
                    onNextPressed: _onNextPressed,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  List<_SlideData> _slides(BuildContext context) {
    final l10n = context.l10n;

    return <_SlideData>[
      _SlideData(
        title: l10n.onboardingPage1Title,
        heading: l10n.onboardingPage1Heading,
        emphasis: l10n.onboardingPage1Emphasis,
        description: l10n.onboardingPage1Description,
        asset: _introAssets[0],
      ),
      _SlideData(
        title: l10n.onboardingPage2Title,
        heading: l10n.onboardingPage2Heading,
        emphasis: l10n.onboardingPage2Emphasis,
        description: l10n.onboardingPage2Description,
        asset: _introAssets[1],
      ),
      _SlideData(
        title: l10n.onboardingPage3Title,
        heading: l10n.onboardingPage3Heading,
        emphasis: l10n.onboardingPage3Emphasis,
        description: l10n.onboardingPage3Description,
        asset: _introAssets[2],
      ),
    ];
  }
}

/// ===============================================================
/// WELCOME
/// Edge-to-edge background + floating content card.
/// ===============================================================
final class _WelcomePage extends StatelessWidget {
  const _WelcomePage({
    required this.isStarting,
    required this.onStartPressed,
    super.key,
  });

  final bool isStarting;
  final VoidCallback onStartPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = context.l10n;

    return SizedBox.expand(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxHeight < 700;
          final logoSize = compact ? 100.0 : 116.0;

          return Stack(
            fit: StackFit.expand,
            children: [
              // Background nằm ngoài SafeArea để phủ sát mép màn hình.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFDCEBFF),
                      Color(0xFFE8F2FF),
                      Color(0xFFF5F9FF),
                    ],
                    stops: [0.0, 0.58, 1.0],
                  ),
                ),
              ),

              // Abstract ribbon shapes lấy cảm hứng từ chữ N của NexLingo.
              Positioned(
                top: -78,
                right: -150,
                child: _WelcomeRibbon(
                  width: 430,
                  height: 138,
                  angle: -0.34,
                  color: const Color(0xFF3478E5).withValues(alpha: 0.10),
                ),
              ),
              Positioned(
                top: 158,
                left: -170,
                child: _WelcomeRibbon(
                  width: 430,
                  height: 128,
                  angle: 0.34,
                  color: Colors.white.withValues(alpha: 0.42),
                ),
              ),
              Positioned(
                top: 320,
                right: -150,
                child: _WelcomeRibbon(
                  width: 360,
                  height: 112,
                  angle: -0.26,
                  color: const Color(0xFF8EBBFF).withValues(alpha: 0.12),
                ),
              ),

              // Chỉ content respect SafeArea; background vẫn edge-to-edge.
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: compact ? 10 : 18,
                    bottom: compact ? 8 : 14,
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: Transform.translate(
                            offset: Offset(0, compact ? -4 : -12),
                            child: _BrandLogo(
                              size: logoSize,
                              showBackground: false,
                            ),
                          ),
                        ),
                      ),

                      // Chỉ card có margin hai bên; background không có padding.
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.fromLTRB(
                            20,
                            compact ? 24 : 28,
                            20,
                            compact ? 18 : 20,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant
                                  .withValues(alpha: 0.28),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF12376F,
                                ).withValues(alpha: 0.05),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.appOnboardingWelcomeTitle,
                                textAlign: TextAlign.center,
                                style: textTheme.headlineMedium?.copyWith(
                                  fontSize: compact ? 26 : 28,
                                  height: 1.14,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.6,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 360,
                                ),
                                child: Text(
                                  l10n.appOnboardingWelcomeDescription,
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontSize: compact ? 15 : 16,
                                    height: 1.5,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              SizedBox(height: compact ? 22 : 28),
                              FilledButton(
                                key: const Key('appOnboardingStartButton'),
                                onPressed: isStarting ? null : onStartPressed,
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size.fromHeight(56),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 180),
                                  switchInCurve: Curves.easeOut,
                                  switchOutCurve: Curves.easeIn,
                                  child: isStarting
                                      ? SizedBox.square(
                                          key: const ValueKey('loading'),
                                          dimension: 21,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: theme.colorScheme.onPrimary,
                                          ),
                                        )
                                      : Row(
                                          key: const ValueKey('content'),
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              l10n.appOnboardingStart,
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                    color: theme
                                                        .colorScheme
                                                        .onPrimary,
                                                  ),
                                            ),
                                            const SizedBox(width: 8),
                                            Icon(
                                              Icons.arrow_forward_rounded,
                                              size: 21,
                                              color:
                                                  theme.colorScheme.onPrimary,
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

final class _WelcomeRibbon extends StatelessWidget {
  const _WelcomeRibbon({
    required this.width,
    required this.height,
    required this.angle,
    required this.color,
  });

  final double width;
  final double height;
  final double angle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.rotate(
        angle: angle,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(height / 2),
          ),
        ),
      ),
    );
  }
}

/// ===============================================================
/// PAGE VIEW
/// ===============================================================
final class _OnboardingPager extends StatelessWidget {
  const _OnboardingPager({
    required this.controller,
    required this.currentPage,
    required this.slides,
    required this.isBusy,
    required this.isCompleting,
    required this.onPageChanged,
    required this.onBackPressed,
    required this.onSkipPressed,
    required this.onNextPressed,
  });

  final PageController controller;
  final int currentPage;
  final List<_SlideData> slides;

  final bool isBusy;
  final bool isCompleting;

  final ValueChanged<int> onPageChanged;

  final VoidCallback onBackPressed;
  final VoidCallback onSkipPressed;
  final VoidCallback onNextPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    final isFinalPage = currentPage == slides.length - 1;

    return Column(
      children: [
        //
        // HEADER
        //
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
          child: Row(
            children: [
              IconButton(
                key: const Key('appOnboardingBackButton'),
                color: theme.colorScheme.primary,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 56),
                onPressed: isBusy ? null : onBackPressed,
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              ),

              const Spacer(),

              TextButton(
                key: const Key('appOnboardingSkipButton'),
                onPressed: isBusy ? null : onSkipPressed,
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Text(
                  l10n.onboardingSkip,
                  style: TextStyle(
                    color: isBusy
                        ? theme.disabledColor
                        : theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),

        //
        // 3 ONBOARDING PAGES
        //
        Expanded(
          child: PageView.builder(
            key: const Key('appOnboardingSlidePageView'),
            controller: controller,
            physics: isBusy
                ? const NeverScrollableScrollPhysics()
                : const BouncingScrollPhysics(),
            itemCount: slides.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) {
              return _IntroSlide(index: index, data: slides[index]);
            },
          ),
        ),

        //
        // BOTTOM
        //
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space6,
            vertical: AppSpacing.space4,
          ),
          child: Row(
            children: [
              //
              // PAGE INDICATOR
              //
              _PageIndicator(count: slides.length, currentPage: currentPage),

              const SizedBox(width: AppSpacing.space4),

              //
              // NEXT / GET STARTED
              //
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    key: Key(
                      isFinalPage
                          ? 'appOnboardingFinishButton'
                          : 'appOnboardingNextButton',
                    ),
                    onPressed: isBusy ? null : onNextPressed,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      tapTargetSize: MaterialTapTargetSize.padded,
                      visualDensity: VisualDensity.standard,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space4,
                        vertical: AppSpacing.space2,
                      ),
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      shape: const StadiumBorder(),
                    ),
                    child: isCompleting && isFinalPage
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  isFinalPage
                                      ? l10n.onboardingGetStarted
                                      : l10n.onboardingNext,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_rounded, size: 18),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// ===============================================================
/// CONTENT CỦA TỪNG PAGE
/// Tương đương OnboardingPagerView bên Plant Buddy
/// ===============================================================
final class _IntroSlide extends StatelessWidget {
  const _IntroSlide({required this.index, required this.data});

  final int index;
  final _SlideData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final illustrationSize = (constraints.maxHeight * .68).clamp(
          200.0,
          constraints.maxWidth.clamp(200.0, 440.0),
        );

        return SingleChildScrollView(
          key: Key('appOnboardingSlide-$index'),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RepaintBoundary(
                  child: Image.asset(
                    data.asset,
                    key: Key('appOnboardingArtwork-$index'),
                    width: illustrationSize,
                    height: illustrationSize,
                    cacheWidth: _introDecodeWidth,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (context, error, stackTrace) =>
                        SizedBox.square(
                          dimension: illustrationSize,
                          child: const Icon(
                            Icons.auto_stories_rounded,
                            size: 88,
                            color: AppColors.primary,
                          ),
                        ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space3),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space5,
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '${data.heading}\n'),
                        TextSpan(
                          text: data.emphasis,
                          style: const TextStyle(color: AppColors.primary),
                        ),
                      ],
                    ),
                    key: Key('appOnboardingSlideTitle-$index'),
                    semanticsLabel: data.title,
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(
                      fontSize: 28,
                      height: 1.18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.space4),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space6,
                  ),
                  child: Text(
                    data.description,
                    key: Key('appOnboardingSlideDescription-$index'),
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      height: 1.5,
                      letterSpacing: 0,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space5),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// ===============================================================
/// EXPANDING DOT INDICATOR
/// ===============================================================
final class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.count, required this.currentPage});

  final int count;
  final int currentPage;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      label: MaterialLocalizations.of(
        context,
      ).tabLabel(tabIndex: currentPage + 1, tabCount: count),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(count, (index) {
          final isActive = index == currentPage;

          return AnimatedContainer(
            key: Key('appOnboardingDot-$index'),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            width: isActive ? 26 : 8,
            height: 8,
            margin: EdgeInsets.only(
              right: index == count - 1 ? 0 : AppSpacing.space2,
            ),
            decoration: BoxDecoration(
              color: isActive
                  ? colorScheme.primary
                  : colorScheme.primary.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(100),
            ),
          );
        }),
      ),
    );
  }
}

final class _BrandLogo extends StatelessWidget {
  const _BrandLogo({this.size = 72, this.showBackground = false});

  final double size;
  final bool showBackground;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final image = Image.asset(
      _brandLogoAsset,
      key: const Key('appOnboardingBrandLogo'),
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: context.l10n.appName,
    );

    if (!showBackground) {
      return Align(alignment: Alignment.center, child: image);
    }

    return Align(
      alignment: Alignment.center,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: image,
        ),
      ),
    );
  }
}

final class _SlideData {
  const _SlideData({
    required this.title,
    required this.heading,
    required this.emphasis,
    required this.description,
    required this.asset,
  });

  final String title;
  final String heading;
  final String emphasis;
  final String description;
  final String asset;
}
