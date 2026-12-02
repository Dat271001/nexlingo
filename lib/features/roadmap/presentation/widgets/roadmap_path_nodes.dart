import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/features/onboarding/domain/entities/onboarding_roadmap.dart';
import '../roadmap_module_destination.dart';
import '../roadmap_stage_title.dart';
import 'roadmap_module_card.dart' show roadmapDisplayPercent;

bool roadmapStageAllows(OnboardingMilestone stage) =>
    stage.isAccessible != false &&
    stage.status?.trim().toUpperCase() != 'LOCKED';

bool roadmapModuleCompleted(OnboardingRoadmapModule module) =>
    module.isCompleted == true ||
    module.status == RoadmapModuleStatus.completed;

String roadmapModuleState(
  BuildContext context,
  OnboardingMilestone stage,
  OnboardingRoadmapModule module,
) {
  final l = context.l10n;
  if (!roadmapStageAllows(stage) || !module.canAccess) return l.roadmapLocked;
  if (roadmapModuleDestination(module) == null) return l.roadmapUnavailable;
  if (roadmapModuleCompleted(module)) return l.roadmapCompleted;
  return module.status == RoadmapModuleStatus.inProgress
      ? l.roadmapInProgressBadge
      : l.roadmapAvailable;
}

final class RoadmapPathGeometry {
  const RoadmapPathGeometry({
    required this.start,
    required this.center,
    required this.end,
  });
  final double start, center, end;
}

final class RoadmapPathStage extends StatelessWidget {
  const RoadmapPathStage({
    required this.stage,
    required this.current,
    required this.first,
    required this.onTap,
    this.geometry,
    super.key,
  });
  final OnboardingMilestone stage;
  final bool current, first;
  final VoidCallback onTap;
  final RoadmapPathGeometry? geometry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l = context.l10n;
    final compact = MediaQuery.textScalerOf(context).scale(14) > 20;
    final path =
        geometry ??
        const RoadmapPathGeometry(start: .18, center: .18, end: .82);
    final right = path.center > .5;
    final locked = !roadmapStageAllows(stage);
    final completed =
        stage.isCompleted == true || stage.status?.toUpperCase() == 'COMPLETED';
    final accent = locked ? colors.onSurfaceVariant : colors.primary;
    final extent = compact ? 64.0 : 80.0;
    final percent = roadmapDisplayPercent(stage.progressPercent);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomPaint(
          painter: _StageStem(
            path.center,
            accent.withValues(alpha: .25),
            first,
            extent / 2 + 12,
          ),
          child: InkWell(
            key: ValueKey('roadmapWeek-${stage.weekNumber}'),
            onTap: onTap,
            overlayColor: WidgetStatePropertyAll(
              colors.primary.withValues(alpha: .06),
            ),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final x = constraints.maxWidth * path.center;
                  return Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          left: right ? 8 : x + extent / 2 + 8,
                          right: right
                              ? constraints.maxWidth - x + extent / 2 + 8
                              : 8,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: extent),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                (stage.weekNumber == null
                                        ? l.roadmapMilestone
                                        : l.roadmapWeek(stage.weekNumber!))
                                    .toUpperCase(),
                                textAlign: right
                                    ? TextAlign.right
                                    : TextAlign.left,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: accent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                roadmapStageTopic(stage.title).isEmpty
                                    ? l.roadmapMilestone
                                    : roadmapStageTopic(stage.title),
                                key: ValueKey(
                                  'roadmapStageTitle-${stage.weekNumber}',
                                ),
                                textAlign: right
                                    ? TextAlign.right
                                    : TextAlign.left,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                alignment: right
                                    ? WrapAlignment.end
                                    : WrapAlignment.start,
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  if (percent != null && !locked)
                                    Text(
                                      '${NumberFormat('0.#', l.localeName).format(percent)}%',
                                      style: theme.textTheme.labelLarge
                                          ?.copyWith(color: accent),
                                    ),
                                  Text(
                                    locked
                                        ? l.roadmapLocked
                                        : completed
                                        ? l.roadmapCompleted
                                        : current
                                        ? l.roadmapInProgressBadge
                                        : l.roadmapAvailable,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: accent,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: x - extent / 2,
                        top: 0,
                        child: SizedBox(
                          key: ValueKey(
                            'roadmapStageMarker-${stage.weekNumber}',
                          ),
                          width: extent,
                          height: extent,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color.alphaBlend(
                                    accent.withValues(alpha: .10),
                                    colors.surface,
                                  ),
                                  border: Border.all(
                                    color: accent.withValues(alpha: .15),
                                    width: 2,
                                  ),
                                ),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color.alphaBlend(
                                      accent.withValues(alpha: .45),
                                      colors.surface,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Material(
                                      elevation: 0,
                                      color: locked
                                          ? colors.surfaceContainerHighest
                                          : current || completed
                                          ? colors.primary
                                          : colors.surface,
                                      shape: CircleBorder(
                                        side: BorderSide(
                                          color: accent.withValues(alpha: .3),
                                        ),
                                      ),
                                      child: Icon(
                                        locked
                                            ? Icons.lock_rounded
                                            : completed
                                            ? Icons.check_rounded
                                            : current
                                            ? Icons.flag_rounded
                                            : Icons.school_outlined,
                                        size: compact ? 26 : 32,
                                        color: !locked && (current || completed)
                                            ? colors.onPrimary
                                            : accent,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (current && !locked && percent != null)
                                CircularProgressIndicator(
                                  value: percent / 100,
                                  strokeWidth: 2.5,
                                  color: accent,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        SizedBox(
          key: ValueKey('roadmapStageConnector-${stage.weekNumber}'),
          height: compact ? 80 : 104,
          width: double.infinity,
          child: CustomPaint(
            painter: RoadmapStageCurvePainter(
              from: path.center,
              to: path.end,
              color: locked
                  ? colors.outlineVariant
                  : colors.primary.withValues(alpha: .4),
            ),
          ),
        ),
      ],
    );
  }
}

final class _StageStem extends CustomPainter {
  const _StageStem(this.center, this.color, this.first, this.markerY);
  final double center;
  final Color color;
  final bool first;
  final double markerY;
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var y = first ? markerY : 0.0; y < size.height; y += 12) {
      canvas.drawLine(
        Offset(size.width * center, y),
        Offset(size.width * center, (y + 6).clamp(0, size.height)),
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StageStem old) =>
      center != old.center ||
      color != old.color ||
      first != old.first ||
      markerY != old.markerY;
}

final class RoadmapStageCurvePainter extends CustomPainter {
  const RoadmapStageCurvePainter({
    required this.from,
    required this.to,
    required this.color,
  });
  final double from, to;
  final Color color;
  Path pathFor(Size size) => Path()
    ..moveTo(size.width * from, 0)
    ..cubicTo(
      size.width * from,
      size.height * .8,
      size.width * to,
      size.height * .2,
      size.width * to,
      size.height,
    );
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final metric in pathFor(size).computeMetrics()) {
      for (var offset = 0.0; offset < metric.length; offset += 12) {
        canvas.drawPath(
          metric.extractPath(offset, (offset + 6).clamp(0, metric.length)),
          pen,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant RoadmapStageCurvePainter old) =>
      from != old.from || to != old.to || color != old.color;
}
