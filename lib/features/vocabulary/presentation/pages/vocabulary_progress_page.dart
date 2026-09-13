import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_list_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_progress_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';

final class VocabularyProgressPage extends StatefulWidget {
  const VocabularyProgressPage({required this.repository, super.key});
  final VocabularyRepository repository;
  @override
  State<VocabularyProgressPage> createState() => _VocabularyProgressPageState();
}

final class _VocabularyProgressPageState extends State<VocabularyProgressPage> {
  late final cubit = VocabularyProgressCubit(repository: widget.repository)
    ..load();
  @override
  void dispose() {
    unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.vocabProgress)),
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
                Wrap(
                  spacing: AppSpacing.space2,
                  children: [
                    ChoiceChip(
                      label: Text(context.l10n.vocabAllStatuses),
                      selected: cubit.selectedStatus == null,
                      onSelected: (_) => cubit.selectStatus(null),
                    ),
                    for (final status in VocabularyStatus.values.where(
                      (s) => s != VocabularyStatus.unknown,
                    ))
                      ChoiceChip(
                        label: Text(vocabularyStatusLabel(context, status)),
                        selected: cubit.selectedStatus == status,
                        onSelected: (_) => cubit.selectStatus(status),
                      ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.vocabDueOnly),
                  value: cubit.dueOnly,
                  onChanged: cubit.setDueOnly,
                ),
              ],
            ),
          ),
      itemBuilder: (context, item) => ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(item.word),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(vocabularyStatusLabel(context, item.status)),
            if (item.nextReviewAt != null)
              Text(
                '${context.l10n.vocabNextReview}: ${MaterialLocalizations.of(context).formatMediumDate(item.nextReviewAt!.toLocal())}',
              ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () =>
            context.push(AppRoutes.vocabularyDetail(item.vocabularyId)),
      ),
    ),
  );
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
    appBar: AppBar(title: Text(context.l10n.vocabHistory)),
    body: VocabularyPagedBody<MiniGameHistoryItem>(
      cubit: cubit,
      emptyMessage: context.l10n.vocabEmptyHistory,
      itemBuilder: (context, item) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.gameType == null
                  ? context.l10n.vocabGames
                  : vocabularyGameLabel(context, item.gameType!),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (item.topicName != null) Text(item.topicName!),
            if (item.playedAt != null)
              Text(
                MaterialLocalizations.of(
                  context,
                ).formatMediumDate(item.playedAt!.toLocal()),
              ),
            Wrap(
              spacing: AppSpacing.space4,
              children: [
                if (item.xpEarned != null)
                  Text(context.l10n.vocabEarnedXp(item.xpEarned!)),
                if (item.durationSeconds != null)
                  Text(context.l10n.vocabSeconds(item.durationSeconds!)),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
