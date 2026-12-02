import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class HomeQuickActions extends StatefulWidget {
  const HomeQuickActions({required this.due, super.key});
  final int? due;
  @override
  State<HomeQuickActions> createState() => _HomeQuickActionsState();
}

final class _HomeQuickActionsState extends State<HomeQuickActions>
    with WidgetsBindingObserver {
  static const _itemCount = 3;
  static const _loopOrigin = _itemCount * 1000;
  PageController? _controller;
  int _physicalPage = _loopOrigin + 1;
  bool _opening = false;
  Timer? _autoAdvance;
  bool _motionEnabled = false;
  bool _touching = false;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _foreground =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motionEnabled =
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context) &&
        !MediaQuery.accessibleNavigationOf(context);
    _scheduleAdvance();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _scheduleAdvance();
  }

  void _scheduleAdvance() {
    _autoAdvance?.cancel();
    if (!_motionEnabled || !_foreground || _opening || _touching) return;
    _autoAdvance = Timer(const Duration(seconds: 5), () async {
      final controller = _controller;
      final box = context.findRenderObject();
      final visible =
          box is RenderBox &&
          box.hasSize &&
          (box.localToGlobal(Offset.zero) & box.size).overlaps(
            Offset.zero & MediaQuery.sizeOf(context),
          );
      if (visible &&
          ModalRoute.of(context)?.isCurrent != false &&
          controller != null &&
          controller.hasClients &&
          !controller.position.isScrollingNotifier.value) {
        await controller.nextPage(
          duration: const Duration(milliseconds: 360),
          curve: Curves.easeOutCubic,
        );
      }
      if (mounted) _scheduleAdvance();
    });
  }

  @override
  void dispose() {
    _autoAdvance?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _open(String route) async {
    if (_opening) return;
    setState(() => _opening = true);
    _scheduleAdvance();
    try {
      await context.push<void>(route);
    } finally {
      if (mounted) {
        setState(() => _opening = false);
        _scheduleAdvance();
      }
    }
  }

  bool _recenter(ScrollEndNotification notification) {
    if (notification.depth != 0) return false;
    _scheduleAdvance();
    final controller = _controller;
    // Rebase only after scrolling settles; identical neighbours hide the jump.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          controller != _controller ||
          controller == null ||
          !controller.hasClients ||
          controller.position.isScrollingNotifier.value) {
        return;
      }
      final current = controller.page!.round();
      final target = _loopOrigin + current % _itemCount;
      if (current != target) {
        _physicalPage = target;
        controller.jumpToPage(target);
      }
    });
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final due = widget.due;
    final items = <_BannerData>[
      _BannerData(
        id: 'homeRecommendationAction',
        title: l.homeReviewWords,
        subtitle: due != null && due > 0
            ? l.vocabDueCount(due)
            : l.homeVocabularySubtitle,
        label: l.homeVocabularySection,
        tint: const Color(0xFFD5F4EA),
        image: 'home_banner_vocabulary.png',
        route: due != null && due > 0
            ? AppRoutes.vocabularyReview
            : AppRoutes.vocabularyWords,
        action: due != null && due > 0 ? l.homeReviewNow : l.homeDiscover,
      ),
      _BannerData(
        id: 'homeQuick-speaking',
        title: l.homeBannerSpeakingTitle,
        subtitle: l.homeBannerSpeakingBody,
        label: l.homeBannerSpeakingLabel,
        tint: const Color(0xFFB9E3FF),
        image: 'home_banner_speaking.png',
        route: AppRoutes.speaking,
        action: l.homeBannerTry,
      ),
      _BannerData(
        id: 'homeQuick-pronunciation',
        title: l.homeQuickPronunciation,
        subtitle: l.homePronunciationSubtitle,
        label: l.homeBannerPronunciationLabel,
        tint: const Color(0xFFDCE5FF),
        image: 'home_banner_pronunciation.png',
        route: AppRoutes.pronunciationList,
        action: l.homeBegin,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.space5),
        SafeArea(
          top: false,
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppMetrics.homeContentMaxWidth + 40,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space5,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final title = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lightbulb_outline_rounded,
                          size: AppMetrics.icon,
                          color: theme.colorScheme.onSurface,
                        ),
                        const SizedBox(width: AppSpacing.space2),
                        Flexible(
                          child: Text(
                            l.homeSuggestions,
                            key: const Key('homeSuggestionsTitle'),
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ],
                    );
                    final more = TextButton(
                      key: const Key('homeExploreMore'),
                      onPressed: () => context.go(AppRoutes.practice),
                      child: Text(l.homeBannerExplore),
                    );
                    if (constraints.maxWidth < 320 ||
                        MediaQuery.textScalerOf(context).scale(14) > 18) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          title,
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: more,
                          ),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: title),
                        more,
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
        LayoutBuilder(
          builder: (context, constraints) {
            final safePadding = MediaQuery.paddingOf(context);
            final safeStart = Directionality.of(context) == TextDirection.ltr
                ? safePadding.left
                : safePadding.right;
            final startInset =
                safeStart +
                AppSpacing.space5 +
                math.max(
                  0.0,
                  (constraints.maxWidth -
                          safePadding.horizontal -
                          (AppMetrics.homeContentMaxWidth + 40)) /
                      2,
                );
            final viewportWidth = constraints.maxWidth - startInset;
            final pageWidth = constraints.maxWidth > 650
                ? 520.0
                : constraints.maxWidth * .84;
            final viewportFraction = pageWidth / viewportWidth;
            if (_controller == null ||
                (_controller!.viewportFraction - viewportFraction).abs() >
                    .001) {
              final old = _controller;
              _controller = PageController(
                initialPage: _physicalPage,
                viewportFraction: viewportFraction,
              );
              if (old != null) {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => old.dispose(),
                );
              }
            }
            final width = pageWidth - AppSpacing.space3;
            final expandedText =
                MediaQuery.textScalerOf(context).scale(14) > 18;
            final textWidth =
                (width - AppSpacing.space4 * 2) * (expandedText ? 1 : .58);
            final labelHeight = _maxTextHeight(
              context,
              items.map((e) => e.label),
              textWidth,
              theme.textTheme.labelSmall,
            );
            final titleHeight = _maxTextHeight(
              context,
              items.map((e) => e.title),
              textWidth,
              theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            );
            final subtitleHeight = _maxTextHeight(
              context,
              items.map((e) => e.subtitle),
              textWidth,
              theme.textTheme.bodyMedium,
            );
            final actionHeight = math.max(
              AppMetrics.touchTarget,
              _maxTextHeight(
                    context,
                    items.map((e) => e.action),
                    textWidth - 24,
                    theme.textTheme.labelLarge,
                  ) +
                  16,
            );
            final height =
                16 +
                labelHeight +
                6 +
                titleHeight +
                4 +
                subtitleHeight +
                4 +
                actionHeight;
            return Padding(
              padding: EdgeInsetsDirectional.only(start: startInset),
              child: SizedBox(
                height: height + AppSpacing.space4,
                child: Listener(
                  onPointerDown: (_) {
                    _touching = true;
                    _scheduleAdvance();
                  },
                  onPointerUp: (_) {
                    _touching = false;
                    _scheduleAdvance();
                  },
                  onPointerCancel: (_) {
                    _touching = false;
                    _scheduleAdvance();
                  },
                  child: NotificationListener<ScrollEndNotification>(
                    onNotification: _recenter,
                    child: PageView.builder(
                      key: const Key('homeSuggestions'),
                      controller: _controller,
                      padEnds: false,
                      allowImplicitScrolling: true,
                      onPageChanged: (index) {
                        _physicalPage = index;
                      },
                      itemBuilder: (context, index) {
                        final item = items[index % items.length];
                        return AnimatedBuilder(
                          animation: _controller!,
                          builder: (context, child) {
                            final page = _controller!.hasClients
                                ? _controller!.page ?? _physicalPage.toDouble()
                                : _physicalPage.toDouble();
                            final distance = (page - index).abs().clamp(
                              0.0,
                              1.0,
                            );
                            return Transform.scale(
                              key: Key('homeBannerScale-${item.id}'),
                              scaleY: 1 - .14 * distance,
                              child: child,
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: AppSpacing.space3,
                              top: AppSpacing.space2,
                              bottom: AppSpacing.space2,
                            ),
                            child: _PromotionBanner(
                              data: item,
                              labelHeight: labelHeight,
                              titleHeight: titleHeight,
                              subtitleHeight: subtitleHeight,
                              actionHeight: actionHeight,
                              textWidth: textWidth,
                              expandedText: expandedText,
                              onTap: _opening ? null : () => _open(item.route),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.space2),
      ],
    );
  }
}

double _maxTextHeight(
  BuildContext context,
  Iterable<String> values,
  double width,
  TextStyle? style,
) {
  return values.fold<double>(0, (maximum, value) {
    final painter = TextPainter(
      text: TextSpan(text: value, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: width);
    final height = painter.height;
    painter.dispose();
    return math.max(maximum, height);
  });
}

final class _BannerData {
  const _BannerData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.label,
    required this.image,
    required this.route,
    required this.action,
    required this.tint,
  });
  final String id, title, subtitle, label, image, route, action;
  final Color tint;
}

final class _PromotionBanner extends StatelessWidget {
  const _PromotionBanner({
    required this.data,
    required this.textWidth,
    required this.expandedText,
    required this.onTap,
    required this.labelHeight,
    required this.titleHeight,
    required this.subtitleHeight,
    required this.actionHeight,
  });
  final _BannerData data;
  final double textWidth;
  final bool expandedText;
  final VoidCallback? onTap;
  final double labelHeight, titleHeight, subtitleHeight, actionHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.x2Large),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: .12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        key: Key(data.id),
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.x2Large),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color.alphaBlend(
                      data.tint.withValues(alpha: dark ? .06 : .25),
                      colors.surface,
                    ),
                    Color.alphaBlend(
                      data.tint.withValues(alpha: dark ? .16 : .85),
                      colors.surface,
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: .42,
                heightFactor: .94,
                child: Opacity(
                  opacity: expandedText ? .12 : 1,
                  child: Image.asset(
                    'assets/images/${data.image}',
                    fit: BoxFit.contain,
                    cacheWidth: 600,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
            InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space4,
                  vertical: AppSpacing.space2,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SizedBox(
                    width: textWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: labelHeight,
                          child: Text(
                            data.label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: titleHeight,
                          child: Text(
                            data.title,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space1),
                        SizedBox(
                          height: subtitleHeight,
                          child: Text(
                            data.subtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space1),
                        SizedBox(
                          height: actionHeight,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: FilledButton(
                              onPressed: onTap,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 36),
                                tapTargetSize: MaterialTapTargetSize.padded,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.space3,
                                  vertical: AppSpacing.space2,
                                ),
                                textStyle: theme.textTheme.labelLarge,
                                shape: const StadiumBorder(),
                              ),
                              child: Text(
                                data.action,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
