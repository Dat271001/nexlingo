import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_motion.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/motion/motion_widgets.dart';
import 'package:nexlingo/features/notifications/presentation/notification_cubit.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/app_avatar.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/leaderboard_rank_badge.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_bottom_sheet.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';
import 'package:nexlingo/shared/widgets/nexlingo_filter_menu.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/league.dart';
import 'leaderboard_cubit.dart';
import 'widgets/league_result_notice.dart';

part 'widgets/leaderboard_standings.dart';
part 'widgets/leaderboard_details.dart';

final class LeaguePage extends StatefulWidget {
  const LeaguePage({
    required this.repository,
    this.initialGlobal = false,
    this.accountId,
    super.key,
  });
  final LeagueRepository repository;
  final bool initialGlobal;
  final String? accountId;
  @override
  State<LeaguePage> createState() => _LeaguePageState();
}

final class _LeaguePageState extends State<LeaguePage>
    with SingleTickerProviderStateMixin {
  late final _cubit = LeaderboardCubit(widget.repository);
  late final _tabs = TabController(
    length: 2,
    initialIndex: widget.initialGlobal ? 1 : 0,
    vsync: this,
  );
  late int _selected = _tabs.index;
  String _metric = 'XP', _period = 'WEEKLY';
  bool _settingsOpen = false;
  StreamSubscription<NotificationState>? _waitingForBadge;

  @override
  void initState() {
    super.initState();
    _tabs.addListener(_select);
    unawaited(_load());
    unawaited(_cubit.loadSummary());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final inbox = context.read<NotificationCubit?>();
      if (inbox == null || inbox.accountId == null) return;
      if (inbox.state.unreadCount > 0) {
        unawaited(_showNewResult(inbox));
      } else {
        _waitingForBadge = inbox.stream
            .where((s) => s.unreadCount > 0)
            .take(1)
            .listen((_) => unawaited(_showNewResult(inbox)));
        unawaited(inbox.loadDeferredCount());
      }
    });
  }

  Future<void> _showNewResult(NotificationCubit inbox) async {
    final account = inbox.accountId;
    if (account == null ||
        (widget.accountId != null && widget.accountId != account)) {
      return;
    }
    final key = 'league.notice.$account';
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted || account != inbox.accountId) return;
      final item = await inbox.unreadLeagueResult(prefs.getInt(key) ?? 0);
      if (!mounted ||
          item == null ||
          account != inbox.accountId ||
          ModalRoute.isCurrentOf(context) != true ||
          !TickerMode.valuesOf(context).enabled ||
          (prefs.getInt(key) ?? 0) >= item.id) {
        return;
      }
      final dismissed = showLeagueResultNotice(context, item);
      await prefs.setInt(key, item.id);
      await dismissed;
    } on Exception {
      // Standings remain usable if the optional notice cannot be retrieved.
    }
  }

  void _select() {
    if (_selected == _tabs.index) return;
    _selected = _tabs.index;
    unawaited(_load());
  }

  Future<void> _load({bool force = false}) => _selected == 0
      ? _cubit.loadLeague(force: force)
      : _cubit.loadGlobal(metric: _metric, period: _period, force: force);

  void _filter(String metric, String period) {
    if (_metric == metric && _period == period) return;
    setState(() {
      _metric = metric;
      _period = period;
    });
    unawaited(_load());
  }

  Future<void> _settings() async {
    if (_settingsOpen) return;
    _settingsOpen = true;
    unawaited(_cubit.loadSummary());
    if (_cubit.state.notificationsEnabled == null) {
      // Omitted PATCH fields stay unchanged; the response includes both settings.
      unawaited(_cubit.saveSettings());
    }
    try {
      await showNexLingoBottomSheet<void>(
        context: context,
        builder: (_) => _Settings(
          cubit: _cubit,
          changed: () {
            if (mounted) unawaited(_load());
          },
        ),
      );
    } finally {
      _settingsOpen = false;
    }
  }

  @override
  void dispose() {
    unawaited(_waitingForBadge?.cancel());
    _tabs.dispose();
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocListener<LeaderboardCubit, LeaderboardState>(
      bloc: _cubit,
      listener: (_, s) {
        final failure = _selected == 0 ? s.leagueFailure : s.globalFailure;
        if (failure != null && !_settingsOpen) {
          AppNotification.showError(message: context.l10n.leaderboardLoadError);
        }
      },
      child: Scaffold(
        appBar: nexLingoAppBar(
          context,
          title: Text(l.leaderboardTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.tune_rounded),
              tooltip: l.settingsTitle,
              onPressed: _settings,
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ContentConstraints.readableMaxWidth,
              ),
              child: Column(
                children: [
                  TabBar(
                    controller: _tabs,
                    isScrollable:
                        MediaQuery.textScalerOf(context).scale(14) > 21,
                    tabAlignment:
                        MediaQuery.textScalerOf(context).scale(14) > 21
                        ? TabAlignment.center
                        : TabAlignment.fill,
                    labelPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space2,
                    ),
                    tabs: [
                      Tab(text: l.leaderboardLeagueTab),
                      Tab(text: l.leaderboardGlobalTab),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabs,
                      children: [
                        BlocBuilder<LeaderboardCubit, LeaderboardState>(
                          bloc: _cubit,
                          buildWhen: (a, b) =>
                              a.leagueUnavailable != b.leagueUnavailable ||
                              a.league != b.league ||
                              a.leagueLoading != b.leagueLoading ||
                              a.leagueFailure != b.leagueFailure,
                          builder: (_, s) => _WeeklyStandings(
                            state: s,
                            settings: _settings,
                            refresh: () => _cubit.loadLeague(force: true),
                          ),
                        ),
                        BlocBuilder<LeaderboardCubit, LeaderboardState>(
                          bloc: _cubit,
                          buildWhen: (a, b) =>
                              a.global != b.global ||
                              a.globalLoading != b.globalLoading ||
                              a.globalFailure != b.globalFailure,
                          builder: (_, s) => _GlobalStandings(
                            state: s,
                            metric: _metric,
                            period: _period,
                            filter: _filter,
                            settings: _settings,
                            refresh: () => _cubit.loadGlobal(
                              metric: _metric,
                              period: _period,
                              force: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
