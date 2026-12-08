part of '../league_page.dart';

class _WeeklyStandings extends StatelessWidget {
  const _WeeklyStandings({
    required this.state,
    required this.refresh,
    required this.settings,
  });
  final LeaderboardState state;
  final Future<void> Function() refresh;
  final VoidCallback settings;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, data = state.league;
    return _RankingScroll(
      id: 'league',
      refresh: refresh,
      slivers: [
        if (state.leagueUnavailable)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _LeaderboardEmptyCard(
              icon: Icons.emoji_events_outlined,
              title: l.leagueUnavailable,
              message: l.leaderboardNoResultsBody,
            ),
          )
        else if (state.leagueFailure != null && data == null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppEmptyState(
              icon: Icons.cloud_off_outlined,
              title: l.leaderboardLoadError,
              message: l.leaderboardNoResultsBody,
              action: TextButton.icon(
                onPressed: refresh,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(l.vocabRetry),
              ),
            ),
          )
        else if (data == null)
          _placeholder(context, state.leagueFailure != null, refresh)
        else ...[
          SliverToBoxAdapter(child: MotionReveal(child: _TierHeader(data))),
          if (data.hidden)
            SliverToBoxAdapter(child: _Hidden(settings))
          else if (!data.participating)
            SliverToBoxAdapter(child: _LeagueParticipationState(data: data))
          else ...[
            SliverToBoxAdapter(child: _LeagueRules(data: data)),
            if (data.standings.isEmpty)
              SliverToBoxAdapter(
                child: _LeaderboardEmptyCard(
                  icon: Icons.groups_2_outlined,
                  title: l.leaderboardNoResults,
                  message: l.leaderboardNoResultsBody,
                ),
              )
            else
              SliverList.builder(
                itemCount: data.standings.length,
                itemBuilder: (_, i) {
                  final e = data.standings[i];
                  // Slot boundaries and the learner's XP-qualified zone can differ.
                  final demote = data.demoteSlots;
                  final boundary = i > 0 &&
                      (i == data.promoteSlots ||
                          (demote != null &&
                              i == data.standings.length - demote));
                  return Column(
                    key: ValueKey(e.userId ?? i),
                    children: [
                      if (boundary) const Divider(),
                      _RankingRow(
                        rank: e.rank,
                        name: e.name,
                        avatar: e.avatarUrl,
                        score: e.xp,
                        metric: 'XP',
                        viewer: e.currentViewer,
                        zone: e.zone,
                      ),
                    ],
                  );
                },
              ),
          ],
        ],
      ],
    );
  }
}

