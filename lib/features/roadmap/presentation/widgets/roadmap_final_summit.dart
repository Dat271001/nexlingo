import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_motion.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_cubit.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_entry.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';

import 'roadmap_details_sheet.dart';
import 'roadmap_path_nodes.dart' show RoadmapStageCurvePainter;

/// Final Summit destination appended after the last week of the Personalized Roadmap.
/// Consumes the existing `FinalAssessmentCubit` without duplicating API or session logic.
final class RoadmapFinalSummit extends StatefulWidget {
  const RoadmapFinalSummit({
    this.currentRoadmapVersion,
    this.hasRoadmapWeeks = true,
    this.onReturn,
    super.key,
  });

  final int? currentRoadmapVersion;
  final bool hasRoadmapWeeks;
  final VoidCallback? onReturn;

  @override
  State<RoadmapFinalSummit> createState() => _RoadmapFinalSummitState();
}

enum _SummitDisplayKind {
  loading,
  error,
  locked,
  readyToStart,
  inProgress,
  completed,
}

bool _isMachineReasonCode(String text) =>
    RegExp(r'^[A-Z0-9_:-]+$').hasMatch(text);

final class _RoadmapFinalSummitState extends State<RoadmapFinalSummit> {
  bool _navigating = false;
  bool _openingDetails = false;

  Future<void> _showDetails(FinalAssessmentCubit? cubit) async {
    if (_openingDetails || _navigating) return;
    _openingDetails = true;
    try {
      final destination = await showModalBottomSheet<String>(
        context: context,
        useRootNavigator: true,
        sheetAnimationStyle: AppMotion.sheetStyle(context),
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: false,
        enableDrag: false,
        builder: (context) => cubit == null
            ? _details(context, _SummitDisplayKind.locked, null, null)
            : BlocBuilder<FinalAssessmentCubit, FinalAssessmentState>(
                bloc: cubit,
                builder: (context, state) =>
                    _details(context, _resolveKind(state), cubit, state),
              ),
      );
      if (mounted && destination != null && cubit != null && !cubit.isClosed) {
        await _navigate(cubit, destination);
      }
    } finally {
      _openingDetails = false;
    }
  }

  Future<void> _navigate(FinalAssessmentCubit cubit, String destination) async {
    if (_navigating) return;
    setState(() => _navigating = true);
    try {
      await context.push<void>(destination);
      if (!mounted || cubit.isClosed) return;
      await cubit.refresh(force: true);
      if (mounted) widget.onReturn?.call();
    } finally {
      if (mounted) setState(() => _navigating = false);
    }
  }

  _SummitDisplayKind _resolveKind(FinalAssessmentState state) {
    final phase = state.phase;
    if (phase == FinalAssessmentPhase.loading) {
      return _SummitDisplayKind.loading;
    }
    if (phase == FinalAssessmentPhase.error) {
      return _SummitDisplayKind.error;
    }

    final access = state.eligibility;
    final report = state.report;
    final roadmapVersion = widget.currentRoadmapVersion;
    final versionMatches =
        roadmapVersion == null ||
        access?.roadmapVersion == null ||
        access?.roadmapVersion == roadmapVersion;

    if (phase == FinalAssessmentPhase.inProgress &&
        access?.activeSessionId != null &&
        versionMatches) {
      return _SummitDisplayKind.inProgress;
    }

    final isReportPhase =
        phase == FinalAssessmentPhase.reportPending ||
        phase == FinalAssessmentPhase.reportReady ||
        phase == FinalAssessmentPhase.roadmapGenerating ||
        phase == FinalAssessmentPhase.nextRoadmapReady;

    if (isReportPhase) {
      final validCurrentReport =
          report != null &&
          access?.activeSessionId == null &&
          access?.roadmapVersion != null &&
          report.roadmapVersion == access?.roadmapVersion &&
          (roadmapVersion == null || report.roadmapVersion == roadmapVersion);
      if (validCurrentReport) {
        return _SummitDisplayKind.completed;
      }
      // Historical report from an earlier roadmapVersion must never be treated
      // as completion of the current roadmap.
      if (roadmapVersion != null &&
          report != null &&
          report.roadmapVersion != roadmapVersion) {
        return _SummitDisplayKind.locked;
      }
      return _SummitDisplayKind.error;
    }

    if (phase == FinalAssessmentPhase.readyToStart && versionMatches) {
      return _SummitDisplayKind.readyToStart;
    }

    return _SummitDisplayKind.locked;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FinalAssessmentCubit?>();
    if (cubit == null) {
      return _content(context, _SummitDisplayKind.locked, null);
    }
    return BlocConsumer<FinalAssessmentCubit, FinalAssessmentState>(
      bloc: cubit,
      listenWhen: (before, after) => before.failure != after.failure,
      listener: (context, state) {
        if (state.failure != null &&
            TickerMode.valuesOf(context).enabled &&
            (ModalRoute.of(context)?.isCurrent ?? true)) {
          AppNotification.showError(message: context.l10n.finalAssessmentError);
        }
      },
      builder: (context, state) =>
          _content(context, _resolveKind(state), cubit),
    );
  }

