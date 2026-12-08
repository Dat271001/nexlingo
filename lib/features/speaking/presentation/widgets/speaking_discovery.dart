import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/widgets/nexlingo_filter_menu.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';
import '../../domain/entities/custom_scenario.dart';
import '../../domain/entities/speaking_feedback.dart';
import '../../domain/entities/speaking_models.dart';
import '../bloc/custom_scenario_cubit.dart';
import '../bloc/speaking_home_cubit.dart';
import '../bloc/speaking_session_cubit.dart';
import '../pages/speaking_scenario_detail_page.dart';
import 'custom_scenario_widgets.dart';
import 'speaking_session_cards.dart';

final class SpeakingDiscovery extends StatefulWidget {
  const SpeakingDiscovery({
    required this.home,
    required this.session,
    required this.onScenario,
    required this.onResume,
    required this.onReport,
    required this.onCreate,
    required this.onDetail,
    this.owned,
    this.initialMine = false,
    this.onTabChanged,
    this.opening = false,
    this.onPrepareResume,
    this.onRefreshActive,
    super.key,
  });
  final SpeakingHomeCubit home;
  final CustomScenarioCubit? owned;
  final SpeakingSessionState session;
  final ValueChanged<SpeakingScenario> onScenario;
  final ValueChanged<int> onResume, onReport, onDetail;
  final Future<bool> Function(int)? onPrepareResume;
  final Future<void> Function()? onRefreshActive;
  final VoidCallback onCreate;
  final bool initialMine;
  final bool opening;
  final ValueChanged<bool>? onTabChanged;
  @override
  State<SpeakingDiscovery> createState() => _SpeakingDiscoveryState();
}

final class _SpeakingDiscoveryState extends State<SpeakingDiscovery> {
  late bool _mine = widget.initialMine;
  bool _ongoing = false;
  String _level = '';
  final _search = TextEditingController();
  String _systemQuery = '', _ownedQuery = '';
  bool _previewOpen = false;

