import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/constraints/shared_constraints.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';

const String _brandLogoAsset =
    'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png';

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
  }

  void _onBackPressed() {
    if (_isBusy) return;

    if (!_isFirstPage) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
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

    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onSkipPressed() {
    if (_isBusy) return;
    widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return StatusBarRegion(
      backgroundColor: theme.colorScheme.surface,
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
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
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: _showPager
                            ? _OnboardingPager(
                                controller: _pageController,
                                currentPage: _currentPage,
                                slides: _slides(context),
                                isBusy: _isBusy,
                                isCompleting: widget.isCompleting,
                                onPageChanged: _onPageChanged,
                                onBackPressed: _onBackPressed,
                                onSkipPressed: _onSkipPressed,
                                onNextPressed: _onNextPressed,
                              )
                            : _WelcomePage(
                                key: const ValueKey('appOnboardingWelcome'),
                                isStarting: widget.isStarting,
                                onStartPressed: _onStartPressed,
                              ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  List<_SlideData> _slides(BuildContext context) {
    final l10n = context.l10n;

    return <_SlideData>[
      _SlideData(
        title: l10n.onboardingPage1Title,
        description: l10n.onboardingPage1Description,
        icon: Icons.route_rounded,
      ),
      _SlideData(
        title: l10n.onboardingPage2Title,
        description: l10n.onboardingPage2Description,
        icon: Icons.record_voice_over_rounded,
      ),
      _SlideData(
        title: l10n.onboardingPage3Title,
        description: l10n.onboardingPage3Description,
        icon: Icons.insights_rounded,
      ),
    ];
  }
}

/// ===============================================================
/// WELCOME
/// Tương đương OnboardingStartPage bên Plant Buddy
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final compactHeight = constraints.maxHeight < 680;
        final logoSize = compactHeight ? 84.0 : 112.0;
        final illustrationHeight = compactHeight ? 132.0 : 230.0;
        final verticalPadding = compactHeight
            ? AppSpacing.space3
            : AppSpacing.space6;
        final topSpacing = compactHeight
            ? AppSpacing.space2
            : AppSpacing.space5;
        final titleSpacing = compactHeight
            ? AppSpacing.space2
            : AppSpacing.space4;
        final illustrationSpacing = compactHeight
            ? AppSpacing.space4
            : AppSpacing.space8;

        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: verticalPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: topSpacing),

                  //
                  // LOGO
                  //
                  _BrandLogo(size: logoSize, showBackground: false),

                  SizedBox(height: titleSpacing),

                  //
                  // WELCOME TITLE
                  //
                  Text(
                    l10n.appOnboardingWelcomeTitle,
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(
                      fontSize: 34,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.space3),

                  Text(
                    l10n.appOnboardingWelcomeDescription,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      height: 1.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),

                  SizedBox(height: illustrationSpacing),

                  //
                  // HERO ILLUSTRATION
                  //
                  _WelcomeIllustration(height: illustrationHeight),

                  SizedBox(height: illustrationSpacing),

                  //
                  // START BUTTON
                  //
                  FilledButton(
                    key: const Key('appOnboardingStartButton'),
                    onPressed: isStarting ? null : onStartPressed,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.large),
                      ),
                    ),
                    child: isStarting
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            l10n.appOnboardingStart,
                            style: textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),

                  const SizedBox(height: AppSpacing.space4),
                ],
              ),
            ),
          ),
        );
      },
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
    super.key,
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
        SizedBox(
          height: 64,
          child: Row(
            children: [
              IconButton(
                key: const Key('appOnboardingBackButton'),
                onPressed: isBusy ? null : onBackPressed,
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              ),

              const Spacer(),

              TextButton(
                key: const Key('appOnboardingSkipButton'),
                onPressed: isCompleting ? null : onSkipPressed,
                child: Text(
                  l10n.onboardingSkip,
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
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
          padding: const EdgeInsets.only(
            top: AppSpacing.space4,
            bottom: AppSpacing.space4,
          ),
          child: Row(
            children: [
              //
              // PAGE INDICATOR
              //
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _PageIndicator(
                    count: slides.length,
                    currentPage: currentPage,
                  ),
                ),
              ),

              const SizedBox(width: AppSpacing.space4),

              //
              // NEXT / GET STARTED
              //
              FilledButton(
                key: Key(
                  isFinalPage
                      ? 'appOnboardingFinishButton'
                      : 'appOnboardingNextButton',
                ),
                onPressed: isBusy ? null : onNextPressed,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.large),
                  ),
                ),
                child: isCompleting && isFinalPage
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isFinalPage
                                ? l10n.onboardingGetStarted
                                : l10n.onboardingNext,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          if (!isFinalPage) ...[
                            const SizedBox(width: AppSpacing.space2),
                            const Icon(Icons.arrow_forward_rounded, size: 20),
                          ],
                        ],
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
        final compactHeight = constraints.maxHeight < 440;
        final illustrationSize = compactHeight ? 144.0 : 240.0;
        final topSpacing = compactHeight
            ? AppSpacing.space2
            : AppSpacing.space4;
        final contentSpacing = compactHeight
            ? AppSpacing.space3
            : AppSpacing.space5;

        return SingleChildScrollView(
          key: Key('appOnboardingSlide-$index'),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space2,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: topSpacing),

                  //
                  // IMAGE / ILLUSTRATION
                  //
                  SizedBox(
                    height: illustrationSize,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: _SlideIllustration(icon: data.icon),
                    ),
                  ),

                  SizedBox(height: contentSpacing),

                  //
                  // TITLE
                  //
                  Text(
                    data.title,
                    key: Key('appOnboardingSlideTitle-$index'),
                    textAlign: TextAlign.center,
                    style: textTheme.headlineSmall?.copyWith(
                      fontSize: 26,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.space3),

                  //
                  // DESCRIPTION
                  //
                  Text(
                    data.description,
                    key: Key('appOnboardingSlideDescription-$index'),
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      height: 1.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),

                  SizedBox(height: topSpacing),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// ===============================================================
/// HERO WELCOME
/// Có thể thay bằng asset PNG/SVG thật sau
/// ===============================================================
final class _WelcomeIllustration extends StatelessWidget {
  const _WelcomeIllustration({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 210,
            height: 210,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(64),
            ),
          ),

          Image.asset(
            _brandLogoAsset,
            width: 112,
            height: 112,
            fit: BoxFit.contain,
            semanticLabel: context.l10n.appName,
          ),

          Positioned(
            bottom: 0,
            child: Container(
              width: 150,
              height: 16,
              decoration: BoxDecoration(
                color: colorScheme.shadow.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ===============================================================
/// ILLUSTRATION PAGE
/// ===============================================================
final class _SlideIllustration extends StatelessWidget {
  const _SlideIllustration({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(80),
            ),
            child: Center(
              child: Icon(icon, size: 112, color: colorScheme.primary),
            ),
          ),

          //
          // Shadow giống onboarding22 bên app Plant Buddy
          //
          Positioned(
            bottom: 10,
            child: Container(
              width: 170,
              height: 18,
              decoration: BoxDecoration(
                color: colorScheme.shadow.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
        ],
      ),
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

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (index) {
        final isActive = index == currentPage;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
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
    );
  }
}

final class _BrandLogo extends StatelessWidget {
  const _BrandLogo({this.size = 72, this.showBackground = true});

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
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;
}
