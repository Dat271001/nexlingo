import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_loader.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import '../../domain/repositories/speaking_repository.dart';
import '../bloc/speaking_history_cubit.dart';
import '../widgets/speaking_history_card.dart';

final class SpeakingHistoryPage extends StatefulWidget {
  const SpeakingHistoryPage({required this.repository, super.key});
  final SpeakingRepository repository;
  @override
  State<SpeakingHistoryPage> createState() => _SpeakingHistoryPageState();
}

final class _SpeakingHistoryPageState extends State<SpeakingHistoryPage> {
  late final _cubit = SpeakingHistoryCubit(widget.repository);
  final _scroll = ScrollController();
  bool _opening = false;
  @override
  void initState() {
    super.initState();
    _scroll.addListener(_nearEnd);
    unawaited(_cubit.refresh());
  }

  void _nearEnd() {
    if (_scroll.position.extentAfter < AppSpacing.space20 * 3 &&
        _cubit.state.failure == null &&
        _cubit.state.phase == SpeakingHistoryPhase.loaded) {
      unawaited(_cubit.loadMore());
    }
  }

  Future<void> _open(int id) async {
    if (_opening) return;
    _opening = true;
    try {
      await context.push(AppRoutes.speakingHistoryReport(id));
      if (mounted) await _cubit.refresh();
    } finally {
      _opening = false;
    }
  }

  void _scenarios() => context.go(AppRoutes.speaking);
  @override
  void dispose() {
    _scroll.dispose();
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: nexLingoAppBar(
      context,
      title: Text(context.l10n.speakingHistoryTitle),
    ),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ContentConstraints.formMaxWidth,
          ),
          child: BlocBuilder<SpeakingHistoryCubit, SpeakingHistoryState>(
            bloc: _cubit,
            builder: (context, state) {
              final l = context.l10n;
              final firstLoad =
                  state.phase == SpeakingHistoryPhase.initial ||
                  state.phase == SpeakingHistoryPhase.loading;
              return RefreshIndicator(
                onRefresh: _cubit.refresh,
                child: CustomScrollView(
                  key: const Key('speakingHistoryList'),
                  controller: _scroll,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    if (firstLoad)
                      SliverPadding(
                        padding: const EdgeInsets.all(AppSpacing.space4),
                        sliver: SliverList.list(
                          children: [
                            for (var i = 0; i < 3; i++)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.space3,
                                ),
                                child: NexLingoCard(
                                  child: NexLingoSkeleton(
                                    rows: 1,
                                    label: l.speakingHistoryTitle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      )
                    else if (state.page < 0 && state.failure != null)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: AppErrorState(
                          title: l.speakingHistoryError,
                          message: l.speakingHistoryErrorBody,
                          onRetry: _cubit.refresh,
                          retryLabel: l.speakingRetry,
                          retryButtonKey: const Key('speakingHistoryRetry'),
                        ),
                      )
                    else if (state.items.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: AppEmptyState(
                          title: l.speakingHistoryEmpty,
                          message: l.speakingHistoryEmptyBody,
                          icon: Icons.history_rounded,
                          action: FilledButton.icon(
                            onPressed: _scenarios,
                            icon: const Icon(Icons.mic_none_rounded),
                            label: Text(l.speakingStartPractice),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.all(AppSpacing.space4),
                        sliver: SliverList.builder(
                          itemCount: state.items.length,
                          itemBuilder: (context, index) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.space3,
                            ),
                            child: SpeakingHistoryCard(
                              key: ValueKey(
                                'speakingHistory-${state.items[index].sessionId}',
                              ),
                              report: state.items[index],
                              onTap: () => _open(state.items[index].sessionId),
                            ),
                          ),
                        ),
                      ),
                    if (state.phase == SpeakingHistoryPhase.loadingMore)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.space4),
                          child: Center(
                            child: NexLingoLoader(
                              size: AppSpacing.space6,
                              showBrand: false,
                              semanticLabel: l.loadingLabel,
                            ),
                          ),
                        ),
                      ),
                    if (state.page >= 0 && state.failure != null)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.space4),
                          child: AppErrorFeedback(
                            message: l.speakingHistoryErrorBody,
                            errorIdentity: state.failure,
                            retryLabel: l.speakingRetry,
                            onRetry: state.failedMore
                                ? _cubit.loadMore
                                : _cubit.refresh,
                            child: TextButton.icon(
                              key: const Key('speakingHistoryPageRetry'),
                              onPressed: state.failedMore
                                  ? _cubit.loadMore
                                  : _cubit.refresh,
                              icon: const Icon(Icons.refresh),
                              label: Text(l.speakingRetry),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}