  Future<void> _preview(SpeakingScenario? scenario, {int? sessionId}) async {
    if (_previewOpen) return;
    _previewOpen = true;
    final prepareResume = widget.onPrepareResume;
    try {
      final start = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => SpeakingScenarioDetailPage(
            scenario: scenario,
            ongoing: sessionId != null,
            onPrepare: sessionId != null && prepareResume != null
                ? () => prepareResume(sessionId)
                : null,
          ),
        ),
      );
      if (!mounted || start != true) return;
      if (sessionId != null) {
        if (prepareResume == null) widget.onResume(sessionId);
      } else if (scenario != null) {
        widget.onScenario(scenario);
      }
    } finally {
      _previewOpen = false;
    }
  }

  void _searchSystem(String query) {
    _systemQuery = query;
    unawaited(widget.home.search(query));
  }

  @override
  void initState() {
    super.initState();
    if (_mine) _loadOwned();
  }

  void _loadOwned() {
    if (widget.owned?.state.page == -1) unawaited(widget.owned?.loadCatalog());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SpeakingHomeCubit, SpeakingHomeState>(
        bloc: widget.home,
        builder: (context, home) => widget.owned == null
            ? _content(context, home, const CustomScenarioState())
            : BlocConsumer<CustomScenarioCubit, CustomScenarioState>(
                bloc: widget.owned,
                listenWhen: (a, b) => a.failure != b.failure,
                listener: (context, state) =>
                    showScenarioFailure(context, state.failure),
                builder: (context, owned) => _content(context, home, owned),
              ),
      );

  Widget _content(
    BuildContext context,
    SpeakingHomeState home,
    CustomScenarioState owned,
  ) {
    final l = context.l10n;
    final session = widget.session;
    final busy = session.activeLoading ||
        session.switching ||
        session.phase == SpeakingPhase.starting ||
        session.phase == SpeakingPhase.recovering;
    final locked = busy || widget.opening;
    final ownedIds = owned.items.map((s) => s.id).toSet();
    bool isOwned(SpeakingSession s) =>
        ownedIds.contains(s.scenarioId) || s.studentTurnLimit != null;
    final metadata = {
      for (final scenario in home.items) scenario.id: scenario,
      for (final scenario in owned.items)
        scenario.id: scenario.speakingScenario,
    };
    String? levelOf(SpeakingScenario? s) => s?.cefrLevel?.trim().toUpperCase();
    final loading = _mine ? owned.loading : home.loading;
    final query = _search.text.trim().toLowerCase();
    final catalog = _mine
        ? owned.items
            .map((s) => s.speakingScenario)
            .where(
              (s) =>
                  query.isEmpty ||
                  (s.titleVi ?? '').toLowerCase().contains(query),
            )
            .toList()
        : home.items;
    final matchingIds = catalog.map((s) => s.id).toSet();
    final searching =
        !_ongoing && (_mine ? _ownedQuery : _systemQuery).trim().isNotEmpty;
    final visibleActive = session.activeSessions
        .where(
          (s) =>
              s.status == SpeakingSessionStatus.ongoing &&
              isOwned(s) == _mine &&
              (!searching || matchingIds.contains(s.scenarioId)) &&
              (_level.isEmpty || levelOf(metadata[s.scenarioId]) == _level),
        )
        .toList(growable: false);
    final ongoingIds = visibleActive.map((a) => a.scenarioId).toSet();
    String? bucket(SpeakingScenario? s) =>
        ScenarioDraft.levels.contains(levelOf(s)) ? levelOf(s) : null;
    final visible = _ongoing
        ? const <SpeakingScenario>[]
        : catalog.where((s) => _level.isEmpty || levelOf(s) == _level);
    final reports = session.activeSessions.where(
      (s) =>
          !_ongoing &&
          isOwned(s) == _mine &&
          s.status == SpeakingSessionStatus.evaluating &&
          (_level.isEmpty || levelOf(metadata[s.scenarioId]) == _level),
    );
    SpeakingScenario? activeMetadata(SpeakingSession active) =>
        metadata[active.scenarioId];
    return NexLingoRefreshIndicator(
      onRefresh: () async {
        await widget.onRefreshActive?.call();
        if (!mounted) return;
        await (_mine ? widget.owned!.loadCatalog() : widget.home.loadCatalog());
      },
      child: ListView(
        key: const Key('speakingDiscoveryScroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: ContentConstraints.pagePadding(
          MediaQuery.sizeOf(context).width,
        ),
        children: [
          if (widget.owned != null) ...[
            _CreateScenarioCard(onPressed: locked ? null : widget.onCreate),
            const SizedBox(height: AppSpacing.space5),
            Container(
              padding: const EdgeInsets.all(AppSpacing.space1),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Row(
                children: [
                  for (final mine in [false, true])
                    Expanded(
                      child: Semantics(
                        selected: _mine == mine,
                        child: TextButton(
                          key: Key(
                            mine ? 'speakingTabMine' : 'speakingTabSystem',
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: _mine == mine
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                            backgroundColor: _mine == mine
                                ? Theme.of(context).colorScheme.primaryContainer
                                : Colors.transparent,
                            overlayColor: Colors.transparent,
                            textStyle: Theme.of(context).textTheme.titleSmall,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppRadius.small,
                              ),
                            ),
                            side: BorderSide.none,
                          ),
                          onPressed: () {
                            setState(() {
                              _mine = mine;
                              _search.text = mine ? _ownedQuery : _systemQuery;
                            });
                            widget.onTabChanged?.call(mine);
                            if (mine) {
                              _loadOwned();
                            }
                          },
                          child: Text(
                            mine ? l.scenarioOwnedTab : l.scenarioSystemTab,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.space2),
          LayoutBuilder(
            builder: (context, constraints) {
              final stack = constraints.maxWidth < 340 ||
                  MediaQuery.textScalerOf(context).scale(14) > 18;
              final status = NexLingoFilterMenu<bool>(
                key: const Key('speakingFilterStatus'),
                title: l.scenarioOngoing,
                selected: _ongoing,
                options: {false: l.scenarioAll, true: l.scenarioOngoing},
                optionKey: (value) => Key(
                  value ? 'speakingFilterOngoing' : 'speakingFilterAll',
                ),
                onSelected: (value) {
                  setState(() => _ongoing = value);
                  if (value) unawaited(widget.onRefreshActive?.call());
                },
              );
              final level = NexLingoFilterMenu<String>(
                key: const Key('speakingFilterLevel'),
                title: l.scenarioLevel,
                selected: _level,
                options: {
                  '': l.scenarioAll,
                  for (final level in ScenarioDraft.levels) level: level,
                },
                optionKey: (value) => ValueKey('speakingCefr-$value'),
                onSelected: (value) => setState(() => _level = value),
              );
              final children = [
                Expanded(child: status),
                const SizedBox(width: AppSpacing.space2),
                Expanded(child: level),
              ];
              return stack
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        status,
                        const SizedBox(height: AppSpacing.space2),
                        level,
                      ],
                    )
                  : Row(children: children);
            },
          ),
          if (!_ongoing) ...[
            const SizedBox(height: AppSpacing.space3),
            TextField(
              key: const Key('speakingSearch'),
              controller: _search,
              textInputAction: TextInputAction.search,
              onChanged:
                  _mine ? (value) => setState(() => _ownedQuery = value) : null,
              onSubmitted: locked
                  ? null
                  : (query) {
                      if (!_mine) _searchSystem(query);
                    },
              decoration: InputDecoration(
                isDense: true,
                hintText: l.scenarioSearch,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: l.scenarioSearch,
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: locked
                      ? null
                      : () {
                          if (!_mine) {
                            _searchSystem(_search.text);
                          }
                        },
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.space4),
          for (final report in reports)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space3),
              child: NexLingoCard(
                child: ListTile(
                  key: ValueKey('speakingOpenReport-${report.id}'),
                  leading: const Icon(Icons.assessment_outlined),
                  title: Text(l.speakingEvaluationTitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: locked ? null : () => widget.onReport(report.id),
                ),
              ),
            ),
          if (!_ongoing && loading && catalog.isEmpty) const NexLingoSkeleton(),
          if (_ongoing && session.activeLoading && visibleActive.isEmpty)
            const NexLingoSkeleton(),
          for (final level in <String?>[
            ...(_level.isEmpty ? ScenarioDraft.levels : [_level]),
            if (_level.isEmpty) null,
          ]) ...[
            for (final active in visibleActive.where(
              (a) => bucket(metadata[a.scenarioId]) == level,
            ))
              SpeakingSessionCard(
                key: ValueKey('speakingSession-${active.id}'),
                actionKey: visibleActive.length == 1
                    ? const Key('speakingResume')
                    : ValueKey('speakingResume-${active.id}'),
                session: SpeakingResumeCandidate(active),
                scenario: activeMetadata(active),
                loading: busy || session.activeLoading,
                onPressed: locked
                    ? null
                    : () => _preview(
                          activeMetadata(active),
                          sessionId: active.id,
                        ),
              ),
            for (final scenario in visible.where(
              (s) => bucket(s) == level && !ongoingIds.contains(s.id),
            ))
              SpeakingScenarioCard(
                scenario: scenario,
                actionKey:
                    _mine ? ValueKey('customScenario-${scenario.id}') : null,
                loading: busy && home.selected?.id == scenario.id,
                onPressed: locked
                    ? null
                    : () => _mine
                        ? widget.onDetail(scenario.id)
                        : widget.onScenario(scenario),
              ),
          ],
          if ((!loading || _ongoing) &&
              !session.activeLoading &&
              visible.isEmpty &&
              visibleActive.isEmpty &&
              reports.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.space8),
              child: Text(
                _ongoing ? l.scenarioNoOngoing : l.speakingEmpty,
                textAlign: TextAlign.center,
              ),
            ),
          if (!_ongoing &&
              (_mine ? owned.hasMore && owned.page >= 0 : home.hasMore))
            TextButton(
              onPressed: loading
                  ? null
                  : () => _mine
                      ? widget.owned!.loadCatalog(more: true)
                      : widget.home.loadCatalog(more: true),
              child: loading && catalog.isNotEmpty
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l.speakingLoadMore),
            ),
        ],
      ),
    );
  }
}

final class _CreateScenarioCard extends StatelessWidget {
  const _CreateScenarioCard({required this.onPressed});
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.large),
          gradient: const LinearGradient(
            colors: [AppColors.blue90, AppColors.blue70],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final small = constraints.maxWidth < 300 ||
                  MediaQuery.textScalerOf(context).scale(16) > 22;
              final content = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.scenarioCreateTitle,
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(color: AppColors.white),
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  Text(
                    context.l10n.scenarioCreateSubtitle,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppColors.white),
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  FilledButton(
                    key: const Key('scenarioCreate'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.blue80,
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space3,
                        vertical: AppSpacing.space1,
                      ),
                      tapTargetSize: MaterialTapTargetSize.padded,
                    ),
                    onPressed: onPressed,
                    child: Text(context.l10n.scenarioCreate),
                  ),
                ],
              );
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: content),
                  const SizedBox(width: AppSpacing.space2),
                  NexLingoMascot(size: small ? 64 : 104, animate: false),
                ],
              );
            },
          ),
        ),
      );
}
