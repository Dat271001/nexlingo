import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';

final class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

final class _OnboardingPageState extends State<OnboardingPage> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages(context);
    return BlocBuilder<SessionBloc, SessionState>(
      builder: (context, sessionState) {
        final isCompleting =
            sessionState is SessionOnboardingRequired &&
            sessionState.isCompleting;
        return StatusBarRegion(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          child: Scaffold(
            body: SafeArea(
              child: Column(
                children: <Widget>[
                  _OnboardingTopBar(
                    canGoBack: _currentPage > 0,
                    isCompleting: isCompleting,
                    onBackPressed: _goBack,
                    onSkipPressed: () => _completeOnboarding(context),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: (index) {
                        setState(() => _currentPage = index);
                      },
                      itemCount: pages.length,
                      itemBuilder: (context, index) {
                        return _OnboardingSlide(data: pages[index]);
                      },
                    ),
                  ),
                  _OnboardingFooter(
                    currentPage: _currentPage,
                    pageCount: pages.length,
                    isCompleting: isCompleting,
                    onNextPressed: _currentPage == pages.length - 1
                        ? () => _completeOnboarding(context)
                        : _goNext,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<_OnboardingSlideData> _pages(BuildContext context) {
    final l10n = context.l10n;
    return <_OnboardingSlideData>[
      _OnboardingSlideData(
        title: l10n.onboardingPage1Title,
        description: l10n.onboardingPage1Description,
        illustration: _OnboardingIllustration.learningPath,
      ),
      _OnboardingSlideData(
        title: l10n.onboardingPage2Title,
        description: l10n.onboardingPage2Description,
        illustration: _OnboardingIllustration.dailyPractice,
      ),
      _OnboardingSlideData(
        title: l10n.onboardingPage3Title,
        description: l10n.onboardingPage3Description,
        illustration: _OnboardingIllustration.progress,
      ),
    ];
  }

  Future<void> _goNext() {
    return _pageController.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _goBack() {
    return _pageController.previousPage(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  void _completeOnboarding(BuildContext context) {
    context.read<SessionBloc>().add(const SessionOnboardingCompleted());
  }
}

final class _OnboardingTopBar extends StatelessWidget {
  const _OnboardingTopBar({
    required this.canGoBack,
    required this.isCompleting,
    required this.onBackPressed,
    required this.onSkipPressed,
  });

  final bool canGoBack;
  final bool isCompleting;
  final VoidCallback onBackPressed;
  final VoidCallback onSkipPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, 20, 0),
      child: Row(
        children: <Widget>[
          canGoBack
              ? IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: isCompleting ? null : onBackPressed,
                  icon: const Icon(Icons.arrow_back),
                )
              : const SizedBox.square(dimension: 48),
          const Spacer(),
          TextButton(
            onPressed: isCompleting ? null : onSkipPressed,
            child: Text(context.l10n.onboardingSkip),
          ),
        ],
      ),
    );
  }
}

final class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.data});

  final _OnboardingSlideData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compactHeight = constraints.maxHeight < 430;
        final illustrationSize = compactHeight ? 188.0 : 248.0;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          child: Column(
            children: <Widget>[
              Expanded(
                child: Center(
                  child: SizedBox.square(
                    dimension: illustrationSize,
                    child: CustomPaint(
                      painter: _LearningIllustrationPainter(
                        kind: data.illustration,
                        colorScheme: colorScheme,
                      ),
                    ),
                  ),
                ),
              ),
              Text(
                data.title,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  data.description,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.ink500,
                    height: 1.45,
                  ),
                ),
              ),
              SizedBox(height: compactHeight ? AppSpacing.md : AppSpacing.xxl),
            ],
          ),
        );
      },
    );
  }
}

final class _OnboardingFooter extends StatelessWidget {
  const _OnboardingFooter({
    required this.currentPage,
    required this.pageCount,
    required this.isCompleting,
    required this.onNextPressed,
  });

  final int currentPage;
  final int pageCount;
  final bool isCompleting;
  final VoidCallback onNextPressed;

