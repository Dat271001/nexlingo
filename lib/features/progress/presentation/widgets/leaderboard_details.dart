part of '../league_page.dart';

class _TierHeader extends StatelessWidget {
  const _TierHeader(this.data);
  final LeagueSnapshot data;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context),
        colors = theme.colorScheme,
        l = context.l10n;
    final dark = theme.brightness == Brightness.dark;
    final (icon, color) = switch (data.tier) {
      'BRONZE' => (Icons.shield_outlined, rankMedalColor(3, dark)!),
      'SILVER' => (Icons.workspace_premium_outlined, rankMedalColor(2, dark)!),
      'GOLD' => (Icons.emoji_events_outlined, rankMedalColor(1, dark)!),
      'SAPPHIRE' => (Icons.hexagon_outlined, colors.primary),
      'DIAMOND' => (Icons.diamond_outlined, colors.secondary),
      _ => (Icons.flag_outlined, colors.onSurfaceVariant),
    };
    final personal = [
      if (data.myRank != null) '#${data.myRank}',
      if (data.myXp != null) '${data.myXp} XP',
      if (data.myZone != null) _zoneLabel(l, data.myZone!),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: color.withValues(alpha: .14),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tierLabel(l, data.tier),
                  style: theme.textTheme.headlineSmall,
                ),
                if (data.resetsAt != null) _ResetClock(data.resetsAt!),
                if (data.participating && !data.hidden && personal.isNotEmpty)
                  Text(personal.join(' · '), style: theme.textTheme.labelLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResetClock extends StatefulWidget {
  const _ResetClock(this.reset);
  final DateTime reset;
  @override
  State<_ResetClock> createState() => _ResetClockState();
}

class _ResetClockState extends State<_ResetClock> with WidgetsBindingObserver {
  Timer? _timer;
  bool _visible = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    _schedule();
  }

  @override
  void didUpdateWidget(_ResetClock old) {
    super.didUpdateWidget(old);
    if (widget.reset != old.reset) _schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _schedule();
    if (state == AppLifecycleState.resumed && mounted) setState(() {});
  }

  void _schedule() {
    _timer?.cancel();
    if (!_visible ||
        (WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed) !=
            AppLifecycleState.resumed) {
      return;
    }
    final ms = widget.reset.difference(DateTime.now()).inMilliseconds;
    if (ms <= 0) return;
    _timer = Timer(
      Duration(milliseconds: ms % Duration.millisecondsPerHour + 1),
      () {
        if (mounted) {
          setState(() {});
          _schedule();
        }
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, d = widget.reset.difference(DateTime.now());
    return Text(
      d <= Duration.zero
          ? l.leaderboardResetting
          : d.inHours == 0
          ? l.leaderboardResetSoon
          : l.leaderboardResetsIn(d.inDays, d.inHours % 24),
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}

class _PreviousResult extends StatelessWidget {
  const _PreviousResult(this.result);
  final LeagueLastResult result;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, r = result;
    final facts = [
      if (r.weekStart != null)
        MaterialLocalizations.of(context).formatShortDate(r.weekStart!),
      if (r.tier != null) _tierLabel(l, r.tier),
      if (r.rank != null) '#${r.rank}',
      if (r.xp != null) '${r.xp} XP',
      switch (r.outcome) {
        'PROMOTED' => l.leaderboardPromoted,
        'DEMOTED' => l.leaderboardDemoted,
        'STAY' => l.leaderboardStayed,
        _ => '',
      },
    ].where((s) => s.isNotEmpty);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.history_outlined),
      title: Text(l.leaderboardPreviousWeek),
      subtitle: Text(facts.join(' - ')),
    );
  }
}

class _Settings extends StatelessWidget {
  const _Settings({required this.cubit, required this.changed});
  final LeaderboardCubit cubit;
  final VoidCallback changed;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: BlocBuilder<LeaderboardCubit, LeaderboardState>(
          bloc: cubit,
          builder: (_, s) {
            final visible = s.summary?.visible,
                error = s.settingsFailure ?? s.summaryFailure;
            return AppErrorFeedback(
              message: error == null ? null : l.leaderboardLoadError,
              errorIdentity: error,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Heading(l.settingsTitle),
                  if (visible != null)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.leaderboardVisibilityLabel),
                      value: visible,
                      onChanged: s.settingsLoading
                          ? null
                          : (v) async {
                              if (await cubit.saveSettings(visible: v)) {
                                changed();
                              }
                            },
                    )
                  else if (s.summaryLoading)
                    const NexLingoSkeleton(rows: 1)
                  else
                    TextButton.icon(
                      onPressed: () => cubit.loadSummary(force: true),
                      icon: const Icon(Icons.refresh),
                      label: Text(l.vocabRetry),
                    ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.leaderboardNotifications),
                    trailing: PopupMenuButton<bool>(
                      enabled: !s.settingsLoading,
                      tooltip: l.leaderboardNotifications,
                      onSelected: (v) =>
                          cubit.saveSettings(notificationsEnabled: v),
                      itemBuilder: (_) => [
                        for (final v in [true, false])
                          CheckedPopupMenuItem(
                            value: v,
                            checked: v == s.notificationsEnabled,
                            child: Text(
                              v ? l.leaderboardEnable : l.leaderboardDisable,
                            ),
                          ),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: s.notificationsEnabled == null
                            ? const Icon(Icons.more_horiz)
                            : Text(
                                s.notificationsEnabled!
                                    ? l.leaderboardEnable
                                    : l.leaderboardDisable,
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
    );
  }
}
