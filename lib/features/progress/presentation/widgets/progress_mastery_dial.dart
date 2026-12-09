import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';

/// Precision radial mastery gauge encoding server mastery on a true 0..100 arc.
/// Null or non-positive mastery leaves the active arc unfilled.
final class ProgressMasteryDial extends StatelessWidget {
  const ProgressMasteryDial({
    required this.cefr,
    required this.mastery,
    this.diameter = 120,
    this.compact = false,
    super.key,
  });

  final String? cefr;
  final double? mastery;
  final double diameter;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final colors = theme.colorScheme;
    final hasCefr = cefr != null && cefr!.trim().isNotEmpty;
    final clamped = mastery != null && mastery!.isFinite
        ? mastery!.clamp(0.0, 100.0)
        : null;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final textScaler = MediaQuery.textScalerOf(context);
    final dialTextScaler = textScaler.clamp(maxScaleFactor: 1.35);
    final effectiveDiameter = textScaler.scale(14) > 18
        ? diameter + 14
        : diameter;

    final centerLabel = MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: dialTextScaler),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasCefr) ...[
            Text(
              'CEFR',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: appColors.muted,
              ),
            ),
            const SizedBox(height: 2),
          ],
          Text(
            hasCefr ? cefr! : context.l10n.progressNoData,
            textAlign: TextAlign.center,
            style: hasCefr
                ? theme.textTheme.headlineLarge?.copyWith(
                    fontSize: compact ? 30 : 36,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                    letterSpacing: -0.8,
                    color: appColors.title,
                  )
                : theme.textTheme.labelMedium?.copyWith(
                    color: appColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
          ),
        ],
      ),
    );

    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(
          begin: disableAnimations ? (clamped ?? 0) : 0,
          end: clamped ?? 0,
        ),
        duration: disableAnimations || clamped == null
            ? Duration.zero
            : const Duration(milliseconds: 560),
        curve: Curves.easeOutCubic,
        builder: (context, animatedValue, child) => CustomPaint(
          painter: _MasteryDialPainter(
            value: clamped == null ? null : animatedValue,
            primary: colors.primary,
            primaryDeep: appColors.link,
            track: appColors.progressSoft.withValues(
              alpha: theme.brightness == Brightness.dark ? .55 : .65,
            ),
            tickColor: colors.outlineVariant.withValues(alpha: .85),
            surface: colors.surface,
            strokeWidth: compact ? 8.5 : 10,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: effectiveDiameter,
              minHeight: effectiveDiameter,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 18 : 22,
                vertical: compact ? 20 : 24,
              ),
              child: Center(child: child),
            ),
          ),
        ),
        child: centerLabel,
      ),
    );
  }
}

final class _MasteryDialPainter extends CustomPainter {
  const _MasteryDialPainter({
    required this.value,
    required this.primary,
    required this.primaryDeep,
    required this.track,
    required this.tickColor,
    required this.surface,
    required this.strokeWidth,
  });

  final double? value;
  final Color primary;
  final Color primaryDeep;
  final Color track;
  final Color tickColor;
  final Color surface;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final shortest = math.min(size.width, size.height);
    final radius = shortest / 2 - strokeWidth / 2 - 4;
    if (radius <= 8) return;
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);
    const startAngle = math.pi * 0.75;
    const totalSweep = math.pi * 1.5;

    // Subtle precision scale ticks outside the track (0%, 25%, 50%, 75%, 100%).
    final tickPaint = Paint()
      ..color = tickColor
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;
    final innerTick = radius + strokeWidth / 2 + 2.5;
    final outerTick = innerTick + 3;
    for (var i = 0; i <= 4; i++) {
      final angle = startAngle + totalSweep * (i / 4);
      final dir = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + dir * innerTick,
        center + dir * outerTick,
        tickPaint,
      );
    }

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawArc(rect, startAngle, totalSweep, false, trackPaint);

    if (value == null || value! <= 0) return;

    final normalized = (value! / 100).clamp(0.0, 1.0);
    final activeSweep = totalSweep * normalized;
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: totalSweep,
        transform: const GradientRotation(startAngle),
        colors: [Color.lerp(track, primary, .55)!, primary, primaryDeep],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(rect);
    canvas.drawArc(rect, startAngle, activeSweep, false, arcPaint);

    // Crisp instrument endpoint marker.
    final tipAngle = startAngle + activeSweep;
    final tip =
        center + Offset(math.cos(tipAngle), math.sin(tipAngle)) * radius;
    canvas.drawCircle(tip, strokeWidth * 0.28, Paint()..color = surface);
  }

  @override
  bool shouldRepaint(_MasteryDialPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.primary != primary ||
      oldDelegate.primaryDeep != primaryDeep ||
      oldDelegate.track != track ||
      oldDelegate.tickColor != tickColor ||
      oldDelegate.surface != surface ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// Subtle vector contour lines giving editorial depth to the Hero surface.
final class ProgressHeroBackdrop extends StatelessWidget {
  const ProgressHeroBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _HeroBackdropPainter(
            lineColor: theme.colorScheme.primary.withValues(
              alpha: dark ? .08 : .055,
            ),
            washColor: theme.colorScheme.primary.withValues(
              alpha: dark ? .06 : .035,
            ),
          ),
        ),
      ),
    );
  }
}

final class _HeroBackdropPainter extends CustomPainter {
  const _HeroBackdropPainter({
    required this.lineColor,
    required this.washColor,
  });

  final Color lineColor;
  final Color washColor;

  @override
  void paint(Canvas canvas, Size size) {
    final anchor = Offset(size.width * 0.92, -size.height * 0.18);
    canvas.drawCircle(
      anchor,
      size.shortestSide * 0.72,
      Paint()..color = washColor,
    );

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = lineColor;
    for (final factor in const [0.58, 0.86, 1.14]) {
      canvas.drawCircle(anchor, size.shortestSide * factor, stroke);
    }
  }

  @override
  bool shouldRepaint(_HeroBackdropPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor || oldDelegate.washColor != washColor;
}