  @override
  Widget build(BuildContext context) {
    final isLastPage = currentPage == pageCount - 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.sm,
        AppSpacing.xxl,
        AppSpacing.xl,
      ),
      child: Row(
        children: <Widget>[
          _PageIndicator(currentPage: currentPage, pageCount: pageCount),
          const Spacer(),
          FilledButton(
            onPressed: isCompleting ? null : onNextPressed,
            style: FilledButton.styleFrom(
              minimumSize: const Size(116, 40),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              shape: const StadiumBorder(),
            ),
            child: isCompleting
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        isLastPage
                            ? context.l10n.onboardingGetStarted
                            : context.l10n.onboardingNext,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

final class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.currentPage, required this.pageCount});

  final int currentPage;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    final activeColor = Theme.of(context).colorScheme.primary;
    return Row(
      children: List<Widget>.generate(pageCount, (index) {
        final active = index == currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: active ? 24 : 5,
          height: 5,
          margin: const EdgeInsets.only(right: AppSpacing.xs),
          decoration: BoxDecoration(
            color: active ? activeColor : activeColor.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}

final class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.title,
    required this.description,
    required this.illustration,
  });

  final String title;
  final String description;
  final _OnboardingIllustration illustration;
}

enum _OnboardingIllustration { learningPath, dailyPractice, progress }

final class _LearningIllustrationPainter extends CustomPainter {
  const _LearningIllustrationPainter({
    required this.kind,
    required this.colorScheme,
  });

  final _OnboardingIllustration kind;
  final ColorScheme colorScheme;

  @override
  void paint(Canvas canvas, Size size) {
    final primary = colorScheme.primary;
    final secondary = colorScheme.secondary;
    final accent = AppColors.info;
    final shadowPaint = Paint()
      ..color = AppColors.ink300.withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.82),
        width: size.width * 0.58,
        height: size.height * 0.08,
      ),
      shadowPaint,
    );

