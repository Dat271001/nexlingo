import 'dart:async';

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
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_history_cubit.dart';
import 'package:nexlingo/features/pronunciation/presentation/screens/ipa_history_detail_screen.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_assessment_presentation.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_score_color_chip.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

final class IpaHistoryScreen extends StatelessWidget {
  const IpaHistoryScreen({
    required this.phonemeId,
    this.initialExampleWordId,
    this.repository,
    this.audioPlaybackRepository,
    super.key,
  });

  final int? phonemeId;
  final int? initialExampleWordId;
  final PronunciationLearningRepository? repository;
  final AudioPlaybackRepository? audioPlaybackRepository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<IpaHistoryCubit>(
      create: (_) => IpaHistoryCubit(
        repository: repository ?? getIt<PronunciationLearningRepository>(),
      )..load(phonemeId ?? -1, exampleWordId: initialExampleWordId),
      child: _IpaHistoryView(
        phonemeId: phonemeId,
        initialExampleWordId: initialExampleWordId,
        repository: repository,
        audioPlaybackRepository: audioPlaybackRepository,
      ),
    );
  }
}

final class _IpaHistoryView extends StatefulWidget {
  const _IpaHistoryView({
    required this.phonemeId,
    this.initialExampleWordId,
    this.repository,
    this.audioPlaybackRepository,
  });

  final int? phonemeId;
  final int? initialExampleWordId;
  final PronunciationLearningRepository? repository;
  final AudioPlaybackRepository? audioPlaybackRepository;

  @override
  State<_IpaHistoryView> createState() => _IpaHistoryViewState();
}

