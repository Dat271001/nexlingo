import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/app_section_header.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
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
      appBar: nexLingoTabAppBar(context, title: Text(context.l10n.progressTab)),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () => _refresh(force: true),
          child: ListView(
            key: const PageStorageKey('progressOverview'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.space4,
              AppSpacing.space2,
              AppSpacing.space4,
              AppSpacing.space6,
            ),
            children: [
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
                    (context.l10n.vocabStreak, state.stats.data?.currentStreak),
                  ],
                  longestStreak: state.stats.data?.longestStreak,
                ),
              ),
              const SizedBox(height: AppSpacing.space4),
              BlocBuilder<VocabularyHomeCubit, VocabularyHomeState>(
                bloc: _cubit,
                buildWhen: (a, b) => a.summary != b.summary,
                builder: (context, state) =>
                    _summaryCard(context, state.summary),
              ),
              const SizedBox(height: AppSpacing.space6),
              AppSectionHeader(title: context.l10n.progressDetailsSection),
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
                    if (state.summary.data?.masteredCount case final int count)
                      '${context.l10n.vocabMastered}: $count',
                    if (state.summary.data?.dueTodayCount case final int count)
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
      ),
    ),
  );
  Widget _link(
    String key,
    String title,
    IconData icon,
    String path, {
    String? subtitle,
  }) {
    final theme = Theme.of(context);
    return _surface(
      context,
      key: Key(key),
      onTap: () => context.push(path),
      child: Row(
        children: [
          _iconBadge(context, icon),
          const SizedBox(width: AppSpacing.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.space1),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.space2),
          Icon(
            Icons.chevron_right_rounded,
            color: theme.colorScheme.primary,
            size: AppSpacing.space5,
          ),
        ],
      ),
    );
  }

  Widget _iconBadge(BuildContext context, IconData icon) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: AppSpacing.space10,
        height: AppSpacing.space10,
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        child: Icon(icon, color: colors.primary, size: AppSpacing.space6),
      ),
    );
  }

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
          style: Theme.of(context).textTheme.titleMedium,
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
          key: const Key('progressVocabularySummary'),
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
    Key? key,
    VoidCallback? onTap,
  }) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.large);
    final content = Padding(
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: child,
    );
    return NexLingoCard(
      key: key,
      level: NexLingoCardLevel.interactive,
      shadowColor: colors.primary.withValues(alpha: .1),
      borderRadius: radius,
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
    Color? foregroundColor,
  }) => [
    if (state.loading && state.data == null)
      const NexLingoSkeleton(rows: 1)
    else if (state.loading)
      LinearProgressIndicator(color: foregroundColor),
    if (state.failure != null)
      AppErrorFeedback(
        message: context.l10n.progressLoadFailure,
        errorIdentity: state.failure,
        retryLabel: context.l10n.tryAgain,
        onRetry: state.loading ? null : retry,
      ),
    if (!state.loading && state.failure == null && empty)
      Text(
        context.l10n.progressNoMetrics,
        style: TextStyle(color: foregroundColor),
      ),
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
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final background = dark ? colors.onPrimaryFixedVariant : colors.primary;
    final foreground = dark ? colors.primaryFixed : colors.onPrimary;
    final radius = BorderRadius.circular(AppRadius.xLarge);
    return NexLingoCard(
      key: const Key('progressOverviewCard'),
      level: NexLingoCardLevel.featured,
      color: background,
      shadowColor: background.withValues(alpha: .24),
      border: BorderSide.none,
      borderRadius: radius,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [background, colors.onPrimaryFixedVariant],
          ),
        ),
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                context.l10n.progressOverviewSection,
                style: theme.textTheme.titleMedium?.copyWith(color: foreground),
              ),
            ),
            const SizedBox(height: AppSpacing.space4),
            ..._feedback(
              context,
              state,
              retry,
              empty: present.isEmpty && longestStreak == null,
              foregroundColor: foreground,
            ),
            if (present.isNotEmpty)
              LayoutBuilder(
                builder: (context, constraints) {
                  final items = [
                    for (final metric in present)
                      Row(
                        key: Key(
                          metric.$1 == context.l10n.vocabXp
                              ? 'progressXp'
                              : 'progressStreak',
                        ),
                        children: [
                          _iconBadge(
                            context,
                            metric.$1 == context.l10n.vocabXp
                                ? Icons.star_rounded
                                : Icons.local_fire_department_rounded,
                          ),
                          const SizedBox(width: AppSpacing.space2),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${metric.$2}',
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: foreground,
                                      ),
                                ),
                                Text(
                                  metric.$1,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: foreground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ];
                  if (constraints.maxWidth < 280 ||
                      MediaQuery.textScalerOf(context).scale(14) > 18) {
                    return Column(
                      children: [
                        for (var i = 0; i < items.length; i++) ...[
                          if (i > 0) const SizedBox(height: AppSpacing.space4),
                          items[i],
                        ],
                      ],
                    );
                  }
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < items.length; i++) ...[
                          if (i > 0)
                            VerticalDivider(
                              width: AppSpacing.space6,
                              color: foreground.withValues(alpha: .2),
                            ),
                          Expanded(child: items[i]),
                        ],
                      ],
                    ),
                  );
                },
              ),
            if (longestStreak != null) ...[
              const SizedBox(height: AppSpacing.space3),
              Divider(height: 1, color: foreground.withValues(alpha: .2)),
              const SizedBox(height: AppSpacing.space3),
              Row(
                children: [
                  _iconBadge(context, Icons.emoji_events_outlined),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    flex: 4,
                    child: Text(
                      context.l10n.progressLongestStreak,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foreground,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Flexible(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        '$longestStreak',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: foreground,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