final class _LeagueParticipationState extends StatelessWidget {
  const _LeagueParticipationState({required this.data});
  final LeagueSnapshot data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.primaryContainer.withValues(alpha: .32),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.primary.withValues(alpha: .14)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space3),
                  child: Icon(Icons.lock_clock_outlined, color: colors.primary),
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.leaderboardNotParticipatingTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space1),
                    Text(
                      l.leagueJoinHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlobalStandings extends StatelessWidget {
  const _GlobalStandings({
    required this.state,
    required this.metric,
    required this.period,
    required this.filter,
    required this.refresh,
    required this.settings,
  });
  final LeaderboardState state;
  final String metric, period;
  final void Function(String, String) filter;
  final Future<void> Function() refresh;
  final VoidCallback settings;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, data = state.global;
    return _RankingScroll(
      id: 'global-$metric-$period',
      refresh: refresh,
      slivers: [
        SliverToBoxAdapter(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final metricMenu = NexLingoFilterMenu<String>(
                title: l.leaderboardMetricLabel,
                selected: metric,
                options: {
                  'XP': l.leaderboardMetricXp,
                  'STUDY_TIME': l.leaderboardMetricStudyTime,
                },
                onSelected: (v) => filter(v, period),
              );
              final periodMenu = NexLingoFilterMenu<String>(
                title: l.leaderboardPeriodLabel,
                selected: period,
                options: {
                  'DAILY': l.leaderboardPeriodDaily,
                  'WEEKLY': l.leaderboardPeriodWeekly,
                  'MONTHLY': l.leaderboardPeriodMonthly,
                  'ALL_TIME': l.leaderboardPeriodAllTime,
                },
                onSelected: (v) => filter(metric, v),
              );
              if (constraints.maxWidth <
                  280 * MediaQuery.textScalerOf(context).scale(14) / 14) {
                return Column(
                  children: [
                    metricMenu,
                    const SizedBox(height: AppSpacing.space2),
                    periodMenu,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: metricMenu),
                  const SizedBox(width: AppSpacing.space2),
                  Expanded(child: periodMenu),
                ],
              );
            },
          ),
        ),
        if (data == null)
          _placeholder(context, state.globalFailure != null, refresh)
        else ...[
          if (data.me?.hidden == true)
            SliverToBoxAdapter(child: _Hidden(settings)),
          for (final group in [
            (l.leaderboardTopTitle, data.top),
            (l.leaderboardAroundTitle, data.around),
          ])
            if (group.$2.isNotEmpty) ...[
              if (group.$1 == l.leaderboardAroundTitle && data.top.isNotEmpty)
                const SliverToBoxAdapter(child: Center(child: Text('...'))),
              SliverToBoxAdapter(child: _Heading(group.$1)),
              SliverList.builder(
                itemCount: group.$2.length,
                itemBuilder: (_, i) {
                  final e = group.$2[i];
                  return _RankingRow(
                    key: ValueKey(e.userId ?? i),
                    rank: e.rank,
                    name: e.displayName,
                    avatar: e.avatarUrl,
                    score: e.score,
                    metric: metric,
                    viewer: e.currentViewer,
                  );
                },
              ),
            ],
          if (data.top.isEmpty && data.around.isEmpty)
            SliverToBoxAdapter(
              child: _LeaderboardEmptyCard(
                icon: Icons.emoji_events_outlined,
                title: l.leaderboardNoResults,
                message: l.leaderboardNoResultsBody,
              ),
            ),
        ],
      ],
    );
  }
}

final class _LeaderboardEmptyCard extends StatelessWidget {
  const _LeaderboardEmptyCard({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.primaryContainer.withValues(alpha: .42),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.primary.withValues(alpha: .14)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space3),
                  child: Icon(icon, color: colors.primary, size: 28),
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space1),
                    Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RankingScroll extends StatelessWidget {
  const _RankingScroll({
    required this.id,
    required this.refresh,
    required this.slivers,
  });
  final String id;
  final Future<void> Function() refresh;
  final List<Widget> slivers;
  @override
  Widget build(BuildContext context) => NexLingoRefreshIndicator(
        onRefresh: refresh,
        child: CustomScrollView(
          key: PageStorageKey(id),
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              sliver: SliverMainAxisGroup(slivers: slivers),
            ),
          ],
        ),
      );
}

Widget _placeholder(BuildContext context, bool failed, VoidCallback retry) =>
    SliverToBoxAdapter(
      child: failed
          ? TextButton.icon(
              onPressed: retry,
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.vocabRetry),
            )
          : const NexLingoSkeleton(rows: 4),
    );

class _Heading extends StatelessWidget {
  const _Heading(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
      );
}

class _Hidden extends StatelessWidget {
  const _Hidden(this.settings);
  final VoidCallback settings;
  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.visibility_off_outlined),
        title: Text(context.l10n.leaderboardHiddenTitle),
        subtitle: Text(context.l10n.leaderboardHiddenBody),
        trailing: const Icon(Icons.chevron_right),
        onTap: settings,
      );
}

