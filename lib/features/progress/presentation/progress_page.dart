import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/shared/widgets/app_section_header.dart';
import 'package:nexlingo/shared/widgets/nexlingo_layered_content.dart';
import 'package:nexlingo/shared/widgets/nexlingo_notice.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class ProgressPage extends StatefulWidget {
  const ProgressPage({required this.repository, super.key});
  final VocabularyRepository repository;
  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

final class _ProgressPageState extends State<ProgressPage> {
  late final _cubit = VocabularyHomeCubit(repository: widget.repository);
  Future<void>? _stats, _summary;
  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  Future<void> _readStats({bool force = false}) => _stats ??= _cubit
      .loadStats(force: force)
      .whenComplete(() => _stats = null);
  Future<void> _readSummary({bool force = false}) => _summary ??= _cubit
      .loadSummary(force: force)
      .whenComplete(() => _summary = null);
  Future<void> _refresh({bool force = false}) =>
      Future.wait([_readStats(force: force), _readSummary(force: force)]);
  void _onReturn() {
    unawaited(_refresh());
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => VocabularyRouteScope(
    onReturn: _onReturn,
    onResume: _onReturn,
    child: Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: context.appColors.primarySubtle,
        title: Text(context.l10n.progressTab),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () => _refresh(force: true),
          child: ListView(
            key: const PageStorageKey('progressOverview'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              NexLingoLayeredContent(
                header: BlocBuilder<VocabularyHomeCubit, VocabularyHomeState>(
                  bloc: _cubit,
                  buildWhen: (a, b) => a.summary != b.summary,
                  builder: (context, state) =>
                      _summaryCard(context, state.summary),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppSectionHeader(
                      title: context.l10n.progressOverviewSection,
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    BlocBuilder<VocabularyHomeCubit, VocabularyHomeState>(
                      bloc: _cubit,
                      buildWhen: (previous, current) =>
                          previous.stats != current.stats,
                      builder: (context, state) => _section(
                        context,
                        state: state.stats,
                        retry: () => _readStats(force: true),
                        metrics: [
                          (context.l10n.vocabXp, state.stats.data?.totalXp),
                          (
                            context.l10n.vocabStreak,
                            state.stats.data?.currentStreak,
                          ),
                        ],
                        longestStreak: state.stats.data?.longestStreak,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space6),
                    AppSectionHeader(
                      title: context.l10n.progressDetailsSection,
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    BlocBuilder<VocabularyHomeCubit, VocabularyHomeState>(
                      bloc: _cubit,
                      buildWhen: (previous, current) =>
                          previous.summary != current.summary,
                      builder: (context, state) => _link(
                        'progressVocabulary',
                        context.l10n.vocabTitle,
                        Icons.menu_book_rounded,
                        AppRoutes.progressVocabulary,
                        subtitle: [
                          if (state.summary.data?.masteredCount
                              case final int count)
                            '${context.l10n.vocabMastered}: $count',
                          if (state.summary.data?.dueTodayCount
                              case final int count)
                            context.l10n.vocabDueCount(count),
                        ].join('\n'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    _link(
                      'progressPronunciation',
                      context.l10n.practicePronunciationLearningTitle,
                      Icons.mic_rounded,
                      AppRoutes.progressPronunciation,
                      subtitle: context.l10n.ipaMasteryTitle,
                    ),
                    const SizedBox(height: AppSpacing.space6),
                    AppSectionHeader(title: context.l10n.learnExplore),
                    const SizedBox(height: AppSpacing.space3),
                    _link(
                      'progressHistory',
                      context.l10n.vocabHistory,
                      Icons.history,
                      AppRoutes.progressHistory,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  Widget _link(
    String key,
    String title,
    IconData icon,
    String path, {
    String? subtitle,
  }) => NexLingoNavigationRow(
    key: Key(key),
    icon: icon,
    title: title,
    subtitle: subtitle == null || subtitle.isEmpty ? null : subtitle,
    onTap: () => context.push(path),
  );

  Widget _summaryCard(
    BuildContext context,
    VocabularyHomeSection<VocabularySummary> state,
  ) {
    final l = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final total = state.data?.total;
    final mastered = state.data?.masteredCount;
    final valid =
        total != null &&
        total > 0 &&
        mastered != null &&
        mastered >= 0 &&
        mastered <= total;
    final ratio = valid ? mastered / total : null;
    final description = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.learnProgressTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (ratio != null) ...[
          const SizedBox(height: AppSpacing.space2),
          Text(
            '${(ratio * 100).round()}%',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(color: colors.primary),
          ),
          Text(
            l.learnProgressCount(mastered!, total!),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.space3),
          LinearProgressIndicator(
            value: ratio,
            minHeight: AppSpacing.space2,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            semanticsLabel: l.learnProgressCount(mastered, total),
          ),
        ],
        if (total != null) ...[
          const SizedBox(height: AppSpacing.space2),
          Wrap(
            spacing: AppSpacing.space1,
            children: [Text('${l.vocabTotal}:'), Text('$total')],
          ),
        ],
        if (total == null && mastered != null)
          Text('${l.vocabMastered}: $mastered'),
      ],
    );
    final ring = ExcludeSemantics(
      child: SizedBox.square(
        dimension: AppSpacing.space20,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (ratio != null)
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: ratio,
                  strokeWidth: AppSpacing.space2,
                  backgroundColor: colors.outlineVariant,
                  strokeCap: StrokeCap.round,
                ),
              ),
            Icon(
              Icons.route_rounded,
              color: colors.primary,
              size: AppSpacing.space8,
            ),
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ..._feedback(
          context,
          state,
          () => _readSummary(force: true),
          empty: total == null && mastered == null,
        ),
        _surface(
          context,
          tinted: true,
          onTap: () => context.push(AppRoutes.progressVocabulary),
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 280 ||
                  MediaQuery.textScalerOf(context).scale(16) > 20) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        ring,
                        const Spacer(),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    description,
                  ],
                );
              }
              return Row(
                children: [
                  ring,
                  const SizedBox(width: AppSpacing.space4),
                  Expanded(child: description),
                  const SizedBox(width: AppSpacing.space2),
                  const Icon(Icons.chevron_right_rounded),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _surface(
    BuildContext context, {
    required Widget child,
    bool tinted = false,
    VoidCallback? onTap,
  }) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.large);
    final content = Padding(
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: child,
    );
    return Material(
      color: tinted ? Colors.transparent : colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: tinted
            ? BorderSide.none
            : BorderSide(color: colors.outlineVariant),
      ),
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, borderRadius: radius, child: content),
    );
  }

  List<Widget> _feedback<T>(
    BuildContext context,
    VocabularyHomeSection<T> state,
    Future<void> Function() retry, {
    required bool empty,
  }) => [
    if (state.loading && state.data == null)
      const NexLingoSkeleton(rows: 1)
    else if (state.loading)
      const LinearProgressIndicator(),
    if (state.failure != null)
      NexLingoNotice(
        message: context.l10n.progressLoadFailure,
        tone: NexLingoNoticeTone.error,
        action: TextButton(
          onPressed: state.loading ? null : retry,
          child: Text(context.l10n.tryAgain),
        ),
      ),
    if (!state.loading && state.failure == null && empty)
      Text(context.l10n.progressNoMetrics),
  ];

  Widget _section<T>(
    BuildContext context, {
    required VocabularyHomeSection<T> state,
    required Future<void> Function() retry,
    required List<(String, int?)> metrics,
    int? longestStreak,
  }) {
    final theme = Theme.of(context);
    final present = metrics.where((m) => m.$2 != null).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ..._feedback(
          context,
          state,
          retry,
          empty: present.isEmpty && longestStreak == null,
        ),
        LayoutBuilder(
          builder: (context, constraints) => Wrap(
            spacing: AppSpacing.space3,
            runSpacing: AppSpacing.space3,
            children: [
              for (final metric in present)
                SizedBox(
                  key: Key(
                    metric.$1 == context.l10n.vocabXp
                        ? 'progressXp'
                        : 'progressStreak',
                  ),
                  width:
                      constraints.maxWidth < 320 ||
                          MediaQuery.textScalerOf(context).scale(14) > 18
                      ? constraints.maxWidth
                      : (constraints.maxWidth - AppSpacing.space3) / 2,
                  child: _surface(
                    context,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: _metricHeight(
                          context,
                          constraints.maxWidth,
                          present,
                        ),
                      ),
                      child: Row(
                        children: [
                          ExcludeSemantics(
                            child: CircleAvatar(
                              backgroundColor:
                                  theme.colorScheme.tertiaryContainer,
                              foregroundColor:
                                  theme.colorScheme.onTertiaryContainer,
                              child: Icon(
                                metric.$1 == context.l10n.vocabXp
                                    ? Icons.star_rounded
                                    : Icons.local_fire_department_rounded,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.space3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${metric.$2}',
                                  style: theme.textTheme.headlineSmall,
                                ),
                                Text(metric.$1),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (longestStreak != null) ...[
          const SizedBox(height: AppSpacing.space3),
          Wrap(
            spacing: AppSpacing.space2,
            children: [
              Text(
                context.l10n.progressLongestStreak,
                style: theme.textTheme.bodyMedium,
              ),
              Text('$longestStreak', style: theme.textTheme.labelLarge),
            ],
          ),
        ],
      ],
    );
  }

  double _metricHeight(
    BuildContext context,
    double width,
    List<(String, int?)> metrics,
  ) {
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final stacked = width < 320 || scaler.scale(14) > 18;
    final tileWidth = stacked ? width : (width - AppSpacing.space3) / 2;
    final textWidth =
        (tileWidth - AppSpacing.space8 - AppSpacing.space10 - AppSpacing.space3)
            .clamp(1.0, double.infinity);
    var height = AppSpacing.space16 + AppSpacing.space2;
    // Equal row cards follow the tallest localized text, never a fixed text box.
    for (final metric in metrics) {
      double measure(String text, TextStyle? style) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textScaler: scaler,
          textDirection: Directionality.of(context),
        )..layout(maxWidth: textWidth);
        final result = painter.height;
        painter.dispose();
        return result;
      }

      final measured =
          measure('${metric.$2}', theme.textTheme.headlineSmall) +
          measure(metric.$1, theme.textTheme.bodyMedium);
      if (measured > height) height = measured;
    }
    return height;
  }
}
