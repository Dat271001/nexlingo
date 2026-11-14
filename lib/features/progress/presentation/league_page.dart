import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../domain/league.dart';
import 'league_cubit.dart';

final class LeaguePage extends StatefulWidget {
  const LeaguePage({required this.repository, super.key});
  final LeagueRepository repository;
  @override
  State<LeaguePage> createState() => _LeaguePageState();
}

final class _LeaguePageState extends State<LeaguePage> {
  late final _cubit = LeagueCubit(widget.repository)..load();
  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: nexLingoAppBar(context, title: Text(l.leagueTitle)),
      body: SafeArea(
        top: false,
        child: BlocBuilder<LeagueCubit, LeagueState>(
          bloc: _cubit,
          builder: (context, state) {
            final data = state.data;
            String zone(String? value) => switch (value) {
              'PROMOTION' => l.leaguePromotion,
              'DEMOTION' => l.leagueDemotion,
              'SAFE' => l.leagueSafe,
              _ => '',
            };
            return AppErrorFeedback(
              message: state.failure == null ? null : l.roadmapErrorBody,
              errorIdentity: state.failure,
              child: RefreshIndicator(
                onRefresh: _cubit.load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  children: [
                    if (data == null && state.loading)
                      const NexLingoSkeleton(rows: 4)
                    else if (data == null)
                      TextButton.icon(
                        onPressed: _cubit.load,
                        icon: const Icon(Icons.refresh),
                        label: Text(l.vocabRetry),
                      )
                    else if (data.hidden)
                      Text(l.leagueUnavailable)
                    else ...[
                      if (data.tier != null)
                        Text(
                          data.tier!,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      if (!data.participating)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.space3,
                          ),
                          child: Text(l.leagueJoinHint),
                        ),
                      Wrap(
                        spacing: AppSpacing.space4,
                        runSpacing: AppSpacing.space3,
                        children: [
                          if (data.cohortSize != null)
                            Text(l.leagueCohort(data.cohortSize!)),
                          if (data.promoteSlots != null)
                            Text(l.leaguePromoteSlots(data.promoteSlots!)),
                          if (data.demoteSlots != null)
                            Text(l.leagueDemoteSlots(data.demoteSlots!)),
                          if (data.minXpToPromote != null)
                            Text(l.leagueMinimumXp(data.minXpToPromote!)),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.space4),
                      for (final entry in data.standings)
                        ListTile(
                          selected: entry.currentViewer,
                          leading: Text(
                            entry.rank == null ? '--' : '#${entry.rank}',
                          ),
                          title: Text(entry.name ?? '--'),
                          subtitle: Text(zone(entry.zone)),
                          trailing: Text(
                            entry.xp == null ? '--' : '${entry.xp} XP',
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