class _RankingRow extends StatelessWidget {
  const _RankingRow({
    this.rank,
    this.name,
    this.avatar,
    this.score,
    required this.metric,
    required this.viewer,
    this.zone,
    super.key,
  });
  final int? rank, score;
  final String? name, avatar, zone;
  final bool viewer;
  final String metric;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n,
        theme = Theme.of(context),
        colors = theme.colorScheme;
    final label = name ?? l.leaderboardAnonymous;
    final zoneColor = switch (zone) {
      'PROMOTION' => colors.secondary,
      'DEMOTION' => colors.error,
      _ => colors.onSurfaceVariant,
    };
    return Semantics(
      container: true,
      selected: viewer,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: viewer ? colors.primaryContainer.withValues(alpha: .5) : null,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            children: [
              if (rank != null)
                AnimatedSwitcher(
                  duration: AppMotion.duration(context, AppMotion.component),
                  child: LeaderboardRankBadge(
                    key: ValueKey(rank),
                    rank: rank!,
                    compact: true,
                    medal: rankMedalColor(
                      rank,
                      theme.brightness == Brightness.dark,
                    ),
                  ),
                )
              else
                const SizedBox(width: 46),
              ExcludeSemantics(
                child: AppAvatar(
                  url: avatar,
                  size: 32,
                  initials: _initials(label),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: viewer ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    if (zone != null)
                      Text(
                        _zoneLabel(l, zone!),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: zoneColor,
                        ),
                      ),
                  ],
                ),
              ),
              if (score != null) ...[
                const SizedBox(width: AppSpacing.space2),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 104),
                  child: _Score(score!, metric),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _score(AppLocalizations l, int value, String metric) =>
    metric == 'STUDY_TIME' ? l.classroomStudyMinutes(value) : '$value XP';

class _Score extends StatelessWidget {
  const _Score(this.value, this.metric);
  final int value;
  final String metric;
  @override
  Widget build(BuildContext context) => Semantics(
        label: _score(context.l10n, value, metric),
        child: ExcludeSemantics(
          child: MotionProgress(
            value: value.toDouble(),
            builder: (context, painted) => Text(
              _score(context.l10n, painted.round(), metric),
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ),
      );
}

final class _LeagueRules extends StatelessWidget {
  const _LeagueRules({required this.data});
  final LeagueSnapshot data;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final values = <(IconData, String)>[
      if (data.cohortSize != null)
        (Icons.people_outline, l.leagueCohort(data.cohortSize!)),
      if (data.promoteSlots != null)
        (Icons.arrow_upward, l.leaguePromoteSlots(data.promoteSlots!)),
      if (data.demoteSlots != null)
        (Icons.arrow_downward, l.leagueDemoteSlots(data.demoteSlots!)),
      if (data.minXpToPromote != null)
        (Icons.flag_outlined, l.leagueMinimumXp(data.minXpToPromote!)),
    ];
    if (values.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space4),
      child: Wrap(
        spacing: AppSpacing.space4,
        runSpacing: AppSpacing.space2,
        children: [
          for (final value in values)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  value.$1,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.space1),
                Flexible(
                  child: Text(value.$2, style: theme.textTheme.bodySmall),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

String _tierLabel(AppLocalizations l, String? tier) => switch (tier) {
      'DIAMOND' => l.leaderboardTierDiamond,
      'SAPPHIRE' => l.leaderboardTierSapphire,
      'GOLD' => l.leaderboardTierGold,
      'SILVER' => l.leaderboardTierSilver,
      'BRONZE' => l.leaderboardTierBronze,
      _ => l.leaderboardUnknownTier,
    };

String _zoneLabel(AppLocalizations l, String zone) => switch (zone) {
      'PROMOTION' => l.leaguePromotion,
      'DEMOTION' => l.leagueDemotion,
      'SAFE' => l.leagueSafe,
      _ => l.leaderboardUnknownZone,
    };

String _initials(String name) {
  final words = name.trim().split(RegExp(r'\s+'));
  if (words.isEmpty || words.first.isEmpty) return '?';
  if (words.length == 1) return words.first.characters.first.toUpperCase();
  return '${words.first.characters.first}${words.last.characters.first}'
      .toUpperCase();
}
