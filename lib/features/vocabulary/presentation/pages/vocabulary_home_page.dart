import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';

final class VocabularyHomePage extends StatefulWidget {
  const VocabularyHomePage({required this.repository, super.key});
  final VocabularyRepository repository;
  @override
  State<VocabularyHomePage> createState() => _VocabularyHomePageState();
}

final class _VocabularyHomePageState extends State<VocabularyHomePage> {
  late final cubit = VocabularyHomeCubit(repository: widget.repository)..load();
  int revision = VocabularyRevision.shared.state;
  Future<void> _open(String path) async {
    await context.push<void>(path);
    if (mounted) _onReturn();
  }

  void _onReturn() {
    if (revision != VocabularyRevision.shared.state) {
      revision = VocabularyRevision.shared.state;
      unawaited(cubit.refreshProgress());
    }
  }

  @override
  void dispose() {
    unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => VocabularyRouteScope(
    onReturn: _onReturn,
    child: Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.vocabTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.speakingTitle,
            onPressed: () => _open(AppRoutes.speaking),
            icon: const Icon(Icons.record_voice_over_outlined),
          ),
          IconButton(
            tooltip: context.l10n.vocabHistory,
            onPressed: () => _open(AppRoutes.vocabularyGameHistory),
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: VocabularyBody(
        child: BlocBuilder<VocabularyHomeCubit, VocabularyHomeState>(
          bloc: cubit,
          builder: (context, state) => RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: ContentConstraints.pagePadding(
                MediaQuery.sizeOf(context).width,
              ),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _section(
                  context,
                  state.summary,
                  cubit.loadSummary,
                  (s) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        context.l10n.vocabReviewToday,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (s.dueTodayCount != null) ...[
                        const SizedBox(height: AppSpacing.space3),
                        Text(
                          s.dueTodayCount == 0
                              ? context.l10n.vocabReviewClear
                              : context.l10n.vocabDueCount(s.dueTodayCount!),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.space4),
                      FilledButton.icon(
                        key: const Key('vocabReviewNow'),
                        onPressed: () => _open(
                          s.dueTodayCount != null && s.dueTodayCount! > 0
                              ? AppRoutes.vocabularyReview
                              : AppRoutes.vocabularyWords,
                        ),
                        icon: Icon(
                          s.dueTodayCount != null && s.dueTodayCount! > 0
                              ? Icons.replay
                              : Icons.menu_book_outlined,
                        ),
                        label: Text(
                          s.dueTodayCount != null && s.dueTodayCount! > 0
                              ? context.l10n.vocabReviewNow
                              : context.l10n.vocabLearnWords,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space5),
                      Wrap(
                        spacing: AppSpacing.space5,
                        runSpacing: AppSpacing.space3,
                        children: [
                          if (s.total != null)
                            _metric(context.l10n.vocabTotal, s.total!),
                          if (s.newCount != null)
                            _metric(context.l10n.vocabNew, s.newCount!),
                          if (s.learningCount != null)
                            _metric(
                              context.l10n.vocabLearning,
                              s.learningCount!,
                            ),
                          if (s.reviewingCount != null)
                            _metric(
                              context.l10n.vocabReviewing,
                              s.reviewingCount!,
                            ),
                          if (s.masteredCount != null)
                            _metric(
                              context.l10n.vocabMastered,
                              s.masteredCount!,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                _section(
                  context,
                  state.stats,
                  cubit.loadStats,
                  (s) => Wrap(
                    spacing: AppSpacing.space5,
                    children: [
                      if (s.totalXp != null)
                        _metric(context.l10n.vocabXp, s.totalXp!),
                      if (s.currentStreak != null)
                        Text(context.l10n.vocabStreakDays(s.currentStreak!)),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.space6),
                Text(
                  context.l10n.vocabContinueLearning,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                _section(
                  context,
                  state.progress,
                  cubit.loadProgress,
                  (page) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final item in page.items)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(item.word),
                          subtitle: Text(
                            vocabularyStatusLabel(context, item.status),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _open(
                            AppRoutes.vocabularyDetail(item.vocabularyId),
                          ),
                        ),
                      TextButton.icon(
                        key: const Key('vocabBrowseWords'),
                        onPressed: () => _open(AppRoutes.vocabularyWords),
                        icon: const Icon(Icons.menu_book_outlined),
                        label: Text(context.l10n.vocabBrowseWords),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.space6),
                Text(
                  context.l10n.vocabLearnByTopic,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.space4),
                _section(
                  context,
                  state.topics,
                  cubit.loadTopics,
                  (page) => Column(
                    children: [
                      if (page.items.isEmpty)
                        VocabularyNotice(
                          message: context.l10n.vocabEmptyTopics,
                        ),
                      for (final topic in page.items)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.space3,
                          ),
                          child: VocabularyTopicTile(
                            topic: topic,
                            onTap: () =>
                                _open(AppRoutes.vocabularyTopic(topic.id)),
                          ),
                        ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _open(AppRoutes.vocabularyTopics),
                  icon: const Icon(Icons.grid_view_outlined),
                  label: Text(context.l10n.vocabAllTopics),
                ),
                const SizedBox(height: AppSpacing.space6),
                Text(
                  context.l10n.vocabQuickPractice,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.space3),
                for (final type in MiniGameType.values)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(vocabularyGameIcon(type)),
                    title: Text(vocabularyGameLabel(context, type)),
                    subtitle: Text(vocabularyGameDescription(context, type)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        _open(AppRoutes.vocabularyGame(type.backendValue)),
                  ),
                const Divider(height: AppSpacing.space8),
                Wrap(
                  spacing: AppSpacing.space4,
                  children: [
                    TextButton.icon(
                      onPressed: () => _open(AppRoutes.vocabularyFlashcards),
                      icon: const Icon(Icons.style_outlined),
                      label: Text(context.l10n.vocabFlashcards),
                    ),
                    TextButton.icon(
                      onPressed: () => _open(AppRoutes.vocabularyProgress),
                      icon: const Icon(Icons.insights_outlined),
                      label: Text(context.l10n.vocabProgress),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  Widget _metric(String label, int value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('$value', style: Theme.of(context).textTheme.titleLarge),
      Text(label),
    ],
  );
  Widget _section<T>(
    BuildContext context,
    VocabularyHomeSection<T> section,
    Future<void> Function() retry,
    Widget Function(T) content,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (section.loading) const LinearProgressIndicator(),
      if (section.failure != null)
        VocabularyNotice(
          message: context.l10n.vocabLoadError,
          error: true,
          onRetry: retry,
        ),
      if (section.data != null) content(section.data as T),
    ],
  );
}
