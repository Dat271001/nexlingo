import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';

enum RoadmapStagePosition {
  past,
  current,
  upcoming,
  unknown;

  static RoadmapStagePosition fromNumbers(int? week, int? current) {
    if (week == null || current == null || week < 1 || current < 1) {
      return unknown;
    }
    if (week == current) return RoadmapStagePosition.current;
    return week < current ? past : upcoming;
  }
}

/// Computes horizontal checkpoint indentation for the alternating mountain path
/// without cramping narrow 320px viewports or large accessibility text scales.
double roadmapCheckpointIndent(double maxWidth, {required bool largeText}) {
  if (maxWidth < 340 || largeText) return 10;
  if (maxWidth < 420) return 22;
  return 34;
}

/// Expedition stage heading for a real backend week (`OnboardingMilestone`).
final class RoadmapExpeditionStageHeader extends StatelessWidget {
  const RoadmapExpeditionStageHeader({
    required this.week,
    required this.stageOrder,
    required this.position,
    required this.expanded,
    required this.onToggle,
    super.key,
  });

  final OnboardingMilestone week;
  final int stageOrder;
  final RoadmapStagePosition position;
  final bool expanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = context.appColors;
    final dark = theme.brightness == Brightness.dark;
    final number = week.weekNumber;
    final isCurrent = position == RoadmapStagePosition.current;
    final isPast = position == RoadmapStagePosition.past;
    final isUpcomingLocked =
        position == RoadmapStagePosition.upcoming && onToggle == null;
    final weekTitle = week.title?.trim();
    final hasWeekTitle = weekTitle != null && weekTitle.isNotEmpty;

