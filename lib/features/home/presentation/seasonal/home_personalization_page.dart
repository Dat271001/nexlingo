import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/foundations/app_typography.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/system_ui/app_system_ui_overlay.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';

import '../../domain/home_season.dart';
import 'home_season_cubit.dart';
import 'home_season_presentation.dart';
import 'seasonal_home_header.dart';

final class HomePersonalizationPage extends StatefulWidget {
  const HomePersonalizationPage({super.key});
  @override
  State<HomePersonalizationPage> createState() =>
      _HomePersonalizationPageState();
}

final class _HomePersonalizationPageState
    extends State<HomePersonalizationPage> {
  late final HomeSeasonCubit _cubit;
  late final PageController _pages;
  late HomeSeason _draft;
  late bool _ready;
  bool _submitting = false;
  bool _selecting = false;
  int _selectionEpoch = 0;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<HomeSeasonCubit>();
    _draft = _cubit.state.season;
    _ready = _cubit.state.ready;
    _pages = PageController(initialPage: _draft.index);
    if (!_ready) unawaited(_restore());
  }

  Future<void> _restore() async {
    await _cubit.load();
    if (!mounted || _cubit.isClosed) return;
    setState(() {
      _draft = _cubit.state.season;
      _ready = true;
    });
    if (_pages.hasClients) _pages.jumpToPage(_draft.index);
  }

  void _back() => context.canPop() ? context.pop() : context.go(AppRoutes.home);

  Future<void> _apply() async {
    if (!_ready || _submitting || _draft == _cubit.state.season) return;
    setState(() => _submitting = true);
    final changed = _draft != _cubit.state.season;
    final saved = await _cubit.apply(_draft);
    if (!mounted || _cubit.isClosed) return;
    setState(() => _submitting = false);
    if (!saved) {
      AppNotification.showError(message: context.l10n.homeSeasonSaveError);
      return;
    }
    final message = context.l10n.homeSeasonSaved;
    _back();
    if (changed) AppNotification.showSuccess(message: message);
  }

  Future<void> _select(HomeSeason season) async {
    if (!_ready || _submitting) return;
    final epoch = ++_selectionEpoch;
    setState(() {
      _draft = season;
      _selecting = true;
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(season.index);
    } else {
      await _pages.animateToPage(
        season.index,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
    if (mounted && epoch == _selectionEpoch) _selecting = false;
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final applied = _ready && _draft == _cubit.state.season;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);

    final colors = theme.colorScheme;
    final neutralTheme = theme.copyWith(
      appBarTheme: theme.appBarTheme.copyWith(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        iconTheme: IconThemeData(color: colors.onSurface),
        titleTextStyle:
            (theme.appBarTheme.titleTextStyle ??
                    AppTypography.appBarTitle(colors.onSurface))
                .copyWith(color: colors.onSurface),
        systemOverlayStyle: AppSystemUiOverlay.statusBar(
          backgroundColor: colors.surface,
          navigationBarIconBrightness: theme.brightness == Brightness.dark
              ? Brightness.light
              : Brightness.dark,
        ),
      ),
    );
    Widget preview(HomeSeason season) => Padding(
      padding: const EdgeInsets.all(AppSpacing.space5),
      child: DecoratedBox(
        key: ValueKey('seasonPreviewFrame-${season.name}'),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.outlineVariant),
          borderRadius: BorderRadius.circular(AppRadius.x2Large),
        ),
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.x2Large - 1),
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: SeasonalHomeHeader(
                  artwork: _ready ? season.artwork : null,
                  ambientEnabled: season == _draft,
                  transitionColor: colors.surface,
                  onPersonalize: () {},
                  onUpgrade: () {},
                  onNotifications: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Theme(
      data: neutralTheme,
      child: Builder(
        builder: (context) => LayoutBuilder(
          builder: (context, constraints) {
            // Keep the standard title readable at large accessibility scales.
            final titleStyle = neutralTheme.appBarTheme.titleTextStyle!;
            final titlePainter =
                TextPainter(
                  text: TextSpan(
                    text: l.homePersonalizationTitle,
                    style: titleStyle,
                  ),
                  textDirection: Directionality.of(context),
                  textScaler: MediaQuery.textScalerOf(context),
                )..layout(
                  maxWidth:
                      (constraints.maxWidth -
                              MediaQuery.paddingOf(context).horizontal -
                              AppMetrics.appBarHeight -
                              AppSpacing.space4 * 2)
                          .clamp(1, double.infinity),
                );
            final titleLines = titlePainter.computeLineMetrics().length;
            final toolbarHeight = (titlePainter.height + AppSpacing.space4)
                .clamp(AppMetrics.appBarHeight, double.infinity);
            titlePainter.dispose();
            return PopScope(
              canPop: !_submitting,
              child: Scaffold(
                key: const Key('homePersonalizationPage'),
                backgroundColor: colors.surface,
                appBar: nexLingoAppBar(
                  context,
                  centerTitle: false,
                  actions: const [],
                  leadingWidth: AppMetrics.appBarHeight,
                  titleSpacing: AppSpacing.space4,
                  toolbarHeight: toolbarHeight,
                  title: Text(
                    l.homePersonalizationTitle,
                    style: titleStyle,
                    maxLines: titleLines,
                  ),
                  leading: IconButton(
                    key: const Key('homePersonalizationBack'),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    icon: const BackButtonIcon(),
                    onPressed: _submitting ? null : _back,
                  ),
                ),
                body: SafeArea(
                  top: false,
                  bottom: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: ContentConstraints.formMaxWidth,
                      ),
                      child: NotificationListener<ScrollStartNotification>(
                        onNotification: (notification) {
                          if (notification.dragDetails != null) {
                            _selectionEpoch++;
                            _selecting = false;
                          }
                          return false;
                        },
                        child: PageView.builder(
                          key: const Key('homeSeasonCarousel'),
                          controller: _pages,
                          itemCount: HomeSeason.values.length,
                          physics: _submitting || !_ready
                              ? const NeverScrollableScrollPhysics()
                              : const PageScrollPhysics(),
                          onPageChanged: (index) {
                            if (!_submitting && !_selecting) {
                              setState(() => _draft = HomeSeason.values[index]);
                            }
                          },
                          itemBuilder: (context, index) {
                            final season = HomeSeason.values[index];
                            return LayoutBuilder(
                              builder: (context, constraints) =>
                                  SingleChildScrollView(
                                    key: ValueKey(
                                      'seasonPreview-${season.name}',
                                    ),
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minHeight: constraints.maxHeight,
                                      ),
                                      child: Center(child: preview(season)),
                                    ),
                                  ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                bottomNavigationBar: SafeArea(
                  top: false,
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: ContentConstraints.formMaxWidth,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final season in HomeSeason.values) ...[
                                  if (season != HomeSeason.spring)
                                    const SizedBox(width: AppSpacing.space2),
                                  Expanded(
                                    child: _SeasonThumbnail(
                                      season: season,
                                      selected: _draft == season,
                                      duration: duration,
                                      onTap: !_ready || _submitting
                                          ? null
                                          : () => _select(season),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: AppSpacing.space3),
                            NexLingoPrimaryButton(
                              buttonKey: const Key('applyHomeSeason'),
                              label: applied
                                  ? l.homeSeasonApplied
                                  : l.homeSeasonApply,
                              icon: Icons.check_rounded,
                              loading: _submitting,
                              onPressed: _ready && !applied ? _apply : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

final class _SeasonThumbnail extends StatelessWidget {
  const _SeasonThumbnail({
    required this.season,
    required this.selected,
    required this.duration,
    required this.onTap,
  });
  final HomeSeason season;
  final bool selected;
  final Duration duration;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final label = season.label(context.l10n);
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      key: ValueKey('chooseSeason-${season.name}'),
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.large),
          overlayColor: WidgetStatePropertyAll(
            colors.primary.withValues(alpha: .08),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space1),
            child: Column(
              children: [
                AnimatedContainer(
                  duration: duration,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: selected ? colors.primary : colors.outlineVariant,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.large),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    child: AspectRatio(
                      aspectRatio: 1.15,
                      child: LayoutBuilder(
                        builder: (context, constraints) => Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              season.artwork,
                              fit: BoxFit.cover,
                              alignment: Alignment.centerRight,
                              cacheWidth:
                                  (constraints.maxWidth *
                                          MediaQuery.devicePixelRatioOf(
                                            context,
                                          ))
                                      .ceil()
                                      .clamp(1, 320),
                              excludeFromSemantics: true,
                              errorBuilder: (_, _, _) =>
                                  const ColoredBox(color: AppColors.blue20),
                            ),
                            if (selected)
                              Positioned(
                                bottom: 3,
                                right: 3,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: colors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(2),
                                    child: Icon(
                                      Icons.check_rounded,
                                      size: 14,
                                      color: colors.onPrimary,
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
                const SizedBox(height: AppSpacing.space2),
                SizedBox(
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: selected
                            ? colors.primary
                            : colors.onSurfaceVariant,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