  Widget _content(
    BuildContext context,
    _SummitDisplayKind kind,
    FinalAssessmentCubit? cubit,
  ) {
    final l = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final completed = kind == _SummitDisplayKind.completed;
    final active =
        kind == _SummitDisplayKind.readyToStart ||
        kind == _SummitDisplayKind.inProgress;
    final statusColor = completed
        ? context.appColors.success
        : active
        ? colors.primary
        : colors.onSurfaceVariant;
    final status = switch (kind) {
      _SummitDisplayKind.loading => l.roadmapSummitLoading,
      _SummitDisplayKind.error => l.finalAssessmentRefresh,
      _SummitDisplayKind.locked => l.roadmapLocked,
      _SummitDisplayKind.readyToStart => l.finalAssessmentStart,
      _SummitDisplayKind.inProgress => l.roadmapSummitContinue,
      _SummitDisplayKind.completed => l.roadmapSummitCompleted,
    };
    return Column(
      key: const Key('roadmapFinalAssessment'),
      children: [
        ExcludeSemantics(
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: CustomPaint(
              painter: RoadmapStageCurvePainter(
                from: .5,
                to: .5,
                color: colors.outlineVariant,
              ),
            ),
          ),
        ),
        Semantics(
          button: true,
          label: l.roadmapPathFinalTitle,
          value: status,
          child: Tooltip(
            message: l.roadmapPathFinalTitle,
            child: InkWell(
              key: const Key('roadmapSummitDetailsButton'),
              overlayColor: WidgetStatePropertyAll(
                colors.primary.withValues(alpha: .08),
              ),
              onTap: () => unawaited(_showDetails(cubit)),
              borderRadius: BorderRadius.circular(48),
              child: ExcludeSemantics(
                child: SizedBox(
                  width: 112,
                  height: 120,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      for (final left in [true, false])
                        Positioned(
                          bottom: 3,
                          left: left ? 30 : 62,
                          child: Transform.rotate(
                            angle: left ? .22 : -.22,
                            child: Container(
                              width: 20,
                              height: 40,
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      Material(
                        key: kind == _SummitDisplayKind.locked
                            ? const Key('roadmapSummitLockedBadge')
                            : completed
                            ? const Key('roadmapSummitCompletedBadge')
                            : null,
                        elevation: 2,
                        shadowColor: colors.shadow.withValues(alpha: .16),
                        shape: const CircleBorder(),
                        color: colors.primaryContainer,
                        child: Container(
                          width: 100,
                          height: 100,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.primary.withValues(alpha: .3),
                            ),
                          ),
                          child: DecoratedBox(
                            key: const Key('roadmapSummitMedal'),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.primary,
                              border: Border.all(
                                color: colors.onPrimary.withValues(alpha: .35),
                              ),
                            ),
                            child: Icon(
                              Icons.emoji_events_rounded,
                              size: 46,
                              color: colors.onPrimary,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 20,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.surface,
                            border: Border.all(color: colors.outlineVariant),
                          ),
                          child: kind == _SummitDisplayKind.loading
                              ? Padding(
                                  key: const Key('roadmapSummitLoading'),
                                  padding: const EdgeInsets.all(7),
                                  child: CircularProgressIndicator(
                                    value:
                                        MediaQuery.disableAnimationsOf(context)
                                        ? 1
                                        : null,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  completed
                                      ? Icons.check_rounded
                                      : kind == _SummitDisplayKind.locked
                                      ? Icons.lock_rounded
                                      : kind == _SummitDisplayKind.error
                                      ? Icons.refresh_rounded
                                      : Icons.arrow_outward_rounded,
                                  color: statusColor,
                                  size: 18,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _details(
    BuildContext context,
    _SummitDisplayKind kind,
    FinalAssessmentCubit? cubit,
    FinalAssessmentState? state,
  ) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final rawReason = state?.eligibility?.reason?.trim();
    final reason =
        rawReason?.isNotEmpty == true && !_isMachineReasonCode(rawReason!)
        ? rawReason
        : null;
    final report = state?.report;
    final action = switch (kind) {
      _SummitDisplayKind.loading => FilledButton.icon(
        onPressed: null,
        icon: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            key: const Key('roadmapSummitSheetLoading'),
            value: MediaQuery.disableAnimationsOf(context) ? 1 : null,
            strokeWidth: 2,
          ),
        ),
        label: Text(l.roadmapSummitLoading),
      ),
      _SummitDisplayKind.locked => FilledButton.icon(
        key: const Key('roadmapSummitLockedAction'),
        onPressed: null,
        icon: const Icon(Icons.lock_rounded, size: 18),
        label: Text(l.roadmapLocked),
      ),
      _SummitDisplayKind.error => FilledButton.icon(
        key: const Key('roadmapSummitRetry'),
        onPressed: cubit == null ? null : () => cubit.refresh(force: true),
        icon: const Icon(Icons.refresh_rounded, size: 18),
        label: Text(l.finalAssessmentRefresh),
      ),
      _SummitDisplayKind.readyToStart => FilledButton.icon(
        key: const Key('roadmapSummitStartButton'),
        onPressed: _navigating
            ? null
            : () => Navigator.pop(context, finalAssessmentPath),
        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
        label: Text(l.finalAssessmentStart),
      ),
      _SummitDisplayKind.inProgress => FilledButton.icon(
        key: const Key('roadmapSummitContinueButton'),
        onPressed: _navigating
            ? null
            : () => Navigator.pop(context, '$finalAssessmentPath/session'),
        icon: const Icon(Icons.play_arrow_rounded, size: 18),
        label: Text(l.roadmapSummitContinue),
      ),
      _SummitDisplayKind.completed => FilledButton.icon(
        key: const Key('roadmapSummitResultButton'),
        onPressed: _navigating || report == null
            ? null
            : () => Navigator.pop(context, finalReportPath(report.id)),
        icon: const Icon(Icons.assessment_outlined, size: 18),
        label: Text(
          state?.phase == FinalAssessmentPhase.nextRoadmapReady
              ? l.finalAssessmentOpenRoadmap
              : l.finalAssessmentResults,
        ),
      ),
    };
    final statusLabel = switch (kind) {
      _SummitDisplayKind.loading => l.roadmapSummitLoading,
      _SummitDisplayKind.error => l.finalAssessmentRefresh,
      _SummitDisplayKind.locked => l.roadmapLocked,
      _SummitDisplayKind.readyToStart => l.roadmapAvailable,
      _SummitDisplayKind.inProgress => l.roadmapInProgressBadge,
      _SummitDisplayKind.completed => l.roadmapSummitCompleted,
    };
    final statusIcon = switch (kind) {
      _SummitDisplayKind.loading => Icons.hourglass_top_rounded,
      _SummitDisplayKind.error => Icons.refresh_rounded,
      _SummitDisplayKind.locked => Icons.lock_outline_rounded,
      _SummitDisplayKind.readyToStart => Icons.play_circle_outline_rounded,
      _SummitDisplayKind.inProgress => Icons.play_arrow_rounded,
      _SummitDisplayKind.completed => Icons.check_circle_outline_rounded,
    };
    return RoadmapDetailsSheet(
      key: const Key('roadmapFinalSheet'),
      title: l.roadmapPathFinalTitle,
      footer: action,
      body: ListView(
        key: const Key('roadmapFinalSheetBody'),
        padding: EdgeInsets.zero,
        children: [
          ColoredBox(
            key: const Key('roadmapFinalOverview'),
            color: Color.alphaBlend(
              colors.primary.withValues(alpha: .07),
              colors.surface,
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Builder(
                builder: (context) {
                  final largeText =
                      MediaQuery.textScalerOf(context).scale(14) > 20;
                  final artwork = ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/images/roadmap_mountains.png',
                        key: const Key('roadmapSummitArtwork'),
                        width: 80,
                        height: largeText ? 64 : 112,
                        fit: BoxFit.cover,
                        alignment: Alignment.centerRight,
                        cacheWidth:
                            (336 * MediaQuery.devicePixelRatioOf(context))
                                .ceil(),
                        errorBuilder: (_, _, _) =>
                            SizedBox(width: 80, height: largeText ? 64 : 112),
                      ),
                    ),
                  );
                  final intro = Text(
                    l.roadmapSummitSubtitle,
                    key: const Key('roadmapSummitIntro'),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                      color: colors.onSurface,
                    ),
                  );
                  final trophy = Icon(
                    Icons.emoji_events_rounded,
                    color: colors.primary,
                    size: 32,
                  );
                  if (largeText) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(children: [trophy, const Spacer(), artwork]),
                        const SizedBox(height: 12),
                        intro,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [trophy, const SizedBox(height: 12), intro],
                        ),
                      ),
                      const SizedBox(width: 16),
                      artwork,
                    ],
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      statusIcon,
                      size: 22,
                      color: kind == _SummitDisplayKind.locked
                          ? colors.onSurfaceVariant
                          : colors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        statusLabel,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                if (kind == _SummitDisplayKind.locked) ...[
                  const SizedBox(height: 12),
                  Text(
                    reason ??
                        (state == null
                            ? l.roadmapUnavailable
                            : l.roadmapSummitLockedHint),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ],
                if (kind == _SummitDisplayKind.error) ...[
                  const SizedBox(height: 12),
                  Text(
                    l.finalAssessmentError,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
                if (kind == _SummitDisplayKind.completed &&
                    report != null &&
                    !report.skipped &&
                    report.cefrAfter?.isNotEmpty == true) ...[
                  const SizedBox(height: 16),
                  Text(
                    !report.placementSkipped &&
                            report.cefrBefore?.isNotEmpty == true
                        ? '${report.cefrBefore} → ${report.cefrAfter}'
                        : report.cefrAfter!,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