    switch (kind) {
      case _OnboardingIllustration.learningPath:
        _paintLearningPath(canvas, size, primary, secondary, accent);
      case _OnboardingIllustration.dailyPractice:
        _paintDailyPractice(canvas, size, primary, secondary, accent);
      case _OnboardingIllustration.progress:
        _paintProgress(canvas, size, primary, secondary, accent);
    }
  }

  void _paintLearningPath(
    Canvas canvas,
    Size size,
    Color primary,
    Color secondary,
    Color accent,
  ) {
    final pathPaint = Paint()
      ..color = primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.024
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(size.width * 0.22, size.height * 0.68)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.44,
        size.width * 0.46,
        size.height * 0.56,
        size.width * 0.5,
        size.height * 0.34,
      )
      ..cubicTo(
        size.width * 0.54,
        size.height * 0.15,
        size.width * 0.75,
        size.height * 0.3,
        size.width * 0.78,
        size.height * 0.14,
      );
    canvas.drawPath(path, pathPaint);

    _drawCircle(canvas, size, const Offset(0.22, 0.68), primary, 0.055);
    _drawCircle(canvas, size, const Offset(0.5, 0.34), secondary, 0.06);
    _drawCircle(canvas, size, const Offset(0.78, 0.14), accent, 0.055);

    final bookPaint = Paint()..color = const Color(0xFFFFF4D8);
    final bookRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.62),
        width: size.width * 0.34,
        height: size.height * 0.22,
      ),
      const Radius.circular(14),
    );
    canvas.drawRRect(bookRect, bookPaint);
    canvas.drawLine(
      Offset(size.width * 0.5, size.height * 0.52),
      Offset(size.width * 0.5, size.height * 0.72),
      Paint()
        ..color = primary.withValues(alpha: 0.35)
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      Offset(size.width * 0.4, size.height * 0.6),
      Offset(size.width * 0.47, size.height * 0.6),
      Paint()
        ..color = primary
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(size.width * 0.53, size.height * 0.65),
      Offset(size.width * 0.61, size.height * 0.65),
      Paint()
        ..color = primary
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintDailyPractice(
    Canvas canvas,
    Size size,
    Color primary,
    Color secondary,
    Color accent,
  ) {
    final phonePaint = Paint()..color = const Color(0xFFE9F8F3);
    final phoneRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.48),
        width: size.width * 0.38,
        height: size.height * 0.58,
      ),
      const Radius.circular(26),
    );
    canvas.drawRRect(phoneRect, phonePaint);
    canvas.drawRRect(
      phoneRect,
      Paint()
        ..color = primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    _drawChatBubble(canvas, size, const Offset(0.22, 0.28), primary, 'A');
    _drawChatBubble(canvas, size, const Offset(0.74, 0.38), accent, 'B');

    final micPaint = Paint()..color = primary;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width * 0.5, size.height * 0.5),
          width: size.width * 0.13,
          height: size.height * 0.24,
        ),
        const Radius.circular(16),
      ),
      micPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.55),
        width: size.width * 0.28,
        height: size.height * 0.26,
      ),
      0,
      3.14,
      false,
      Paint()
        ..color = secondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(size.width * 0.5, size.height * 0.69),
      Offset(size.width * 0.5, size.height * 0.76),
      Paint()
        ..color = secondary
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintProgress(
    Canvas canvas,
    Size size,
    Color primary,
    Color secondary,
    Color accent,
  ) {
    final cardPaint = Paint()..color = const Color(0xFFF0FDF4);
    final cardRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.55),
        width: size.width * 0.55,
        height: size.height * 0.4,
      ),
      const Radius.circular(22),
    );
    canvas.drawRRect(cardRect, cardPaint);
    canvas.drawRRect(
      cardRect,
      Paint()
        ..color = primary.withValues(alpha: 0.32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    _drawBar(canvas, size, 0.36, 0.65, 0.15, primary);
    _drawBar(canvas, size, 0.5, 0.65, 0.25, secondary);
    _drawBar(canvas, size, 0.64, 0.65, 0.34, accent);

    final trophyPaint = Paint()..color = const Color(0xFFFFC857);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width * 0.5, size.height * 0.26),
          width: size.width * 0.24,
          height: size.height * 0.2,
        ),
        const Radius.circular(18),
      ),
      trophyPaint,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.39),
        width: size.width * 0.06,
        height: size.height * 0.11,
      ),
      trophyPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width * 0.5, size.height * 0.46),
          width: size.width * 0.2,
          height: size.height * 0.06,
        ),
        const Radius.circular(12),
      ),
      trophyPaint,
    );
  }

  void _drawBar(
    Canvas canvas,
    Size size,
    double x,
    double baseline,
    double height,
    Color color,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * x - size.width * 0.04,
          size.height * (baseline - height),
          size.width * 0.08,
          size.height * height,
        ),
        const Radius.circular(10),
      ),
      Paint()..color = color,
    );
  }

  void _drawCircle(
    Canvas canvas,
    Size size,
    Offset normalizedCenter,
    Color color,
    double radius,
  ) {
    canvas.drawCircle(
      Offset(
        size.width * normalizedCenter.dx,
        size.height * normalizedCenter.dy,
      ),
      size.shortestSide * radius,
      Paint()..color = color,
    );
  }

  void _drawChatBubble(
    Canvas canvas,
    Size size,
    Offset normalizedCenter,
    Color color,
    String text,
  ) {
    final center = Offset(
      size.width * normalizedCenter.dx,
      size.height * normalizedCenter.dy,
    );
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: size.width * 0.24,
        height: size.height * 0.13,
      ),
      const Radius.circular(18),
    );
    canvas.drawRRect(rect, Paint()..color = color.withValues(alpha: 0.16));
    canvas.drawRRect(
      rect,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size.width * 0.07,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      center - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _LearningIllustrationPainter oldDelegate) {
    return oldDelegate.kind != kind || oldDelegate.colorScheme != colorScheme;
  }
}
