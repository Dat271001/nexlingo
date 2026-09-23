import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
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
      appBar: AppBar(title: Text(context.l10n.progressTab)),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () => _refresh(force: true),
          child: ListView(
            key: const PageStorageKey('progressOverview'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: ContentConstraints.pagePadding(
              MediaQuery.sizeOf(context).width,
            ),
            children: [
              BlocBuilder<VocabularyHomeCubit, VocabularyHomeState>(
                bloc: _cubit,
                buildWhen: (previous, current) =>
                    previous.stats != current.stats,
                builder: (context, state) => NexLingoSummaryBand(
                  child: _section(
                    context,
                    title: context.l10n.progressSnapshot,
                    state: state.stats,
                    retry: () => _readStats(force: true),
                    metrics: [
                      (context.l10n.vocabXp, state.stats.data?.totalXp),
                      (
                        context.l10n.vocabStreak,
                        state.stats.data?.currentStreak,
                      ),
                      (
                        context.l10n.progressLongestStreak,
                        state.stats.data?.longestStreak,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              BlocBuilder<VocabularyHomeCubit, VocabularyHomeState>(
                bloc: _cubit,
                buildWhen: (previous, current) =>
                    previous.summary != current.summary,
                builder: (context, state) => _section(
                  context,
                  title: context.l10n.vocabTitle,
                  state: state.summary,
                  retry: () => _readSummary(force: true),
                  metrics: [
                    (context.l10n.vocabTotal, state.summary.data?.total),
                    (
                      context.l10n.vocabMastered,
                      state.summary.data?.masteredCount,
                    ),
                  ],
                ),
              ),
              _link(
                'progressVocabulary',
                context.l10n.vocabProgress,
                Icons.menu_book_rounded,
                AppRoutes.progressVocabulary,
              ),
              const Divider(height: 32),
              Text(
                context.l10n.practicePronunciationLearningTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              _link(
                'progressPronunciation',
                context.l10n.ipaMasteryTitle,
                Icons.graphic_eq,
                AppRoutes.progressPronunciation,
              ),
              const Divider(height: 32),
              Text(
                context.l10n.progressHistorySection,
                style: Theme.of(context).textTheme.titleMedium,
              ),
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
  Widget _link(String key, String title, IconData icon, String path) =>
      NexLingoNavigationRow(
        key: Key(key),
        icon: icon,
        title: title,
        onTap: () => context.push(path),
      );
  Widget _section<T>(
    BuildContext context, {
    required String title,
    required VocabularyHomeSection<T> state,
    required Future<void> Function() retry,
    required List<(String, int?)> metrics,
  }) {
    final theme = Theme.of(context);
    final present = metrics.where((m) => m.$2 != null).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        if (state.loading) const LinearProgressIndicator(),
        if (state.failure != null)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(context.l10n.progressLoadFailure),
              TextButton(
                onPressed: state.loading ? null : retry,
                child: Text(context.l10n.tryAgain),
              ),
            ],
          ),
        if (!state.loading && state.failure == null && present.isEmpty)
          Text(context.l10n.progressNoMetrics),
        LayoutBuilder(
          builder: (context, constraints) => Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final metric in present)
                SizedBox(
                  width:
                      constraints.maxWidth < 280 ||
                          MediaQuery.textScalerOf(context).scale(14) > 18
                      ? constraints.maxWidth
                      : (constraints.maxWidth - 12) / 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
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
                ),
            ],
          ),
        ),
      ],
    );
  }
}
