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

final class _HomeQuickActionsState extends State<HomeQuickActions> {
  static const _itemCount = 3;
  static const _loopOrigin = _itemCount * 1000;
  PageController? _controller;
  final _page = ValueNotifier(1);
  int _physicalPage = _loopOrigin + 1;
  bool _opening = false;

  @override
  void dispose() {
    _controller?.dispose();
    _page.dispose();
    super.dispose();
  }

  Future<void> _open(String route) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      await context.push<void>(route);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  void _select(int index) {
    final current = _controller?.page?.round() ?? _physicalPage;
    final delta =
        (index - current % _itemCount + _itemCount ~/ 2) % _itemCount -
        _itemCount ~/ 2;
    final target = current + delta;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller?.jumpToPage(target);
    } else {
      _controller?.animateToPage(
        target,
        duration: AppMetrics.navigationChange,
        curve: Curves.easeInOutCubic,
      );
    }
  }

  bool _recenter(ScrollEndNotification notification) {
    if (notification.depth != 0) return false;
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
            final viewportFraction = constraints.maxWidth > 650
                ? 520 / constraints.maxWidth
                : .84;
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
            final width =
                constraints.maxWidth * viewportFraction - AppSpacing.space3;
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
            return SizedBox(
              height: height + AppSpacing.space4,
              child: NotificationListener<ScrollEndNotification>(
                onNotification: _recenter,
                child: PageView.builder(
                  key: const Key('homeSuggestions'),
                  controller: _controller,
                  allowImplicitScrolling: true,
                  onPageChanged: (index) {
                    _physicalPage = index;
                    _page.value = index % items.length;
                  },
                  itemBuilder: (context, index) {
                    final item = items[index % items.length];
                    return AnimatedBuilder(
                      animation: _controller!,
                      builder: (context, child) {
                        final page = _controller!.hasClients
                            ? _controller!.page ?? _physicalPage.toDouble()
                            : _physicalPage.toDouble();
                        final distance = (page - index).abs().clamp(0.0, 1.0);
                        return Transform.scale(
                          key: Key('homeBannerScale-${item.id}'),
                          scaleY: 1 - .14 * distance,
                          child: child,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space3 / 2,
                          vertical: AppSpacing.space2,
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
            );
          },
        ),
        ValueListenableBuilder<int>(
          valueListenable: _page,
          builder: (context, page, _) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < items.length; i++)
                Semantics(
                  selected: page == i,
                  child: IconButton(
                    key: Key('homeBannerDot-${items[i].id}'),
                    tooltip: items[i].title,
                    onPressed: () => _select(i),
                    style: IconButton.styleFrom(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      minimumSize: const Size(24, 48),
                    ),
                    constraints: const BoxConstraints.tightFor(
                      width: 24,
                      height: 48,
                    ),
                    padding: EdgeInsets.zero,
                    icon: AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : AppMetrics.navigationChange,
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: page == i
                            ? theme.colorScheme.primary
                            : theme.colorScheme.primary.withValues(alpha: .32),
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
