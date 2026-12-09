import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';
import '../../domain/learning_progress.dart';
import '../progress_presentation.dart';
import 'progress_segmented_control.dart';

final class ProgressHistoryChart extends StatefulWidget {
  const ProgressHistoryChart({
    required this.history,
    required this.showMinutes,
    required this.onMetricChanged,
    super.key,
  });
  final LearningProgressHistory history;
  final bool showMinutes;
  final ValueChanged<bool> onMetricChanged;
  @override
  State<ProgressHistoryChart> createState() => _ProgressHistoryChartState();
}

final class _ProgressHistoryChartState extends State<ProgressHistoryChart>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  bool get _minutes => widget.showMinutes;
  int? _selected;
  @override
  void didUpdateWidget(ProgressHistoryChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.history.range != widget.history.range) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = context.l10n, theme = Theme.of(context);
    final colors = theme.colorScheme;
    final days = widget.history.days;
    if (days.isEmpty) return Text(l.progressNoHistory);
    final index = (_selected ?? days.length - 1).clamp(0, days.length - 1);
    final day = days[index];
    final values = days
        .map((d) => _minutes ? d.minutes?.toDouble() : d.mastery)
        .toList();
    final maximum = _minutes
        ? math.max(
            20.0,
            (values.whereType<double>().fold<double>(0, math.max) / 20).ceil() *
                20.0,
          )
        : 100.0;
    final value = values[index];
    final recorded = values.whereType<double>().toList();
    final peak = recorded.isEmpty ? null : recorded.reduce(math.max);
    final axisStyle = Theme.of(context).textTheme.labelSmall!;
    final axisLabel = TextPainter(
      text: TextSpan(text: progressNumber(context, maximum), style: axisStyle),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
    )..layout();
    final axisWidth = axisLabel.width + 12;
    axisLabel.dispose();
    final label = value == null
        ? l.progressNoData
        : _minutes
        ? l.progressDayMinutes(value.toInt())
        : '${progressNumber(context, value)} / 100';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgressSegmentedControl<bool>(
          key: const Key('progressMetricControl'),
          pill: true,
          options: {true: l.progressMinutes, false: l.progressPoints},
          icons: const {
            true: Icons.schedule_rounded,
            false: Icons.bolt_rounded,
          },
          selected: _minutes,
          onSelected: widget.onMetricChanged,
        ),
        const SizedBox(height: AppSpacing.space4),
        NexLingoCard(
          key: const Key('progressHistoryChartCard'),
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
          border: BorderSide(
            color: colors.outlineVariant.withValues(alpha: .5),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.space2,
                  runSpacing: AppSpacing.space2,
                  children: [
                    Text(
                      _minutes
                          ? l.progressDailyMinutesTitle
                          : l.progressDailyMasteryTitle,
                      style: theme.textTheme.titleSmall,
                    ),
                    if (peak != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: .05),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          l.progressPeak(
                            _minutes
                                ? l.progressDayMinutes(peak.toInt())
                                : '${progressNumber(context, peak)} / 100',
                          ),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space5),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: axisWidth,
                      height: 240,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 4; i >= 0; i--)
                            Text(
                              progressNumber(context, maximum * i / 4),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Semantics(
                        label: l.progressChartDay(
                          progressDate(context, day.date),
                          label,
                        ),
                        onIncrease: index < days.length - 1
                            ? () => setState(() => _selected = index + 1)
                            : null,
                        onDecrease: index > 0
                            ? () => setState(() => _selected = index - 1)
                            : null,
                        child: LayoutBuilder(
                          builder: (context, constraints) => GestureDetector(
                            key: const Key('progressChart'),
                            onTapDown: (event) => setState(
                              () => _selected =
                                  (event.localPosition.dx /
                                          constraints.maxWidth *
                                          days.length)
                                      .floor()
                                      .clamp(0, days.length - 1),
                            ),
                            child: RepaintBoundary(
                              child: CustomPaint(
                                size: Size(constraints.maxWidth, 240),
                                painter: _HistoryPainter(
                                  values: values,
                                  maximum: maximum,
                                  selected: index,
                                  bars: _minutes,
                                  primary: colors.primary,
                                  muted: Color.alphaBlend(
                                    colors.primary.withValues(alpha: .38),
                                    colors.surface,
                                  ),
                                  grid: colors.outlineVariant.withValues(
                                    alpha: .4,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space2),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        progressDate(context, days.first.date),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        progressDate(context, days.last.date),
                        textAlign: TextAlign.end,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        NexLingoCard(
          key: const Key('progressDayDetails'),
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
          border: BorderSide(
            color: colors.outlineVariant.withValues(alpha: .5),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton.outlined(
                      key: const Key('progressPreviousDay'),
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).previousPageTooltip,
                      onPressed: index > 0
                          ? () => setState(() => _selected = index - 1)
                          : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            l.progressDayDetailsTitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.space1),
                          Text(
                            progressDate(context, day.date),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ],
                      ),
                    ),
                    IconButton.outlined(
                      key: const Key('progressNextDay'),
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).nextPageTooltip,
                      onPressed: index < days.length - 1
                          ? () => setState(() => _selected = index + 1)
                          : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.space4),
                  child: Divider(height: 1),
                ),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style:
                      (value == null
                              ? theme.textTheme.titleMedium
                              : theme.textTheme.headlineMedium)
                          ?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                ),
                if (day.activities != null) ...[
                  const SizedBox(height: AppSpacing.space2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.event_available_outlined,
                        size: 18,
                        color: colors.primary,
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      Flexible(
                        child: Text(
                          l.progressDayActivities(day.activities!),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.space5),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: .04),
                    borderRadius: BorderRadius.circular(AppRadius.large),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.progressKeepRhythmTitle,
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          l.progressKeepRhythmBody,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                FilledButton.icon(
                  key: const Key('progressStudyToday'),
                  onPressed: () => context.push(AppRoutes.todayPlan),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                  label: Text(l.progressStudyToday),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

final class _HistoryPainter extends CustomPainter {
  const _HistoryPainter({
    required this.values,
    required this.maximum,
    required this.selected,
    required this.bars,
    required this.primary,
    required this.muted,
    required this.grid,
  });
  final List<double?> values;
  final double maximum;
  final int selected;
  final bool bars;
  final Color primary, muted, grid;
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = 6 + (size.height - 12) * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final step = size.width / values.length;
    final bottom = size.height - 6;

    if (bars) {
      final paint = Paint();
      for (var i = 0; i < values.length; i++) {
        final value = values[i];
        if (value == null) continue;
        final x = step * (i + .5);
        final y = bottom - (value / maximum).clamp(0, 1) * (size.height - 12);
        final halfWidth = math.min(13.0, step * .32);
        final rect = Rect.fromLTRB(
          x - halfWidth,
          math.min(y, bottom - 5),
          x + halfWidth,
          bottom,
        );
        if (i == selected) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              rect.inflate(2.5),
              const Radius.circular(9),
            ),
            Paint()..color = primary.withValues(alpha: .16),
          );
        }
        paint.shader = value > 0
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: i == selected
                    ? [primary, primary]
                    : [muted, primary.withValues(alpha: .72)],
              ).createShader(rect)
            : null;
        if (value == 0) paint.color = i == selected ? primary : grid;
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(7)),
          paint,
        );
        paint.shader = null;
      }
      return;
    }

    // Mastery line mode: render continuous non-null segments with subtle area fill.
    final segment = <Offset>[];
    void flushSegment() {
      if (segment.length >= 2) {
        final fillPath = Path()..moveTo(segment.first.dx, bottom);
        for (final pt in segment) {
          fillPath.lineTo(pt.dx, pt.dy);
        }
        fillPath
          ..lineTo(segment.last.dx, bottom)
          ..close();
        canvas.drawPath(
          fillPath,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                primary.withValues(alpha: .15),
                primary.withValues(alpha: .0),
              ],
            ).createShader(Rect.fromLTWH(0, 0, size.width, bottom)),
        );

        final strokePath = Path()..moveTo(segment.first.dx, segment.first.dy);
        for (var k = 1; k < segment.length; k++) {
          strokePath.lineTo(segment[k].dx, segment[k].dy);
        }
        canvas.drawPath(
          strokePath,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..color = primary,
        );
      }
      segment.clear();
    }

    for (var i = 0; i < values.length; i++) {
      final value = values[i];
      if (value == null) {
        flushSegment();
        continue;
      }
      final x = step * (i + .5);
      final y = bottom - (value / maximum).clamp(0, 1) * (size.height - 12);
      segment.add(Offset(x, y));
    }
    flushSegment();

    for (var i = 0; i < values.length; i++) {
      final value = values[i];
      if (value == null) continue;
      if (i != selected && values.length > 7) continue;
      final point = Offset(
        step * (i + .5),
        bottom - (value / maximum).clamp(0, 1) * (size.height - 12),
      );
      if (i == selected) {
        canvas.drawCircle(
          point,
          9,
          Paint()..color = primary.withValues(alpha: .16),
        );
        canvas.drawCircle(point, 5, Paint()..color = primary);
        canvas.drawCircle(point, 2.2, Paint()..color = Colors.white);
      } else {
        canvas.drawCircle(point, 3.2, Paint()..color = primary);
      }
    }
  }

  @override
  bool shouldRepaint(_HistoryPainter old) =>
      !listEquals(old.values, values) ||
      old.selected != selected ||
      old.bars != bars ||
      old.primary != primary ||
      old.muted != muted ||
      old.grid != grid ||
      old.maximum != maximum;
}
