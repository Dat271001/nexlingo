import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_home_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class VocabularyHomePage extends StatefulWidget {
  const VocabularyHomePage({required this.repository, super.key});
  final VocabularyRepository repository;
  @override
  State<VocabularyHomePage> createState() => _VocabularyHomePageState();
}

final class _VocabularyHomePageState extends State<VocabularyHomePage> {
  late final cubit = VocabularyHomeCubit(repository: widget.repository);
  Future<void>? _reading;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  // The overview needs only summary counts; catalogs load at their destinations.
  Future<void> _refresh({bool force = false}) => _reading ??= cubit
      .loadSummary(force: force)
      .whenComplete(() => _reading = null);

  Future<void> _open(String path) async {
    if (path == AppRoutes.vocabularyProgress ||
        path == AppRoutes.vocabularyGameHistory) {
      context.go(path);
      return;
    }
    await context.push<void>(path);
    if (mounted) _onReturn();
  }

  void _onReturn() => unawaited(_refresh());

  @override
  void dispose() {
    unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => VocabularyRouteScope(
    onReturn: _onReturn,
    onResume: _onReturn,
    child: Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.learningTab),
        actions: [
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
          buildWhen: (previous, current) => previous.summary != current.summary,
          builder: (context, state) {
            final l = context.l10n;
            final summary = state.summary.data;
            final due = summary?.dueTodayCount;
            final hasDue = due != null && due > 0;
            return RefreshIndicator(
              onRefresh: () => _refresh(force: true),
              child: ListView(
                key: const PageStorageKey('learnOverview'),
                padding: ContentConstraints.pagePadding(
                  MediaQuery.sizeOf(context).width,
                ),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  if (state.summary.loading) const LinearProgressIndicator(),
                  if (state.summary.failure != null)
                    VocabularyNotice(
                      message: l.vocabLoadError,
                      error: true,
                      onRetry: () => _refresh(force: true),
                    ),
                  NexLingoFeatureCard(
                    key: const Key('vocabBrowseWords'),
                    icon: Icons.auto_stories_rounded,
                    title: l.vocabTitle,
                    subtitle: l.homeVocabularySubtitle,
                    metric: summary?.total == null
                        ? null
                        : l.vocabWordCount(summary!.total!),
                    onTap: () => _open(AppRoutes.vocabularyWords),
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  NexLingoFeatureCard(
                    key: const Key('vocabReviewNow'),
                    icon: Icons.replay_rounded,
                    accent: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.teal500
                        : AppColors.teal700,
                    title: l.vocabReviewTitle,
                    subtitle: l.homeReviewHint,
                    metric: due == null
                        ? null
                        : due == 0
                        ? l.vocabReviewClear
                        : l.vocabDueCount(due),
                    onTap: () => _open(
                      hasDue
                          ? AppRoutes.vocabularyReview
                          : AppRoutes.vocabularyWords,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  NexLingoFeatureCard(
                    key: const Key('learnGames'),
                    icon: Icons.sports_esports_rounded,
                    accent: AppColors.accentDark,
                    title: l.vocabGames,
                    subtitle: l.homeGamesSubtitle,
                    onTap: () => _open(AppRoutes.vocabularyGames),
                  ),
                  const SizedBox(height: AppSpacing.space5),
                  NexLingoNavigationRow(
                    key: const Key('learnTopics'),
                    icon: Icons.grid_view_outlined,
                    title: l.vocabAllTopics,
                    onTap: () => _open(AppRoutes.vocabularyTopics),
                  ),
                  const Divider(height: 1),
                  NexLingoNavigationRow(
                    key: const Key('learnFlashcards'),
                    icon: Icons.style_outlined,
                    title: l.vocabFlashcards,
                    onTap: () => _open(AppRoutes.vocabularyFlashcards),
                  ),
                  const Divider(height: 1),
                  NexLingoNavigationRow(
                    icon: Icons.insights_outlined,
                    title: l.vocabProgress,
                    onTap: () => _open(AppRoutes.vocabularyProgress),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}
