import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';

final class ProgressPage extends StatefulWidget {
  const ProgressPage({required this.repository, super.key});
  final VocabularyRepository repository;
  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

final class _ProgressPageState extends State<ProgressPage> {
  late final _cubit = VocabularyHomeCubit(repository: widget.repository);
  Future<void>? _stats, _summary;
  int _revision = VocabularyRevision.shared.state;
  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  Future<void> _readStats() =>
      _stats ??= _cubit.loadStats().whenComplete(() => _stats = null);
  Future<void> _readSummary() =>
      _summary ??= _cubit.loadSummary().whenComplete(() => _summary = null);
  Future<void> _refresh() => Future.wait([_readStats(), _readSummary()]);
  void _onReturn() {
    if (_revision == VocabularyRevision.shared.state) return;
    _revision = VocabularyRevision.shared.state;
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
    child: Scaffold(
      appBar: AppBar(title: Text(context.l10n.progressTab)),
      body: SafeArea(
        top: false,
        child: BlocBuilder<VocabularyHomeCubit, VocabularyHomeState>(
          bloc: _cubit,
          builder: (context, state) {
            final l = context.l10n;
            final stats = state.stats.data;
            final summary = state.summary.data;
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                key: const PageStorageKey('progressOverview'),
                physics: const AlwaysScrollableScrollPhysics(),
                padding: ContentConstraints.pagePadding(
                  MediaQuery.sizeOf(context).width,
                ),
                children: [
                  _section(
                    context,
                    title: l.progressSnapshot,
                    state: state.stats,
                    retry: _readStats,
                    metrics: [
                      (l.vocabXp, stats?.totalXp),
                      (l.vocabStreak, stats?.currentStreak),
                      (l.progressLongestStreak, stats?.longestStreak),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _section(
                    context,
                    title: l.vocabTitle,
                    state: state.summary,
                    retry: _readSummary,
                    metrics: [
                      (l.vocabTotal, summary?.total),
                      (l.vocabMastered, summary?.masteredCount),
                      (l.vocabLearning, summary?.learningCount),
                      (l.vocabReviewing, summary?.reviewingCount),
                      (l.vocabDue, summary?.dueTodayCount),
                    ],
                  ),
                  _link(
                    'progressVocabulary',
                    l.vocabProgress,
                    Icons.menu_book_rounded,
                    AppRoutes.progressVocabulary,
                  ),
                  const Divider(height: 32),
                  Text(
                    l.practicePronunciationLearningTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  _link(
                    'progressPronunciation',
                    l.ipaMasteryTitle,
                    Icons.graphic_eq,
                    AppRoutes.progressPronunciation,
                  ),
                  const Divider(height: 32),
                  Text(
                    l.progressHistorySection,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  _link(
                    'progressHistory',
                    l.vocabHistory,
                    Icons.history,
                    AppRoutes.progressHistory,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
  Widget _link(String key, String title, IconData icon, String path) =>
      ListTile(
        key: Key(key),
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.go(path),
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
          Row(
            children: [
              Expanded(child: Text(context.l10n.progressLoadFailure)),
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
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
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
                ),
            ],
          ),
        ),
      ],
    );
  }
}
