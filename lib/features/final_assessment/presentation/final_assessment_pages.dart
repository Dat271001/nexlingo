import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/foundations/app_typography.dart';
import 'package:nexlingo/features/adaptive_learning/presentation/bloc/today_plan_cubit.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment_session.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_cubit.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_entry.dart';
import 'package:nexlingo/features/final_assessment/presentation/next_roadmap_options_dialog.dart';
import 'package:nexlingo/features/placement_test/presentation/placement_test_view.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_recording_repository.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_loader.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

void _leave(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.roadmap);
  }
}

final class FinalAssessmentPage extends StatefulWidget {
  const FinalAssessmentPage({super.key});
  @override
  State<FinalAssessmentPage> createState() => _FinalAssessmentPageState();
}

final class _FinalAssessmentPageState extends State<FinalAssessmentPage> {
  bool _openingSession = false;

  Future<void> _openSession() async {
    if (_openingSession) return;
    setState(() => _openingSession = true);
    try {
      await context.push<void>('$finalAssessmentPath/session', extra: true);
    } finally {
      if (mounted) {
        setState(() => _openingSession = false);
        unawaited(context.read<FinalAssessmentCubit>().refresh(force: true));
      }
    }
  }

  @override
  void initState() {
    super.initState();
    unawaited(context.read<FinalAssessmentCubit>().refresh(force: true));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _AssessmentScaffold(
      title: l.finalAssessmentTitle,
      child: _AssessmentConsumer(
        builder: (context, state) {
          final cubit = context.read<FinalAssessmentCubit>();
          final canStart =
              state.phase == FinalAssessmentPhase.readyToStart ||
              state.phase == FinalAssessmentPhase.inProgress;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                Icons.fact_check_outlined,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: AppSpacing.space6),
              Text(
                l.finalAssessmentTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.space3),
              Text(l.finalAssessmentIntro),
              const SizedBox(height: AppSpacing.space4),
              Text(
                l.finalAssessmentResumeHint,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.space6),
              if (state.phase == FinalAssessmentPhase.loading)
                const AppLoadingIndicator()
              else if (canStart)
                NexLingoPrimaryButton(
                  label: state.phase == FinalAssessmentPhase.inProgress
                      ? l.finalAssessmentContinue
                      : l.finalAssessmentStart,
                  onPressed: _openingSession ? null : _openSession,
                )
              else if (state.report != null)
                NexLingoPrimaryButton(
                  label: l.finalAssessmentResults,
                  onPressed: () =>
                      context.push(finalReportPath(state.report!.id)),
                )
              else
                Text(l.finalAssessmentNotEligible),
              TextButton(
                onPressed: state.busy ? null : () => cubit.refresh(force: true),
                child: Text(l.finalAssessmentRefresh),
              ),
            ],
          );
        },
      ),
    );
  }
}

final class FinalAssessmentSessionPage extends StatefulWidget {
  const FinalAssessmentSessionPage({
    required this.playback,
    required this.recording,
    this.allowStart = false,
    super.key,
  });
  final AudioPlaybackRepository playback;
  final AudioRecordingRepository recording;
  final bool allowStart;
  @override
  State<FinalAssessmentSessionPage> createState() =>
      _FinalAssessmentSessionPageState();
}

