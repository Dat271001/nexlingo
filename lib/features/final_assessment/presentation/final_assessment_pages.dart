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
    setState(() => _completing = false);
    if (reportId != null) context.replace(finalReportPath(reportId));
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
                      if (!_completing && _completionRequested)
                        Text(l.finalAssessmentCompletionUncertain),
                      const SizedBox(height: AppSpacing.space4),
                      NexLingoPrimaryButton(
                        label: _completionRequested
                            ? l.finalAssessmentRefresh
                            : l.finalAssessmentComplete,
                        loading: _completing,
                        onPressed: _completing
                            ? null
                            : () => _complete(_completedSession!),
                      ),
                      TextButton(
                        onPressed: _completing ? null : () => _leave(context),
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

  void _schedule(FinalAssessmentState state) {
    _timer?.cancel();
    if (!_foreground ||
        !mounted ||
        state.phase != FinalAssessmentPhase.roadmapGenerating ||
        _polls >= 30) {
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
        await _cubit.checkGeneration();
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

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _AssessmentScaffold(
      title: l.finalAssessmentJourney,
      onRefresh: () async {
        _polls = 0;
        await _cubit.loadReport(widget.id);
      },
      child: _AssessmentConsumer(
        onState: _schedule,
        builder: (context, state) {
          final report = state.report?.id == widget.id ? state.report : null;
          final completion = state.completion?.assessmentId == widget.id
              ? state.completion
              : null;
          final cefrAfter = report?.cefrAfter ?? completion?.overallCefr;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (report == null && state.busy) const AppLoadingIndicator(),
              if (report != null) ...[
                Text(
                  l.finalAssessmentJourney,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.space5),
                if (report.skipped) Text(l.finalAssessmentSkipped),
                if (report.placementSkipped)
                  Text(l.finalAssessmentPlacementSkipped),
                if (!report.skipped &&
                    (report.cefrBefore != null || cefrAfter != null))
                  Wrap(
                    spacing: AppSpacing.space6,
                    runSpacing: AppSpacing.space3,
                    children: [
                      if (!report.placementSkipped && report.cefrBefore != null)
                        _Cefr(
                          label: l.finalAssessmentBefore,
                          value: report.cefrBefore!,
                        ),
                      if (cefrAfter != null)
                        _Cefr(label: l.finalAssessmentAfter, value: cefrAfter),
                    ],
                  ),
                const SizedBox(height: AppSpacing.space5),
                if (report.pending) ...[
                  Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(
                          context,
                        ).colorScheme.primaryContainer.withValues(alpha: .4),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.space6),
                        child: Icon(
                          Icons.assessment_outlined,
                          size: 48,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  Text(
                    l.finalAssessmentPending,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  Text(
                    l.finalAssessmentPendingBody,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  SizedBox(
                    height: 24,
                    child: state.busy
                        ? NexLingoLoader(
                            size: 24,
                            showBrand: false,
                            semanticLabel: l.finalAssessmentPending,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
                _ReportSection(
                  title: l.finalAssessmentSkills,
                  content: report.skills,
                  chart: report.ready
                      ? _FinalSkillChart(
                          scores: _finalSkillScores(report.skills),
                        )
                      : null,
                ),
                if (!report.skipped &&
                    report.skills == null &&
                    completion != null)
                  _CompletionSkills(completion: completion),
                if (!report.skipped &&
                    completion?.assessmentModel == 'BAYES_1PL_V1')
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.space4),
                    child: Text(
                      l.assessmentEstimateDisclaimer,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                _ReportSection(
                  title: l.finalAssessmentOverview,
                  content: report.overview,
                ),
                _ReportSection(
                  title: l.finalAssessmentStrengths,
                  content: report.strengths,
                ),
                _ReportSection(
                  title: l.finalAssessmentWeaknesses,
                  content: report.weaknesses,
                ),
                if (report.ready) ...[
                  _ReportSection(
                    title: l.finalAssessmentFeedback,
                    content: report.feedback,
                  ),
                  _ReportSection(
                    title: l.finalAssessmentFocus,
                    content: report.recommendation,
                  ),
                ],
                const SizedBox(height: AppSpacing.space4),
                if (state.phase == FinalAssessmentPhase.nextRoadmapReady)
                  NexLingoPrimaryButton(
                    label: l.finalAssessmentOpenRoadmap,
                    onPressed: _openRoadmap,
                  )
                else if (state.phase == FinalAssessmentPhase.roadmapGenerating)
                  Text(
                    l.finalAssessmentGenerating,
                    style: Theme.of(context).textTheme.titleMedium,
                  )
                else if (report.ready &&
                    report.nextRoadmapVersion == null &&
                    state.phase == FinalAssessmentPhase.reportReady) ...[
                  NexLingoPrimaryButton(
                    label: l.finalAssessmentGenerate,
                    loading: state.busy,
                    onPressed: state.busy
                        ? null
                        : () => _cubit.generateRoadmap(),
                  ),
                  TextButton(
                    key: const Key('nextRoadmapAdjust'),
                    onPressed: state.busy
                        ? null
                        : () async {
                            final options =
                                await showDialog<NextRoadmapOptions>(
                                  context: context,
                                  builder: (_) => NextRoadmapOptionsDialog(
                                    achievedCefr: report.cefrAfter,
                                  ),
                                );
                            if (mounted &&
                                options != null &&
                                !_cubit.isClosed) {
                              await _cubit.generateRoadmap(options: options);
                            }
                          },
                    child: Text(l.finalAssessmentAdjust),
                  ),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

final class _Cefr extends StatelessWidget {
  const _Cefr({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.bodyMedium),
      Text(
        value,
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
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
    required this.content,
    this.chart,
  });
  final String title;
  final Object? content;
  final Widget? chart;
  @override
  Widget build(BuildContext context) {
    final lines = finalReportLines(
      content,
      0,
      context.l10n.finalAssessmentNotTested,
      context.l10n.finalAssessmentLowEvidence,
    );
    final comparison = _hasUnverifiedDelta(content);
    if (lines.isEmpty && !comparison) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.space2),
          ?chart,
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.space1),
              child: Text(line),
            ),
          if (comparison)
            Text(
              context.l10n.assessmentComparisonNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}

final class _FinalSkillScore {
  const _FinalSkillScore(this.label, this.score);
  final String label;
  final double score;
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
  final score = content['score'];
  if (score is num && score.isFinite && score >= 0 && score <= 100) {
    final name = content['skill'] ?? content['name'] ?? label;
    if (name is String && name.trim().isNotEmpty) {
      return [_FinalSkillScore(name.trim(), score.toDouble())];
    }
  }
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
    final l = context.l10n;
    String label(String value) => switch (value.toUpperCase()) {
      'VOCABULARY' => l.roadmapSkillVocabulary,
      'GRAMMAR' => l.roadmapSkillGrammar,
      'LISTENING' => l.roadmapSkillListening,
      'READING' => l.roadmapSkillReading,
      'SPEAKING' => l.roadmapSkillSpeaking,
      'PRONUNCIATION' => l.roadmapSkillPronunciation,
      'WRITING' => l.goalSurveyFocusSkillWriting,
      _ => value,
    };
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
                      Flexible(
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
  });
  final String title;
  final Widget child;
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
        body: SafeArea(
          child: Builder(
            builder: (context) {
              final scroll = SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.space5),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: ContentConstraints.formMaxWidth,
                    ),
                    child: child,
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
