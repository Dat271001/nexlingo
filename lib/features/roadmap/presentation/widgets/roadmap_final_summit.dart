import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_cubit.dart';
import 'package:nexlingo/features/final_assessment/presentation/final_assessment_entry.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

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
    if (cubit == null) return const SizedBox.shrink();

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
      builder: (context, state) {
        final kind = _resolveKind(state);
        if (!widget.hasRoadmapWeeks &&
            (kind == _SummitDisplayKind.loading ||
                kind == _SummitDisplayKind.locked)) {
          return const SizedBox.shrink();
        }

        final l = context.l10n;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final appColors = context.appColors;
        final dark = theme.brightness == Brightness.dark;

        final isCompleted = kind == _SummitDisplayKind.completed;
        final isLocked = kind == _SummitDisplayKind.locked;
        final isActive =
            kind == _SummitDisplayKind.readyToStart ||
            kind == _SummitDisplayKind.inProgress;

        final accent = isCompleted
            ? appColors.success
            : isActive
            ? colors.primary
            : isLocked
            ? colors.onSurfaceVariant
            : colors.primary;

        final cardColor = isCompleted
            ? appColors.successSurface
            : isActive
            ? (dark ? AppColors.darkPrimarySurface : AppColors.blue10)
            : colors.surfaceContainerLow;

        final borderColor = isCompleted
            ? appColors.success.withValues(alpha: .28)
            : isActive
            ? colors.primary.withValues(alpha: .36)
            : colors.outlineVariant;

        final rawReason = state.eligibility?.reason?.trim();
        final humanReason =
            rawReason != null &&
                rawReason.isNotEmpty &&
                !_isMachineReasonCode(rawReason) &&
                rawReason != l.roadmapSummitLockedHint
            ? rawReason
            : null;

        final report = state.report;
        final cefrSummary =
            isCompleted &&
                report != null &&
                !report.skipped &&
                report.cefrAfter != null &&
                report.cefrAfter!.trim().isNotEmpty
            ? (!report.placementSkipped &&
                      report.cefrBefore != null &&
                      report.cefrBefore!.trim().isNotEmpty
                  ? '${report.cefrBefore!.trim()} → ${report.cefrAfter!.trim()}'
                  : report.cefrAfter!.trim())
            : null;

        return Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.space3,
            bottom: AppSpacing.space4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.hasRoadmapWeeks)
                ExcludeSemantics(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: SizedBox(
                        height: 28,
                        child: CustomPaint(
                          painter: _SummitAscentTrailPainter(
                            color: accent,
                            bedColor: colors.primary.withValues(alpha: .08),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Semantics(
                container: true,
                enabled: !isLocked,
                child: NexLingoCard(
                  key: const Key('roadmapFinalAssessment'),
                  borderRadius: BorderRadius.circular(AppRadius.x2Large),
                  color: cardColor,
                  border: BorderSide(
                    color: borderColor,
                    width: isActive ? 1.5 : 1,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.x2Large),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 0,
                          right: 0,
                          width: 170,
                          height: 120,
                          child: ExcludeSemantics(
                            child: IgnorePointer(
                              child: RepaintBoundary(
                                child: CustomPaint(
                                  painter: _SummitPeakPainter(
                                    navy: dark
                                        ? AppColors.blue90
                                        : AppColors.textPrimary,
                                    primary: accent,
                                    flagColor: isLocked
                                        ? colors.outlineVariant
                                        : isCompleted
                                        ? appColors.success
                                        : AppColors.accent,
                                    dark: dark,
                                    locked: isLocked,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.space5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Wrap(
                                spacing: AppSpacing.space2,
                                runSpacing: AppSpacing.space2,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.space2 + 2,
                                      vertical: AppSpacing.space1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isActive
                                          ? AppColors.textPrimary.withValues(
                                              alpha: dark ? .55 : .92,
                                            )
                                          : accent.withValues(alpha: .12),
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.pill,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ExcludeSemantics(
                                          child: Icon(
                                            isCompleted
                                                ? Icons.emoji_events_rounded
                                                : Icons.flag_rounded,
                                            size: 14,
                                            color: isActive
                                                ? Colors.white
                                                : accent,
                                          ),
                                        ),
                                        const SizedBox(
                                          width: AppSpacing.space1 + 2,
                                        ),
                                        Flexible(
                                          child: Text(
                                            l.roadmapSummitBadge,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                                  color: isActive
                                                      ? Colors.white
                                                      : accent,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: .5,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isCompleted)
                                    Container(
                                      key: const Key(
                                        'roadmapSummitCompletedBadge',
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.space2 + 2,
                                        vertical: AppSpacing.space1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: appColors.success.withValues(
                                          alpha: .16,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          ExcludeSemantics(
                                            child: Icon(
                                              Icons.check_circle_rounded,
                                              size: 14,
                                              color: appColors.success,
                                            ),
                                          ),
                                          const SizedBox(
                                            width: AppSpacing.space1,
                                          ),
                                          Text(
                                            l.roadmapSummitCompleted,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                                  color: appColors.success,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  if (kind == _SummitDisplayKind.inProgress)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.space2 + 2,
                                        vertical: AppSpacing.space1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.primary.withValues(
                                          alpha: .14,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                      ),
                                      child: Text(
                                        l.roadmapSummitInProgressBadge,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: colors.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                  if (cefrSummary != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.space2 + 2,
                                        vertical: AppSpacing.space1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.surface.withValues(
                                          alpha: .8,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                        border: Border.all(
                                          color: appColors.success.withValues(
                                            alpha: .24,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        cefrSummary,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: appColors.title,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.space3),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l.roadmapSummitTitle,
                                          style: theme.textTheme.titleLarge
                                              ?.copyWith(
                                                color: isLocked
                                                    ? colors.onSurfaceVariant
                                                    : appColors.title,
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                        const SizedBox(
                                          height: AppSpacing.space1 + 2,
                                        ),
                                        Text(
                                          l.roadmapSummitSubtitle,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: colors.onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isLocked) ...[
                                    const SizedBox(width: AppSpacing.space3),
                                    Container(
                                      key: const Key(
                                        'roadmapSummitLockedBadge',
                                      ),
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: colors.surfaceContainerHighest
                                            .withValues(alpha: .7),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: colors.outlineVariant,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.lock_outline_rounded,
                                        size: 20,
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: AppSpacing.space4),
                              switch (kind) {
                                _SummitDisplayKind.loading => Container(
                                  key: const Key('roadmapSummitLoading'),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.space3,
                                    vertical: AppSpacing.space2 + 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surface.withValues(
                                      alpha: .65,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.medium,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      ExcludeSemantics(
                                        child:
                                            MediaQuery.disableAnimationsOf(
                                              context,
                                            )
                                            ? Icon(
                                                Icons.hourglass_top_rounded,
                                                size: 16,
                                                color: colors.primary,
                                              )
                                            : SizedBox.square(
                                                dimension: 16,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: colors.primary,
                                                    ),
                                              ),
                                      ),
                                      const SizedBox(width: AppSpacing.space2),
                                      Expanded(
                                        child: Text(
                                          l.roadmapSummitLoading,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: colors.onSurfaceVariant,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _SummitDisplayKind.error => Container(
                                  padding: const EdgeInsets.all(
                                    AppSpacing.space3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surface.withValues(alpha: .8),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.medium,
                                    ),
                                    border: Border.all(
                                      color: colors.outlineVariant,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l.finalAssessmentError,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(color: appColors.body),
                                      ),
                                      const SizedBox(height: AppSpacing.space2),
                                      OutlinedButton.icon(
                                        key: const Key('roadmapSummitRetry'),
                                        onPressed: () =>
                                            cubit.refresh(force: true),
                                        icon: const Icon(
                                          Icons.refresh_rounded,
                                          size: 18,
                                        ),
                                        label: Text(l.finalAssessmentRefresh),
                                      ),
                                    ],
                                  ),
                                ),
                                _SummitDisplayKind.locked => Container(
                                  padding: const EdgeInsets.all(
                                    AppSpacing.space3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surface.withValues(alpha: .7),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.medium,
                                    ),
                                    border: Border.all(
                                      color: colors.outlineVariant.withValues(
                                        alpha: .7,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l.roadmapSummitLockedHint,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                      if (humanReason != null) ...[
                                        const SizedBox(
                                          height: AppSpacing.space1 + 2,
                                        ),
                                        Text(
                                          humanReason,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: appColors.body,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                _SummitDisplayKind.readyToStart =>
                                  NexLingoPrimaryButton(
                                    key: const Key('roadmapSummitStartButton'),
                                    label: l.finalAssessmentStart,
                                    onPressed: _navigating
                                        ? null
                                        : () => _navigate(
                                            cubit,
                                            finalAssessmentPath,
                                          ),
                                  ),
                                _SummitDisplayKind.inProgress =>
                                  NexLingoPrimaryButton(
                                    key: const Key(
                                      'roadmapSummitContinueButton',
                                    ),
                                    label: l.roadmapSummitContinue,
                                    onPressed: _navigating
                                        ? null
                                        : () => _navigate(
                                            cubit,
                                            '$finalAssessmentPath/session',
                                          ),
                                  ),
                                _SummitDisplayKind.completed => Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (state.phase ==
                                            FinalAssessmentPhase
                                                .reportPending ||
                                        state.phase ==
                                            FinalAssessmentPhase
                                                .roadmapGenerating) ...[
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: AppSpacing.space3,
                                        ),
                                        child: Text(
                                          state.phase ==
                                                  FinalAssessmentPhase
                                                      .reportPending
                                              ? l.finalAssessmentPending
                                              : l.finalAssessmentGenerating,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: appColors.body,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                    ],
                                    NexLingoPrimaryButton(
                                      key: const Key(
                                        'roadmapSummitResultButton',
                                      ),
                                      label:
                                          state.phase ==
                                              FinalAssessmentPhase
                                                  .nextRoadmapReady
                                          ? l.finalAssessmentOpenRoadmap
                                          : l.finalAssessmentResults,
                                      onPressed: _navigating || report == null
                                          ? null
                                          : () => _navigate(
                                              cubit,
                                              finalReportPath(report.id),
                                            ),
                                    ),
                                  ],
                                ),
                              },
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

final class _SummitAscentTrailPainter extends CustomPainter {
  const _SummitAscentTrailPainter({
    required this.color,
    required this.bedColor,
  });

  final Color color;
  final Color bedColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final cx = size.width * .5;
    final path = Path()
      ..moveTo(cx, 0)
      ..lineTo(cx, size.height);

    canvas.drawPath(
      path,
      Paint()
        ..color = bedColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );

    final dashPaint = Paint()
      ..color = color.withValues(alpha: .75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    var y = 2.0;
    while (y < size.height - 3) {
      canvas.drawLine(
        Offset(cx, y),
        Offset(cx, (y + 5).clamp(0.0, size.height)),
        dashPaint,
      );
      y += 9;
    }
  }

  @override
  bool shouldRepaint(covariant _SummitAscentTrailPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.bedColor != bedColor;
}

final class _SummitPeakPainter extends CustomPainter {
  const _SummitPeakPainter({
    required this.navy,
    required this.primary,
    required this.flagColor,
    required this.dark,
    required this.locked,
  });

  final Color navy;
  final Color primary;
  final Color flagColor;
  final bool dark;
  final bool locked;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;

    final secondaryRidge = Path()
      ..moveTo(w * .16, h * .95)
      ..lineTo(w * .48, h * .44)
      ..lineTo(w * .68, h * .66)
      ..lineTo(w, h * .48)
      ..lineTo(w, h * .95)
      ..close();
    canvas.drawPath(
      secondaryRidge,
      Paint()..color = primary.withValues(alpha: locked ? .07 : .12),
    );

    final peak = Offset(w * .72, h * .24);
    final mainSummit = Path()
      ..moveTo(w * .36, h)
      ..lineTo(peak.dx, peak.dy)
      ..lineTo(w * 1.05, h * .82)
      ..lineTo(w * 1.05, h)
      ..close();
    canvas.drawPath(
      mainSummit,
      Paint()
        ..color = navy.withValues(alpha: locked ? .06 : (dark ? .30 : .11)),
    );

    final snow = Path()
      ..moveTo(peak.dx, peak.dy)
      ..lineTo(w * .64, h * .40)
      ..lineTo(w * .70, h * .38)
      ..lineTo(w * .74, h * .43)
      ..lineTo(w * .80, h * .37)
      ..close();
    canvas.drawPath(
      snow,
      Paint()
        ..color = Colors.white.withValues(
          alpha: locked ? .22 : (dark ? .22 : .55),
        ),
    );

    final poleTop = Offset(peak.dx, peak.dy - 14);
    canvas.drawLine(
      peak,
      poleTop,
      Paint()
        ..color = navy.withValues(alpha: locked ? .28 : .55)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
    final pennant = Path()
      ..moveTo(poleTop.dx, poleTop.dy)
      ..lineTo(poleTop.dx + 11, poleTop.dy + 4)
      ..lineTo(poleTop.dx, poleTop.dy + 8)
      ..close();
    canvas.drawPath(
      pennant,
      Paint()..color = flagColor.withValues(alpha: locked ? .45 : .88),
    );
  }

  @override
  bool shouldRepaint(covariant _SummitPeakPainter oldDelegate) =>
      oldDelegate.navy != navy ||
      oldDelegate.primary != primary ||
      oldDelegate.flagColor != flagColor ||
      oldDelegate.dark != dark ||
      oldDelegate.locked != locked;
}
