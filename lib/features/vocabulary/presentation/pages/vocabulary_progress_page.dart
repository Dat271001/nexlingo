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
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_list_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_progress_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/game_history_body.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_games_app_bar.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';

final class VocabularyProgressPage extends StatefulWidget {
  const VocabularyProgressPage({required this.repository, super.key});
  final VocabularyRepository repository;
  @override
  State<VocabularyProgressPage> createState() => _VocabularyProgressPageState();
}

final class _VocabularyProgressPageState extends State<VocabularyProgressPage> {
  late final cubit = VocabularyProgressCubit(repository: widget.repository)
    ..load();
  Future<void> _openWord(int id) async {
    final revision = VocabularyRevision.shared.state;
    await context.push<void>(AppRoutes.vocabularyDetail(id));
    if (mounted && revision != VocabularyRevision.shared.state) {
      await cubit.refresh();
    }
  }

  @override
  void dispose() {
    unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: nexLingoAppBar(context, title: Text(context.l10n.vocabProgress)),
    body: VocabularyPagedBody<VocabularyProgress>(
      cubit: cubit,
      emptyMessage: context.l10n.vocabEmptyProgress,
      header:
          BlocBuilder<
            VocabularyProgressCubit,
            VocabularyPageState<VocabularyProgress>
          >(
            bloc: cubit,
            builder: (context, _) => Column(
              children: [
                _StatusFilter(
                  selected: cubit.selectedStatus,
                  onSelected: cubit.selectStatus,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.vocabDueOnly),
                  value: cubit.dueOnly,
                  onChanged: cubit.setDueOnly,
                ),
                const SizedBox(height: AppSpacing.space2),
              ],
            ),
          ),
      itemBuilder: (context, item) =>
          _ProgressCard(item: item, onTap: () => _openWord(item.vocabularyId)),
    ),
  );
}

final class _StatusFilter extends StatelessWidget {
  const _StatusFilter({required this.selected, required this.onSelected});
  final VocabularyStatus? selected;
  final ValueChanged<VocabularyStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SingleChildScrollView(
      key: const PageStorageKey('vocabProgressFilter'),
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: AppSpacing.space2,
        children: [
          for (final status in [
            null,
            ...VocabularyStatus.values.where(
              (s) => s != VocabularyStatus.unknown,
            ),
          ])
            ChoiceChip(
              key: Key('vocabProgressFilter-${status?.name ?? 'all'}'),
              label: Text(
                status == null
                    ? context.l10n.vocabAllStatuses
                    : vocabularyStatusLabel(context, status),
              ),
              selected: selected == status,
              onSelected: (_) => onSelected(status),
              showCheckmark: true,
              checkmarkColor: colors.primary,
              iconTheme: const IconThemeData(size: 16),
              labelStyle: theme.textTheme.labelLarge?.copyWith(
                color: selected == status
                    ? colors.primary
                    : colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

final class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.item, required this.onTap});
  final VocabularyProgress item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(AppRadius.large);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space3),
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: colors.outlineVariant.withValues(alpha: .35)),
        ),
        child: InkWell(
          key: Key('vocabProgress-${item.id}'),
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: VocabularyWordTitle(word: item.word)),
                    const SizedBox(width: AppSpacing.space2),
                    ExcludeSemantics(
                      child: Icon(
                        Icons.chevron_right_rounded,
                        color: colors.onSurfaceVariant,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space2),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: VocabularyStatusBadge(status: item.status),
                ),
                if (item.nextReviewAt case final nextReview?) ...[
                  const SizedBox(height: AppSpacing.space3),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          Icons.event_outlined,
                          size: 18,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      Expanded(
                        child: Text(
                          '${context.l10n.vocabNextReview}: ${MaterialLocalizations.of(context).formatMediumDate(nextReview.toLocal())}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class VocabularyGameHistoryPage extends StatefulWidget {
  const VocabularyGameHistoryPage({required this.repository, super.key});
  final VocabularyRepository repository;
  @override
  State<VocabularyGameHistoryPage> createState() =>
      _VocabularyGameHistoryPageState();
}

final class _VocabularyGameHistoryPageState
    extends State<VocabularyGameHistoryPage> {
  late final cubit = VocabularyGameHistoryCubit(repository: widget.repository)
    ..load();
  @override
  void dispose() {
    unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: vocabularyGamesAppBar(context, context.l10n.vocabHistory),
    body: VocabularyBody(
      child:
          BlocBuilder<
            VocabularyGameHistoryCubit,
            VocabularyPageState<MiniGameHistoryItem>
          >(
            bloc: cubit,
            builder: (context, state) => GameHistoryBody(
              state: state,
              onRefresh: cubit.refresh,
              onLoadMore: cubit.loadMore,
              onPlay: () => context.push(AppRoutes.vocabularyGames),
            ),
          ),
    ),
  );
}