    final badgeColor = isCurrent
        ? colors.primary
        : isPast
        ? appColors.success
        : colors.onSurfaceVariant;
    final badgeFill = isCurrent
        ? colors.primaryContainer
        : isPast
        ? appColors.successSurface
        : colors.surfaceContainerLow;

    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.space3,
        bottom: AppSpacing.space2,
      ),
      child: Semantics(
        button: true,
        enabled: onToggle != null,
        expanded: onToggle == null ? null : expanded,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: ValueKey('roadmapWeekToggle-${week.weekNumber}'),
            onTap: onToggle,
            borderRadius: BorderRadius.circular(AppRadius.large),
            splashFactory: NoSplash.splashFactory,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            child: Container(
              constraints: const BoxConstraints(
                minHeight: AppMetrics.touchTarget,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space3,
                vertical: AppSpacing.space1,
              ),
              decoration: BoxDecoration(
                color: isCurrent
                    ? colors.primaryContainer.withValues(alpha: dark ? .45 : .5)
                    : colors.surfaceContainerLow.withValues(
                        alpha: dark ? .5 : .7,
                      ),
                borderRadius: BorderRadius.circular(AppRadius.large),
                border: Border.all(
                  color: isCurrent
                      ? colors.primary.withValues(alpha: .24)
                      : colors.outlineVariant.withValues(alpha: .65),
                ),
              ),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: badgeFill,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: badgeColor.withValues(alpha: .26),
                        ),
                      ),
                      child: Icon(
                        isCurrent
                            ? Icons.terrain_rounded
                            : isPast
                            ? Icons.outlined_flag_rounded
                            : Icons.landscape_outlined,
                        size: 18,
                        color: badgeColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            number == null
                                ? l.roadmapMilestone
                                : isCurrent
                                ? l.roadmapCurrentWeek(number)
                                : l.roadmapWeek(number),
                            key: ValueKey('roadmapWeek-${week.weekNumber}'),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: isCurrent
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                              fontWeight: isCurrent
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                        if (hasWeekTitle) ...[
                          Text(
                            weekTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isUpcomingLocked
                                  ? colors.onSurfaceVariant
                                  : appColors.title,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  ExcludeSemantics(
                    child: Icon(
                      isUpcomingLocked
                          ? Icons.lock_outline_rounded
                          : expanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: AppMetrics.icon,
                      color: isCurrent
                          ? colors.primary
                          : colors.onSurfaceVariant,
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

/// Wraps a checkpoint card in an alternating left/right mountain trail layout
/// with a geometrically aligned S-curve trail connector and subtle alpine scenery.
final class RoadmapTrailCheckpointItem extends StatelessWidget {
  const RoadmapTrailCheckpointItem({
    required this.trailIndex,
    required this.showTopConnector,
    required this.status,
    required this.previewOnly,
    required this.child,
    super.key,
  });

  final int trailIndex;
  final bool showTopConnector;
  final RoadmapModuleStatus status;
  final bool previewOnly;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final appColors = context.appColors;
    final isLeft = trailIndex.isEven;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 18;

    final trailColor = !previewOnly && status == RoadmapModuleStatus.completed
        ? appColors.success
        : !previewOnly &&
              (status == RoadmapModuleStatus.inProgress ||
                  status == RoadmapModuleStatus.available)
        ? colors.primary
        : colors.outlineVariant;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final indent = roadmapCheckpointIndent(width, largeText: largeText);
        final visualLeft = isRtl ? !isLeft : isLeft;
        final prevVisualLeft = !visualLeft;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showTopConnector)
              ExcludeSemantics(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: SizedBox(
                      height: 12,
                      child: CustomPaint(
                        painter: _MountainTrailConnectorPainter(
                          fromLeft: prevVisualLeft,
                          toLeft: visualLeft,
                          indent: indent,
                          trailColor: trailColor,
                          bedColor: colors.primary.withValues(alpha: .08),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                if (indent >= 22)
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: visualLeft ? null : 0,
                    right: visualLeft ? 0 : null,
                    width: indent - 4,
                    child: ExcludeSemantics(
                      child: IgnorePointer(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: _MarginAlpineAccentPainter(
                              seed: trailIndex,
                              color: colors.primary.withValues(alpha: .13),
                              navy: AppColors.textPrimary.withValues(
                                alpha: .09,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: isLeft ? 0 : indent,
                    end: isLeft ? indent : 0,
                  ),
                  child: child,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Decorative milestone rest stop shown at the end of a non-empty stage.
final class RoadmapStageRestStop extends StatelessWidget {
  const RoadmapStageRestStop({
    required this.stageOrder,
    required this.completed,
    super.key,
  });

  final int stageOrder;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = context.appColors;
    final accent = completed ? appColors.success : colors.primary;

    return ExcludeSemantics(
      child: IgnorePointer(
        child: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.space2),
          child: Column(
            children: [
              SizedBox(
                height: 14,
                width: 2,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: .28),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space3,
                  vertical: AppSpacing.space1,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: colors.outlineVariant.withValues(alpha: .7),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      completed
                          ? Icons.landscape_rounded
                          : Icons.landscape_outlined,
                      size: 14,
                      color: accent.withValues(alpha: .8),
                    ),
                    const SizedBox(width: AppSpacing.space1 + 2),
                    Flexible(
                      child: Text(
                        context.l10n.roadmapStageRestStop(stageOrder),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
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
    );
  }
}

final class _MountainTrailConnectorPainter extends CustomPainter {
  const _MountainTrailConnectorPainter({
    required this.fromLeft,
    required this.toLeft,
    required this.indent,
    required this.trailColor,
    required this.bedColor,
  });

  final bool fromLeft;
  final bool toLeft;
  final double indent;
  final Color trailColor;
  final Color bedColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final cardWidth = (size.width - indent).clamp(40.0, size.width);
    final leftAnchor = (cardWidth * .38).clamp(24.0, size.width - 24.0);
    final rightAnchor = (indent + cardWidth * .62).clamp(
      24.0,
      size.width - 24.0,
    );
    final startX = fromLeft ? leftAnchor : rightAnchor;
    final endX = toLeft ? leftAnchor : rightAnchor;

    final path = Path()
      ..moveTo(startX, 0)
      ..cubicTo(
        startX,
        size.height * .55,
        endX,
        size.height * .45,
        endX,
        size.height,
      );

    canvas.drawPath(
      path,
      Paint()
        ..color = bedColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );

    final dashPaint = Paint()
      ..color = trailColor.withValues(alpha: .72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    for (final metric in path.computeMetrics()) {
      var d = 1.0;
      while (d < metric.length) {
        final next = (d + 4.5).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(d, next), dashPaint);
        d += 8.5;
      }
      final mid = metric.getTangentForOffset(metric.length * .5)?.position;
      if (mid != null) {
        canvas.drawCircle(
          mid,
          2.6,
          Paint()..color = trailColor.withValues(alpha: .85),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MountainTrailConnectorPainter oldDelegate) =>
      oldDelegate.fromLeft != fromLeft ||
      oldDelegate.toLeft != toLeft ||
      oldDelegate.indent != indent ||
      oldDelegate.trailColor != trailColor ||
      oldDelegate.bedColor != bedColor;
}

final class _MarginAlpineAccentPainter extends CustomPainter {
  const _MarginAlpineAccentPainter({
    required this.seed,
    required this.color,
    required this.navy,
  });

  final int seed;
  final Color color;
  final Color navy;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 14 || size.height < 28) return;
    final cx = size.width * .5;
    final cy = size.height * .54;

    if (seed.isEven) {
      // Minimalist alpine pine silhouette
      final topTree = Path()
        ..moveTo(cx, cy - 11)
        ..lineTo(cx - 6, cy - 1)
        ..lineTo(cx + 6, cy - 1)
        ..close();
      final bottomTree = Path()
        ..moveTo(cx, cy - 5)
        ..lineTo(cx - 8, cy + 7)
        ..lineTo(cx + 8, cy + 7)
        ..close();
      canvas.drawPath(topTree, Paint()..color = color);
      canvas.drawPath(bottomTree, Paint()..color = color);
      canvas.drawLine(
        Offset(cx, cy + 7),
        Offset(cx, cy + 11),
        Paint()
          ..color = navy
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    } else {
      // Minimalist twin ridge silhouette
      final peak = Path()
        ..moveTo(cx - 9, cy + 7)
        ..lineTo(cx - 2, cy - 6)
        ..lineTo(cx + 3, cy + 1)
        ..lineTo(cx + 6, cy - 3)
        ..lineTo(cx + 10, cy + 7)
        ..close();
      canvas.drawPath(peak, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _MarginAlpineAccentPainter oldDelegate) =>
      oldDelegate.seed != seed ||
      oldDelegate.color != color ||
      oldDelegate.navy != navy;
}