final class _FinalAssessmentSessionPageState
    extends State<FinalAssessmentSessionPage> {
  late final FinalAssessmentCubit _cubit;
  late final FinalAssessmentSession _session;
  int? _completedSession;
  bool _completing = false;
  bool _completionRequested = false;
  @override
  void initState() {
    super.initState();
    _cubit = context.read<FinalAssessmentCubit>();
    _session = FinalAssessmentSession(
      _cubit.repository,
      allowNewSession: widget.allowStart,
      isCurrentAccount: () => mounted && !_cubit.isClosed,
    );
  }

  Future<void> _complete(int id) async {
    if (_completing) return;
    setState(() {
      _completedSession = id;
      _completing = true;
      _completionRequested = true;
    });
    final reportId = await _cubit.complete(
      id,
      expectedVersion: _session.roadmapVersion,
    );
    if (!mounted || _cubit.isClosed) return;
    if (reportId != null) {
      context.replace(finalReportPath(reportId));
    } else {
      setState(() => _completing = false);
    }
  }

  Future<void> _sync() async {
    await _cubit.refresh(force: true);
    if (!mounted || _cubit.isClosed) return;
    if (_cubit.state.report case final report?) {
      context.replace(finalReportPath(report.id));
    } else if (_cubit.state.phase == FinalAssessmentPhase.readyToStart ||
        _cubit.state.phase == FinalAssessmentPhase.notEligible) {
      context.replace(finalAssessmentPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: _AssessmentConsumer(
          builder: (context, state) {
            if (_completing) {
              return const Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(AppSpacing.space5),
                  child: _ReportPending(),
                ),
              );
            }
            if (_completedSession != null) {
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.space5),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.fact_check_outlined,
                        size: 48,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: AppSpacing.space4),
                      Text(
                        l.finalAssessmentComplete,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.space4),
                      if (_completionRequested)
                        Text(l.finalAssessmentCompletionUncertain),
                      const SizedBox(height: AppSpacing.space4),
                      NexLingoPrimaryButton(
                        label: _completionRequested
                            ? l.finalAssessmentRefresh
                            : l.finalAssessmentComplete,
                        onPressed: () => _complete(_completedSession!),
                      ),
                      TextButton(
                        onPressed: () => _leave(context),
                        child: Text(l.finalAssessmentLater),
                      ),
                    ],
                  ),
                ),
              );
            }
            return PlacementTestView(
              repository: _session,
              audioPlaybackRepository: widget.playback,
              audioRecordingRepository: widget.recording,
              isResume: true,
              allowSkip: false,
              assessmentTitle: l.finalAssessmentTitle,
              onAssessmentCompleted: (id) {
                if (_session.resumedCompleted) {
                  // Restored terminal sessions need explicit completion intent;
                  // an earlier process may already have sent /complete.
                  setState(() => _completedSession = id);
                } else {
                  unawaited(_complete(id));
                }
              },
              onAssessmentExit: () => _leave(context),
              onSetupStatusRefreshRequested: _sync,
            );
          },
        ),
      ),
    );
  }
}

final class FinalAssessmentReportPage extends StatefulWidget {
  const FinalAssessmentReportPage({required this.id, super.key});
  final int id;
  @override
  State<FinalAssessmentReportPage> createState() =>
      _FinalAssessmentReportPageState();
}

