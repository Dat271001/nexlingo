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
                  _AnimatedSettingSwitch(
                    title: l.leaderboardVisibilityLabel,
                    targetValue: visible ?? false,
                    enabled: visible != null && !s.settingsLoading,
                    onChanged: (v) async {
                      if (await cubit.saveSettings(visible: v)) changed();
                    },
                  ),
                  _AnimatedSettingSwitch(
                    title: l.leaderboardNotifications,
                    targetValue: s.notificationsEnabled ?? false,
                    enabled:
                        s.notificationsEnabled != null && !s.settingsLoading,
                    onChanged: (v) =>
                        cubit.saveSettings(notificationsEnabled: v),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.history_rounded),
                    title: Text(l.leagueResultTitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: s.leagueLoading
                        ? null
                        : () async {
                            await cubit.loadLeague();
                            if (!context.mounted ||
                                ModalRoute.isCurrentOf(context) != true) {
                              return;
                            }
                            final state = cubit.state;
                            final result = state.league?.hidden == false
                                ? state.league?.lastResult
                                : null;
                            await showNexLingoDialog(
                              context: context,
                              icon: Icons.emoji_events_outlined,
                              title: l.leagueResultTitle,
                              primaryLabel: MaterialLocalizations.of(
                                context,
                              ).closeButtonLabel,
                              body: result != null
                                  ? _PreviousResult(result)
                                  : Text(
                                      state.leagueFailure != null
                                          ? l.leaderboardLoadError
                                          : state.leagueUnavailable
                                          ? l.leagueUnavailable
                                          : l.leagueNoResultYet,
                                    ),
                            );
                          },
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

final class _AnimatedSettingSwitch extends StatefulWidget {
  const _AnimatedSettingSwitch({
    required this.title,
    required this.targetValue,
    required this.enabled,
    required this.onChanged,
  });
  final String title;
  final bool targetValue, enabled;
  final ValueChanged<bool> onChanged;

  @override
  State<_AnimatedSettingSwitch> createState() => _AnimatedSettingSwitchState();
}

final class _AnimatedSettingSwitchState extends State<_AnimatedSettingSwitch> {
  late bool _value = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.targetValue) setState(() => _value = true);
    });
  }

  @override
  void didUpdateWidget(_AnimatedSettingSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetValue != widget.targetValue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _value = widget.targetValue);
      });
    }
  }

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(widget.title),
    value: _value,
    onChanged: widget.enabled
        ? (value) {
            setState(() => _value = value);
            widget.onChanged(value);
          }
        : null,
  );
}
