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

  final bool hasStarted;
  final bool isStarting;
  final bool isCompleting;
  final VoidCallback onStartPressed;
  final VoidCallback onCompleted;

  @override
  State<AppOnboardingPage> createState() => _AppOnboardingPageState();
}

final class _AppOnboardingPageState extends State<AppOnboardingPage> {
  int _currentSlide = 0;

  bool get _isBusy => widget.isStarting || widget.isCompleting;

  @override
  void didUpdateWidget(covariant AppOnboardingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.hasStarted && widget.hasStarted) {
      _currentSlide = 0;
    }
    if (!widget.hasStarted && _currentSlide != 0) {
      _currentSlide = 0;
    }
  }

  void _start() {
    if (_isBusy) return;
    widget.onStartPressed();
  }

  void _complete() {
    if (_isBusy) return;
    widget.onCompleted();
  }

  void _next() {
    if (_isBusy || _currentSlide >= _slides(context).length - 1) return;
    setState(() => _currentSlide += 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return StatusBarRegion(
      backgroundColor: theme.colorScheme.surface,
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                child: Center(
                  child: ConstrainedBox(
                    key: const Key('appOnboardingContent'),
                    constraints: BoxConstraints(
                      maxWidth: SharedConstraints.compactFormMaxWidth,
                      minHeight:
                          (constraints.maxHeight - AppSpacing.screenPadding * 2)
                              .clamp(0, double.infinity)
                              .toDouble(),
                    ),
                    child: widget.hasStarted
                        ? _SlideFlow(
                            currentSlide: _currentSlide,
                            slides: _slides(context),
                            isCompleting: widget.isCompleting,
                            onSkip: _complete,
                            onNext: _next,
                            onFinish: _complete,
                          )
                        : _Welcome(
                            title: l10n.appOnboardingWelcomeTitle,
                            description: l10n.appOnboardingWelcomeDescription,
                            isStarting: widget.isStarting,
                            onStartPressed: _start,
                          ),
                  ),
                ),
              );
            },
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

final class _Welcome extends StatelessWidget {
  const _Welcome({
    required this.title,
    required this.description,
    required this.isStarting,
    required this.onStartPressed,
  });

  final String title;
  final String description;
  final bool isStarting;
  final VoidCallback onStartPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      key: const Key('appOnboardingWelcome'),
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _BrandLogo(),
        const SizedBox(height: AppSpacing.space6),
        Text(
          title,
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        Text(
          description,
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.space8),
        FilledButton(
          key: const Key('appOnboardingStartButton'),
          onPressed: isStarting ? null : onStartPressed,
          child: isStarting
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(context.l10n.appOnboardingStart),
        ),
      ],
    );
  }
}

final class _SlideFlow extends StatelessWidget {
  const _SlideFlow({
    required this.currentSlide,
    required this.slides,
    required this.isCompleting,
    required this.onSkip,
    required this.onNext,
    required this.onFinish,
  });

  final int currentSlide;
  final List<_SlideData> slides;
  final bool isCompleting;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isFinalSlide = currentSlide == slides.length - 1;
    return Column(
      key: const Key('appOnboardingSlidePageView'),
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _IntroSlide(index: currentSlide, data: slides[currentSlide]),
        const SizedBox(height: AppSpacing.space6),
        Row(
          children: List<Widget>.generate(slides.length, (index) {
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 4,
                margin: EdgeInsetsDirectional.only(
                  end: index == slides.length - 1 ? 0 : AppSpacing.space2,
                ),
                decoration: BoxDecoration(
                  color: index == currentSlide
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: AppSpacing.space6),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.space3,
          runSpacing: AppSpacing.space3,
          children: <Widget>[
            TextButton(
              key: const Key('appOnboardingSkipButton'),
              onPressed: isCompleting ? null : onSkip,
              child: Text(l10n.onboardingSkip),
            ),
            if (isFinalSlide)
              FilledButton(
                key: const Key('appOnboardingFinishButton'),
                onPressed: isCompleting ? null : onFinish,
                child: isCompleting
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.onboardingGetStarted),
              )
            else
              FilledButton(
                key: const Key('appOnboardingNextButton'),
                onPressed: isCompleting ? null : onNext,
                child: Text(l10n.onboardingNext),
              ),
          ],
        ),
      ],
    );
  }
}

final class _IntroSlide extends StatelessWidget {
  const _IntroSlide({required this.index, required this.data});

  final int index;
  final _SlideData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    return Column(
      key: Key('appOnboardingSlide-$index'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _BrandLogo(),
        const SizedBox(height: AppSpacing.space6),
        Align(
          alignment: Alignment.center,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Icon(
                data.icon,
                color: theme.colorScheme.onPrimaryContainer,
                size: 28,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space5),
        Text(
          data.title,
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: AppSpacing.space3),
        Text(
          data.description,
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge,
        ),
      ],
    );
  }
}

final class _BrandLogo extends StatelessWidget {
  const _BrandLogo();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.center,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Image.asset(
            _brandLogoAsset,
            key: const Key('appOnboardingBrandLogo'),
            width: 72,
            height: 72,
            fit: BoxFit.contain,
            semanticLabel: context.l10n.appName,
          ),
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