final class _FinalAssessmentReportPageState
    extends State<FinalAssessmentReportPage>
    with WidgetsBindingObserver {
  Timer? _timer;
  late final FinalAssessmentCubit _cubit;
  bool _foreground = true;
  static const _pollLimit = 30;
  int _polls = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cubit = context.read<FinalAssessmentCubit>();
    unawaited(_cubit.loadReport(widget.id));
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _timer?.cancel();
    if (_foreground) _schedule(_cubit.state);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _schedule(_cubit.state);
  }

  void _schedule(FinalAssessmentState state) {
    _timer?.cancel();
    if (!_foreground ||
        !mounted ||
        state.busy ||
        state.report?.id != widget.id ||
        (state.phase != FinalAssessmentPhase.roadmapGenerating &&
            state.phase != FinalAssessmentPhase.reportPending) ||
        _polls >= _pollLimit ||
        !(ModalRoute.isCurrentOf(context) ?? false)) {
      return;
    }
    final delay = state.retryAfterMs;
    _timer = Timer(
      Duration(
        milliseconds: delay != null && delay > 0
            ? delay
            : (2000 + _polls * 1000).clamp(2000, 10000),
      ),
      () async {
        if (!mounted ||
            !_foreground ||
            !(ModalRoute.of(context)?.isCurrent ?? false)) {
          return;
        }
        _polls++;
        if (state.phase == FinalAssessmentPhase.reportPending) {
          await _cubit.loadReport(widget.id);
        } else {
          await _cubit.checkGeneration();
        }
        if (mounted) _schedule(_cubit.state);
      },
    );
  }

  Future<void> _openRoadmap() async {
    // The expected new version was confirmed before enabling this action.
    final version = _cubit.state.report?.nextRoadmapVersion;
    await context.read<TodayPlanCubit?>()?.refresh();
    if (!mounted) return;
    await _cubit.refresh(force: true);
    if (mounted) context.go('${AppRoutes.roadmap}?version=$version');
  }

  Future<void> _reload() async {
    _polls = 0;
    await _cubit.loadReport(widget.id);
  }

  Future<void> _generate([NextRoadmapOptions? options]) {
    _polls = 0;
    return _cubit.generateRoadmap(options: options);
  }

  Future<void> _adjust(FinalReport report) async {
    final options = await showDialog<NextRoadmapOptions>(
      context: context,
      builder: (_) => NextRoadmapOptionsDialog(achievedCefr: report.cefrAfter),
    );
    if (mounted &&
        options != null &&
        !_cubit.isClosed &&
        _cubit.state.report?.id == report.id) {
      await _generate(options);
    }
  }

  @override
  Widget build(BuildContext context) => _AssessmentConsumer(
    onState: _schedule,
    builder: (context, state) {
      final l = context.l10n;
      final report = state.report?.id == widget.id ? state.report : null;
      final completion = state.completion?.assessmentId == widget.id
          ? state.completion
          : null;
      final ready = report != null && report.ready;
      final access = state.eligibility;
      final canCreate =
          ready &&
          !state.busy &&
          state.phase == FinalAssessmentPhase.reportReady &&
          report.nextRoadmapVersion == null &&
          access != null &&
          access.activeSessionId == null &&
          access.roadmapVersion != null &&
          access.roadmapVersion == report.roadmapVersion &&
          (access.latestReportId == null || access.latestReportId == report.id);
      final generating =
          ready && state.phase == FinalAssessmentPhase.roadmapGenerating;
      final canOpen =
          ready && state.phase == FinalAssessmentPhase.nextRoadmapReady;
      final failed = !state.busy && state.phase == FinalAssessmentPhase.error;
      final timedOut =
          _polls >= _pollLimit && (report?.pending == true || generating);
      return _AssessmentScaffold(
        title: l.finalAssessmentJourney,
        onRefresh: _reload,
        footer: NexLingoPrimaryButton(
          buttonKey: const Key('finalRoadmapAction'),
          label: canOpen
              ? l.finalAssessmentOpenRoadmap
              : generating
              ? l.finalAssessmentGenerating
              : l.finalAssessmentGenerate,
          loading: generating && !timedOut,
          onPressed: canOpen && !state.busy
              ? _openRoadmap
              : canCreate
              ? _generate
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (failed || timedOut) ...[
              Text(
                failed
                    ? l.finalAssessmentError
                    : generating
                    ? l.finalAssessmentGenerating
                    : l.finalAssessmentWaitLonger,
                textAlign: TextAlign.center,
              ),
              TextButton.icon(
                onPressed: state.busy ? null : _reload,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(l.finalAssessmentRefresh),
              ),
            ],
            if (ready) ...[
              _ReportContent(report: report, completion: completion),
              if (canCreate)
                TextButton.icon(
                  key: const Key('nextRoadmapAdjust'),
                  onPressed: () => _adjust(report),
                  icon: const Icon(Icons.tune_rounded),
                  label: Text(l.finalAssessmentAdjust),
                ),
            ] else if (!failed && !timedOut)
              const _ReportPending(),
          ],
        ),
      );
    },
  );
}