final class _IpaHistoryViewState extends State<_IpaHistoryView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant _IpaHistoryView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.phonemeId != widget.phonemeId ||
        oldWidget.initialExampleWordId != widget.initialExampleWordId) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      unawaited(
        context.read<IpaHistoryCubit>().load(
          widget.phonemeId ?? -1,
          exampleWordId: widget.initialExampleWordId,
        ),
      );
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.extentAfter <= 240) {
      unawaited(context.read<IpaHistoryCubit>().loadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<IpaHistoryCubit, IpaHistoryState>(
      listenWhen: (previous, current) =>
          previous.failure != current.failure &&
          current.failure != null &&
          current.status == IpaHistoryStatus.ready &&
          current.items.isNotEmpty,
      listener: (context, state) {
        AppNotification.showError(
          message:
              ipaLocalizedApiFailureMessage(context, state.failure) ??
              state.failure?.message ??
              context.l10n.errorUnexpected,
        );
      },
      child: Scaffold(
        appBar: nexLingoAppBar(
          context,
          title: Text(context.l10n.ipaHistoryTitle),
        ),
        body: SafeArea(
          top: false,
          child: BlocBuilder<IpaHistoryCubit, IpaHistoryState>(
            builder: (context, state) {
              return switch (state.status) {
                IpaHistoryStatus.initial || IpaHistoryStatus.loading => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (_shouldShowFilterBar(state))
                      _WordFilterBar(
                        state: state,
                        onSelected: _onFilterSelected,
                      ),
                    Expanded(
                      child: SingleChildScrollView(
                        key: const Key('ipaHistoryLoading'),
                        padding: ContentConstraints.pagePadding(
                          MediaQuery.sizeOf(context).width,
                        ),
                        child: NexLingoSkeleton(
                          label: context.l10n.ipaHistoryTitle,
                        ),
                      ),
                    ),
                  ],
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
                IpaHistoryStatus.failure => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (_shouldShowFilterBar(state))
                      _WordFilterBar(
                        state: state,
                        onSelected: _onFilterSelected,
                      ),
                    Expanded(
                      child: AppErrorState(
                        key: const Key('ipaHistoryFailure'),
                        title: context.l10n.ipaHistoryErrorTitle,
                        message:
                            ipaLocalizedApiFailureMessage(
                              context,
                              state.failure,
                            ) ??
                            state.failure?.message ??
                            context.l10n.errorUnexpected,
                        onRetry: () => context.read<IpaHistoryCubit>().retry(),
                        retryLabel: context.l10n.tryAgain,
                        retryButtonKey: const Key('ipaHistoryRetryButton'),
                      ),
                    ),
                  ],
                ),
                IpaHistoryStatus.ready when state.items.isEmpty => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (_shouldShowFilterBar(state))
                      _WordFilterBar(
                        state: state,
                        onSelected: _onFilterSelected,
                      ),
                    Expanded(
                      child: NexLingoRefreshIndicator(
                        onRefresh: () =>
                            context.read<IpaHistoryCubit>().refresh(),
                        child: const CustomScrollView(
                          physics: AlwaysScrollableScrollPhysics(),
                          slivers: <Widget>[
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: _EmptyHistory(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                IpaHistoryStatus.ready => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (_shouldShowFilterBar(state))
                      _WordFilterBar(
                        state: state,
                        onSelected: _onFilterSelected,
                      ),
                    Expanded(
                      child: _LoadedHistory(
                        state: state,
                        scrollController: _scrollController,
                        onOpenDetail: (item) => _openDetail(context, item),
                      ),
                    ),
                  ],
                ),
              };
            },
          ),
        ),
      ),
    );
  }

  bool _shouldShowFilterBar(IpaHistoryState state) {
    return state.wordOptions.length >= 2 || state.exampleWordId != null;
  }

  void _onFilterSelected(int? exampleWordId) {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    unawaited(
      context.read<IpaHistoryCubit>().setExampleWordFilter(exampleWordId),
    );
  }

  Future<void> _openDetail(
    BuildContext context,
    IpaPracticeHistoryItem item,
  ) async {
    final resolvedPhonemeId =
        item.phonemeId ??
        context.read<IpaHistoryCubit>().state.phonemeId ??
        widget.phonemeId;
    bool? shouldRefresh;

    final router = GoRouter.maybeOf(context);
    if (router != null &&
        resolvedPhonemeId != null &&
        resolvedPhonemeId > 0 &&
        widget.repository == null) {
      shouldRefresh = await context.push<bool>(
        AppRoutes.pronunciationIpaHistoryDetail(resolvedPhonemeId, item.id),
      );
    } else {
      shouldRefresh = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => IpaHistoryDetailScreen(
            phonemeId: resolvedPhonemeId,
            practiceId: item.id,
            repository: widget.repository,
            audioPlaybackRepository: widget.audioPlaybackRepository,
          ),
        ),
      );
    }

    if (shouldRefresh == true && context.mounted) {
      unawaited(context.read<IpaHistoryCubit>().refresh());
    }
  }
}

final class _WordFilterBar extends StatelessWidget {
  const _WordFilterBar({required this.state, required this.onSelected});

