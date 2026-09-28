import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_practice_history_item.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_history_cubit.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_score_color_chip.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

final class IpaHistoryScreen extends StatelessWidget {
  const IpaHistoryScreen({required this.phonemeId, this.repository, super.key});

  final int? phonemeId;
  final PronunciationLearningRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<IpaHistoryCubit>(
      create: (_) => IpaHistoryCubit(
        repository: repository ?? getIt<PronunciationLearningRepository>(),
      )..load(phonemeId ?? -1),
      child: const _IpaHistoryView(),
    );
  }
}

final class _IpaHistoryView extends StatelessWidget {
  const _IpaHistoryView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.ipaHistoryTitle)),
      body: SafeArea(
        top: false,
        child: BlocBuilder<IpaHistoryCubit, IpaHistoryState>(
          builder: (context, state) {
            return switch (state.status) {
              IpaHistoryStatus.initial ||
              IpaHistoryStatus.loading => SingleChildScrollView(
                key: const Key('ipaHistoryLoading'),
                padding: ContentConstraints.pagePadding(
                  MediaQuery.sizeOf(context).width,
                ),
                child: NexLingoSkeleton(label: context.l10n.ipaHistoryTitle),
              ),
              IpaHistoryStatus.invalidRoute => AppEmptyState(
                key: const Key('ipaHistoryInvalidRoute'),
                icon: Icons.search_off_outlined,
                title: context.l10n.ipaDetailInvalidRouteTitle,
                message: context.l10n.ipaDetailInvalidRouteMessage,
                action: FilledButton.icon(
                  onPressed: () =>
                      context.go(AppRoutes.pronunciationIpaLibrary),
                  icon: const Icon(Icons.library_books_outlined),
                  label: Text(context.l10n.ipaLibraryTitle),
                ),
              ),
              IpaHistoryStatus.failure => AppErrorState(
                key: const Key('ipaHistoryFailure'),
                title: context.l10n.ipaHistoryErrorTitle,
                message: state.failure?.message ?? context.l10n.errorUnexpected,
                onRetry: () => context.read<IpaHistoryCubit>().retry(),
                retryLabel: context.l10n.tryAgain,
                retryButtonKey: const Key('ipaHistoryRetryButton'),
              ),
              IpaHistoryStatus.ready when state.items.isEmpty => _EmptyHistory(
                phonemeId: state.phonemeId,
              ),
              IpaHistoryStatus.ready => _LoadedHistory(items: state.items),
            };
          },
        ),
      ),
    );
  }
}

final class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({required this.phonemeId});

  final int? phonemeId;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      key: const Key('ipaHistoryEmpty'),
      icon: Icons.history_outlined,
      title: context.l10n.ipaHistoryEmptyTitle,
      message: context.l10n.ipaHistoryEmptyMessage,
      action: phonemeId == null
          ? null
          : FilledButton.icon(
              key: const Key('ipaHistoryBackToDetail'),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.pronunciationIpaDetail(phonemeId!));
                }
              },
              icon: const Icon(Icons.arrow_back_rounded),
              label: Text(context.l10n.ipaHistoryBackToDetail),
            ),
    );
  }
}

final class _LoadedHistory extends StatelessWidget {
  const _LoadedHistory({required this.items});

  final List<IpaPracticeHistoryItem> items;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, info) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ContentConstraints.pageMaxWidth,
            ),
            child: ListView.separated(
              key: const Key('ipaHistoryLoaded'),
              padding: ContentConstraints.pagePadding(info.width),
              itemCount: items.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.space3),
              itemBuilder: (context, index) {
                final item = items[index];
                return _IpaHistoryItemCard(
                  key: Key('ipaHistoryItem-${item.id}'),
                  item: item,
                );
              },
            ),
          ),
        );
      },
    );
  }
}

final class _IpaHistoryItemCard extends StatelessWidget {
  const _IpaHistoryItemCard({required this.item, super.key});

  final IpaPracticeHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _colors(context);
    final title =
        _trimmedOrNull(item.word) ??
        _trimmedOrNull(item.ipaTranscription) ??
        '#${item.id}';
    final subtitle = _trimmedOrNull(item.ipaTranscription);
    final scoreRows = <Widget>[
      if (item.overallScore != null)
        _ScoreRow(
          label: context.l10n.ipaPracticeOverallScore,
          value: _formatScore(item.overallScore!),
        ),
      if (item.fluencyScore != null)
        _ScoreRow(
          label: context.l10n.ipaPracticeFluencyScore,
          value: _formatScore(item.fluencyScore!),
        ),
      if (item.completenessScore != null)
        _ScoreRow(
          label: context.l10n.ipaPracticeCompletenessScore,
          value: _formatScore(item.completenessScore!),
        ),
      if (item.stressCorrect != null)
        _ScoreRow(
          label: item.stressCorrect!
              ? context.l10n.ipaHistoryStressCorrect
              : context.l10n.ipaHistoryStressNeedsPractice,
          value: null,
        ),
      if (item.practicedAt != null)
        _ScoreRow(
          label: context.l10n.ipaHistoryPracticedAt(
            _formatDate(context, item.practicedAt!),
          ),
          value: null,
        ),
    ];

    return Material(
      color: colors.surfaceRaised,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outline),
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colors.title,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (subtitle != null && subtitle != title) ...<Widget>[
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          subtitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                IpaScoreColorChip(color: item.scoreColor),
              ],
            ),
            if (scoreRows.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.space4),
              ...scoreRows,
            ],
          ],
        ),
      ),
    );
  }
}

final class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _colors(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space2),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.body),
            ),
          ),
          if (value != null)
            Text(
              value!,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.title,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}

AppColorScheme _colors(BuildContext context) {
  return Theme.of(context).extension<AppColorScheme>() ??
      AppColorScheme.light();
}

String _formatScore(num score) {
  return score % 1 == 0 ? score.toInt().toString() : score.toString();
}

String _formatDate(BuildContext context, DateTime value) {
  final localeName = Localizations.localeOf(context).toString();
  return intl.DateFormat.yMMMd(localeName).add_jm().format(value);
}

String? _trimmedOrNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