final class _ReportPending extends StatelessWidget {
  const _ReportPending();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const NexLingoLoader(),
          const SizedBox(height: AppSpacing.space5),
          Text(
            l.finalAssessmentPending,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(
            l.finalAssessmentPendingBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

final class _ReportContent extends StatelessWidget {
  const _ReportContent({required this.report, required this.completion});
  final FinalReport report;
  final FinalAssessmentCompletion? completion;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final before = report.placementSkipped ? null : report.cefrBefore;
    final after = report.cefrAfter ?? completion?.overallCefr;
    final feedback = report.feedback;
    final overview = report.overview;
    final focus = report.recommendation;
    final scores = _finalSkillScores(report.skills);
    final metrics = <String, Object?>{
      if (overview is Map) ...{
        l.finalReportWeeks: overview['weeks'],
        l.finalReportDays: overview['activeDays'],
        l.finalReportMinutes: overview['studyMinutes'],
        l.finalReportActivities: overview['activities'],
      },
    }..removeWhere((_, value) => value is! num);
    List<String> insights(String field, List<String> fallback) {
      final entries = feedback is Map ? feedback[field] : null;
      final lines = <String>[];
      if (entries is List) {
        for (final entry in entries) {
          if (entry is Map) {
            final text = [
              entry['text'],
              entry['advice'],
            ].whereType<String>().where((s) => s.trim().isNotEmpty).join(' ');
            final skill = entry['skill'];
            if (text.isNotEmpty) {
              lines.add(
                skill is String
                    ? '${_skillName(context, skill)} · $text'
                    : text,
              );
            }
          } else if (entry is String && entry.isNotEmpty) {
            lines.add(_skillName(context, entry));
          }
        }
      }
      return lines.isEmpty
          ? fallback.map((s) => _skillName(context, s)).toList()
          : lines;
    }

    final focusLines = [
      if (focus is Map) ...[
        if (focus['targetCefr'] case final String level)
          '${l.finalReportTarget} · $level',
        if (focus['focusSkills'] case final List<Object?> skills)
          skills
              .whereType<String>()
              .map((s) => _skillName(context, s))
              .join(' · '),
        if (focus['dailyStudyMinutes'] case final int minutes)
          '${l.progressDailyMinutesTitle} · ${l.rlgMinutes(minutes)}',
      ] else
        ...finalReportLines(focus),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (report.skipped ||
            report.placementSkipped ||
            before != null ||
            after != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.space4),
            child: NexLingoCard(
              color: colors.primaryContainer.withValues(alpha: .35),
              border: BorderSide(color: colors.primary.withValues(alpha: .14)),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!report.skipped && (before != null || after != null))
                      Row(
                        children: [
                          if (before != null)
                            Expanded(
                              child: _Cefr(
                                label: l.finalAssessmentBefore,
                                value: before,
                              ),
                            ),
                          if (before != null && after != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.space2,
                              ),
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                color: colors.primary,
                              ),
                            ),
                          if (after != null)
                            Expanded(
                              child: _Cefr(
                                label: l.finalAssessmentAfter,
                                value: after,
                                current: true,
                              ),
                            ),
                        ],
                      ),
                    if (report.skipped) Text(l.finalAssessmentSkipped),
                    if (report.placementSkipped) ...[
                      const SizedBox(height: AppSpacing.space2),
                      Text(l.finalAssessmentPlacementSkipped),
                    ],
                  ],
                ),
              ),
            ),
          ),
        _ReportSection(
          title: l.finalAssessmentFeedback,
          icon: Icons.chat_bubble_outline_rounded,
          content: feedback is Map ? feedback['summary'] : feedback,
        ),
        if (metrics.isNotEmpty)
          _ReportSection(
            title: l.finalAssessmentOverview,
            icon: Icons.insights_rounded,
            child: LayoutBuilder(
              builder: (_, constraints) {
                final twoColumns =
                    constraints.maxWidth >=
                    MediaQuery.textScalerOf(context).scale(240);
                return Wrap(
                  runSpacing: AppSpacing.space3,
                  children: [
                    for (final metric in metrics.entries)
                      SizedBox(
                        width: constraints.maxWidth / (twoColumns ? 2 : 1),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${metric.value}',
                              style: theme.textTheme.titleLarge,
                            ),
                            Text(metric.key, style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          )
        else
          _ReportSection(
            title: l.finalAssessmentOverview,
            icon: Icons.insights_rounded,
            content: overview,
          ),
        _ReportSection(
          title: l.finalAssessmentStrengths,
          icon: Icons.stars_outlined,
          content: insights('strengths', report.strengths),
        ),
        _ReportSection(
          title: l.finalAssessmentWeaknesses,
          icon: Icons.fitness_center_rounded,
          content: insights('weaknesses', report.weaknesses),
        ),
        if (report.skills != null ||
            (!report.skipped && completion?.skills.isNotEmpty == true))
          _ReportSection(
            title: l.finalAssessmentSkills,
            icon: Icons.bar_chart_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (scores.isNotEmpty) _FinalSkillChart(scores: scores),
                if (report.skills != null)
                  _SkillDetails(content: report.skills)
                else if (completion != null)
                  _CompletionSkills(completion: completion!),
                if (!report.skipped &&
                    completion?.assessmentModel == 'BAYES_1PL_V1')
                  Text(
                    l.assessmentEstimateDisclaimer,
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        _ReportSection(
          title: l.finalAssessmentFocus,
          icon: Icons.flag_outlined,
          content: focusLines,
        ),
      ],
    );
  }
}

final class _Cefr extends StatelessWidget {
  const _Cefr({required this.label, required this.value, this.current = false});
  final String label, value;
  final bool current;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        label,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      Text(
        value,
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          color: current
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );
}

/// JsonNode fields are display-only. Never infer scores, readiness or CEFR.
const _assessmentInternalFields = {
  'assessmentModel',
  'assessmentType',
  'ability',
  'posteriorSd',
  'cefrProbabilities',
  'answeredCount',
};
const _assessmentDeltaFields = {'delta', 'scoreDelta', 'scoreImprovement'};

bool _hasUnverifiedDelta(Object? content, [int depth = 0]) {
  if (depth > 5) return false;
  return switch (content) {
    Map() => content.entries.any(
      (entry) =>
          _assessmentDeltaFields.contains(entry.key) ||
          _hasUnverifiedDelta(entry.value, depth + 1),
    ),
    List() => content.any((item) => _hasUnverifiedDelta(item, depth + 1)),
    _ => false,
  };
}

List<String> finalReportLines(
  Object? content, [
  int depth = 0,
  String? notTested,
  String? lowEvidence,
]) {
  if (depth > 5 || content == null) return const [];
  if (content is String) {
    return content.trim().isEmpty ? const [] : [content.trim()];
  }
  if (content is num) return ['$content'];
  if (content is List) {
    return content
        .expand(
          (item) => finalReportLines(item, depth + 1, notTested, lowEvidence),
        )
        .toList();
  }
  if (content is Map) {
    if (content['inTest'] == false) {
      return [notTested ?? 'Not assessed in this test'];
    }
    final lines = content.entries
        .where(
          (entry) =>
              entry.key != 'lowEvidence' &&
              entry.key != 'inTest' &&
              !_assessmentInternalFields.contains(entry.key) &&
              !_assessmentDeltaFields.contains(entry.key),
        )
        .expand((entry) {
          if (entry.key == 'score' && entry.value is num) {
            final score = entry.value as num;
            return score.isFinite ? ['${score.toString()}/100'] : <String>[];
          }
          final lines = finalReportLines(
            entry.value,
            depth + 1,
            notTested,
            lowEvidence,
          );
          return lines.map((line) => '${entry.key}: $line');
        })
        .toList();
    if (content['lowEvidence'] == true) {
      lines.add(lowEvidence ?? 'Limited evidence');
    }
    return lines;
  }
  return const [];
}

final class _ReportSection extends StatelessWidget {
  const _ReportSection({
    required this.title,
    required this.icon,
    this.content,
    this.child,
  });
  final String title;
  final IconData icon;
  final Object? content;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lines = finalReportLines(content);
    if (lines.isEmpty && child == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space3),
      child: NexLingoCard(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    color: theme.colorScheme.primary,
                    size: AppMetrics.iconSmall,
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Expanded(
                    child: Text(title, style: theme.textTheme.titleMedium),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space2),
              ?child,
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.space1,
                  ),
                  child: Text(line),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _SkillDetails extends StatelessWidget {
  const _SkillDetails({required this.content});
  final Object? content;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = content;
    final lines = <String>[];
    for (final item in items is List ? items : [items]) {
      if (item is Map && item['skill'] is String) {
        final skill = _skillName(context, item['skill'] as String);
        final details = [
          if (item['inTest'] == false)
            l.finalAssessmentNotTested
          else ...[
            if (item['cefrBefore'] case final String before)
              '${l.finalAssessmentBefore} $before',
            if (item['cefrAfter'] case final String after)
              '${l.finalAssessmentAfter} $after',
            if (item['cefr'] case final String level) level,
          ],
          if (item['inTest'] != false && item['practiceScore'] is num)
            '${l.finalReportPractice} ${item['practiceScore']}/100',
          if (item['lowEvidence'] == true) l.finalAssessmentLowEvidence,
        ];
        if (details.isNotEmpty) lines.add('$skill · ${details.join(' · ')}');
      } else {
        lines.addAll(
          finalReportLines(
            item,
            0,
            l.finalAssessmentNotTested,
            l.finalAssessmentLowEvidence,
          ),
        );
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (lines.isNotEmpty)
          ExpansionTile(
            key: const Key('finalSkillDetails'),
            title: Text(l.finalReportDetails),
            tilePadding: EdgeInsets.zero,
            shape: const Border(),
            expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.space2,
                  ),
                  child: Text(line),
                ),
            ],
          ),
        if (_hasUnverifiedDelta(content))
          Text(
            l.assessmentComparisonNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }
}

String _skillName(BuildContext context, String name) {
  final l = context.l10n;
  return switch (name.toUpperCase()) {
    'VOCABULARY' => l.roadmapSkillVocabulary,
    'GRAMMAR' => l.roadmapSkillGrammar,
    'LISTENING' => l.roadmapSkillListening,
    'READING' => l.roadmapSkillReading,
    'SPEAKING' => l.roadmapSkillSpeaking,
    'PRONUNCIATION' => l.roadmapSkillPronunciation,
    'WRITING' => l.goalSurveyFocusSkillWriting,
    _ => name,
  };
}

final class _FinalSkillScore {
  const _FinalSkillScore(this.label, this.score);
  final String label;
  final num score;
}

List<_FinalSkillScore> _finalSkillScores(
  Object? content, [
  String? label,
  int depth = 0,
]) {
  if (content == null || depth > 5) return const [];
  if (content is List) {
    return content
        .expand((item) => _finalSkillScores(item, label, depth + 1))
        .toList();
  }
  if (content is! Map || content['inTest'] == false) return const [];
  final score = content['scoreAfter'] ?? content['score'];
  if (score is num && score.isFinite && score >= 0 && score <= 100) {
    final name = content['skill'] ?? content['name'] ?? label;
    if (name is String && name.trim().isNotEmpty) {
      return [_FinalSkillScore(name.trim(), score)];
    }
  }
  if (content.containsKey('skill')) return const [];
  return content.entries
      .where(
        (entry) =>
            entry.key != 'score' &&
            entry.key != 'delta' &&
            entry.key != 'scoreDelta' &&
            entry.key != 'scoreImprovement',
      )
      .expand(
        (entry) =>
            _finalSkillScores(entry.value, entry.key.toString(), depth + 1),
      )
      .toList();
}

final class _FinalSkillChart extends StatelessWidget {
  const _FinalSkillChart({required this.scores});
  final List<_FinalSkillScore> scores;

  @override
  Widget build(BuildContext context) {
    if (scores.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    String label(String value) => _skillName(context, value);
    return Padding(
      key: const Key('finalAssessmentSkillChart'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final skill in scores) ...[
            Semantics(
              label: '${label(skill.label)} ${skill.score}/100',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(label(skill.label))),
                      const SizedBox(width: AppSpacing.space3),
                      Expanded(
                        child: Text(
                          '${skill.score}/100',
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.space1),
                    child: LinearProgressIndicator(
                      value: skill.score.clamp(0, 100) / 100,
                      minHeight: AppSpacing.space2,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ],
              ),
            ),
            if (skill != scores.last) const SizedBox(height: AppSpacing.space3),
          ],
        ],
      ),
    );
  }
}

final class _CompletionSkills extends StatelessWidget {
  const _CompletionSkills({required this.completion});
  final FinalAssessmentCompletion completion;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < completion.skills.length; i++)
          if (completion.skills[i].score != null ||
              completion.skills[i].cefr != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space3),
              child: Wrap(
                spacing: AppSpacing.space3,
                runSpacing: AppSpacing.space1,
                children: [
                  // The completion schema has no skill identifier; retain order.
                  Text(
                    l.assessmentSkillNumber(i + 1),
                    style: theme.textTheme.labelLarge,
                  ),
                  if (completion.skills[i].cefr case final cefr?) Text(cefr),
                  if (completion.skills[i].score case final score?)
                    Text('$score/100'),
                ],
              ),
            ),
      ],
    );
  }
}