  final IpaHistoryState state;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, info) {
        final horizontalPadding = ContentConstraints.pagePadding(
          info.width,
        ).horizontal;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ContentConstraints.pageMaxWidth,
            ),
            child: SingleChildScrollView(
              key: const Key('ipaHistoryWordFilterBar'),
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.fromLTRB(
                horizontalPadding / 2,
                AppSpacing.space3,
                horizontalPadding / 2,
                AppSpacing.space1,
              ),
              child: Row(
                children: <Widget>[
                  ChoiceChip(
                    key: const Key('ipaHistoryWordFilter-all'),
                    label: Text(context.l10n.ipaHistoryFilterAllWords),
                    selected: state.exampleWordId == null,
                    onSelected: (_) => onSelected(null),
                  ),
                  for (final option in state.wordOptions) ...<Widget>[
                    const SizedBox(width: AppSpacing.space2),
                    ChoiceChip(
                      key: Key('ipaHistoryWordFilter-${option.exampleWordId}'),
                      label: Text(option.label),
                      selected: state.exampleWordId == option.exampleWordId,
                      onSelected: (_) => onSelected(option.exampleWordId),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

final class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      key: const Key('ipaHistoryEmpty'),
      icon: Icons.history_outlined,
      title: context.l10n.ipaHistoryEmptyTitle,
      message: context.l10n.ipaHistoryEmptyMessage,
    );
  }
}

final class _LoadedHistory extends StatelessWidget {
  const _LoadedHistory({
    required this.state,
    required this.scrollController,
    required this.onOpenDetail,
  });

  final IpaHistoryState state;
  final ScrollController scrollController;
  final ValueChanged<IpaPracticeHistoryItem> onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final hasFooter = state.isLoadingMore || state.loadMoreFailure != null;
    final itemCount = state.items.length + (hasFooter ? 1 : 0);

    return ResponsiveBuilder(
      builder: (context, info) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ContentConstraints.pageMaxWidth,
            ),
            child: NexLingoRefreshIndicator(
              onRefresh: () => context.read<IpaHistoryCubit>().refresh(),
              child: ListView.separated(
                key: const Key('ipaHistoryLoaded'),
                controller: scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: ContentConstraints.pagePadding(info.width),
                itemCount: itemCount,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.space3),
                itemBuilder: (context, index) {
                  if (index >= state.items.length) {
                    return _LoadMoreFooter(state: state);
                  }
                  final item = state.items[index];
                  return _IpaHistoryItemCard(
                    key: Key('ipaHistoryItem-${item.id}'),
                    item: item,
                    onTap: () => onOpenDetail(item),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

final class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({required this.state});

  final IpaHistoryState state;

  @override
  Widget build(BuildContext context) {
    if (state.isLoadingMore) {
      return const Padding(
        key: Key('ipaHistoryLoadingMore'),
        padding: EdgeInsets.symmetric(vertical: AppSpacing.space4),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final failure = state.loadMoreFailure;
    if (failure == null) {
      return const SizedBox.shrink();
    }

    final colors = _colors(context);
    final theme = Theme.of(context);
    final message =
        ipaLocalizedApiFailureMessage(context, failure) ??
        context.l10n.ipaHistoryLoadMoreError;

    return DecoratedBox(
      key: const Key('ipaHistoryLoadMoreError'),
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        border: Border.all(color: colors.outline),
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.body),
            ),
            const SizedBox(height: AppSpacing.space2),
            Align(
              child: OutlinedButton.icon(
                key: const Key('ipaHistoryLoadMoreRetryButton'),
                onPressed: () =>
                    context.read<IpaHistoryCubit>().retryLoadMore(),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(context.l10n.tryAgain),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _IpaHistoryItemCard extends StatelessWidget {
  const _IpaHistoryItemCard({
    required this.item,
    required this.onTap,
    super.key,
  });

  final IpaPracticeHistoryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _colors(context);
    final title =
        _trimmedOrNull(item.word) ??
        _trimmedOrNull(item.ipaTranscription) ??
        '#${item.id}';
    final subtitle = _trimmedOrNull(item.ipaTranscription);
    final meaningVi = _trimmedOrNull(item.meaningVi);
    final scoreLevelLabel = ipaScoreLevelLabel(context, item.scoreLevel);
    final scoreRows = <Widget>[
      if (item.overallScore != null)
        _ScoreRow(
          label: context.l10n.ipaPracticeOverallScore,
          value: _formatScore(item.overallScore!),
        ),
      if (scoreLevelLabel != null)
        _ScoreRow(label: scoreLevelLabel, value: null),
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
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
                        if (meaningVi != null) ...<Widget>[
                          const SizedBox(height: AppSpacing.space1),
                          Text(
                            meaningVi,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.body,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  IpaScoreColorChip(color: item.scoreColor),
                  const SizedBox(width: AppSpacing.space1),
                  Icon(Icons.chevron_right_rounded, color: colors.muted),
                ],
              ),
              if (scoreRows.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.space4),
                ...scoreRows,
              ],
            ],
          ),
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