final class _AssessmentScaffold extends StatelessWidget {
  const _AssessmentScaffold({
    required this.title,
    required this.child,
    this.onRefresh,
    this.footer,
  });
  final String title;
  final Widget child;
  final Widget? footer;
  final Future<void> Function()? onRefresh;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final painter =
          TextPainter(
            text: TextSpan(
              text: title,
              style:
                  Theme.of(context).appBarTheme.titleTextStyle ??
                  AppTypography.appBarTitle(Colors.white),
            ),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(
            maxWidth:
                (constraints.maxWidth -
                        AppMetrics.appBarHeight * 2 -
                        AppSpacing.space4 * 2)
                    .clamp(1, double.infinity),
          );
      final height = (painter.height + AppSpacing.space4).clamp(
        AppMetrics.appBarHeight,
        double.infinity,
      );
      final lines = painter.computeLineMetrics().length;
      painter.dispose();
      return Scaffold(
        appBar: nexLingoAppBar(
          context,
          title: Text(title, maxLines: lines),
          toolbarHeight: height,
          leadingWidth: AppMetrics.appBarHeight,
          titleSpacing: AppSpacing.space4,
          leading: BackButton(onPressed: () => _leave(context)),
        ),
        bottomNavigationBar: footer == null
            ? null
            : Material(
                color: Theme.of(context).colorScheme.surface,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space5,
                      vertical: AppSpacing.space3,
                    ),
                    child: Center(
                      heightFactor: 1,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: ContentConstraints.formMaxWidth,
                        ),
                        child: footer,
                      ),
                    ),
                  ),
                ),
              ),
        body: SafeArea(
          bottom: footer == null,
          child: LayoutBuilder(
            builder: (context, viewport) {
              final scroll = SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: footer == null ? 0 : viewport.maxHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space5),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: ContentConstraints.formMaxWidth,
                        ),
                        child: child,
                      ),
                    ),
                  ),
                ),
              );
              return onRefresh == null
                  ? scroll
                  : NexLingoRefreshIndicator(
                      indicatorKey: const Key('finalAssessmentReportRefresh'),
                      onRefresh: onRefresh!,
                      child: scroll,
                    );
            },
          ),
        ),
      );
    },
  );
}

final class _AssessmentConsumer extends StatelessWidget {
  const _AssessmentConsumer({required this.builder, this.onState});
  final Widget Function(BuildContext, FinalAssessmentState) builder;
  final ValueChanged<FinalAssessmentState>? onState;
  @override
  Widget build(BuildContext context) =>
      BlocConsumer<FinalAssessmentCubit, FinalAssessmentState>(
        listener: (context, state) {
          if (state.failure != null) {
            AppNotification.showError(
              message:
                  state.failure?.cause ==
                      FinalAssessmentFailure.completionUncertain
                  ? context.l10n.finalAssessmentCompletionUncertain
                  : context.l10n.finalAssessmentError,
            );
          }
          onState?.call(state);
        },
        builder: builder,
      );
}
