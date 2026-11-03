import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';

/// The arc encodes server mastery, not CEFR thresholds. Unknown stays unfilled.
final class ProfileAbilityGauge extends StatelessWidget {
  const ProfileAbilityGauge({
    required this.cefr,
    required this.mastery,
    super.key,
  });
  final String? cefr;
  final double? mastery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final diameter = math.min(180.0, constraints.maxWidth);
        final label = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.profileGaugeLevel,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              cefr?.trim().isNotEmpty == true
                  ? cefr!
                  : context.l10n.progressNoData,
              key: const Key('profileCefr'),
              textAlign: TextAlign.center,
              style: cefr == null
                  ? theme.textTheme.titleSmall
                  : theme.textTheme.displayLarge?.copyWith(
                      fontSize: 40,
                      height: 1.2,
                    ),
            ),
          ],
        );
        // Natural text height prevents large fonts/unknown labels clipping the arc.
        return CustomPaint(
          painter: _GaugePainter(
            value: mastery,
            primary: theme.colorScheme.primary,
            track: theme.colorScheme.primaryContainer,
            surface: theme.colorScheme.surface,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: diameter,
              minWidth: diameter,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Center(child: label),
            ),
          ),
        );
      },
    );
  }
}

final class _GaugePainter extends CustomPainter {
  const _GaugePainter({
    required this.value,
    required this.primary,
    required this.track,
    required this.surface,
  });
  final double? value;
  final Color primary, track, surface;
  @override
  void paint(Canvas canvas, Size size) {
    final diameter = math.min(size.width, size.height);
    final radius = diameter / 2 - 10;
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);
    const start = math.pi * .75, sweep = math.pi * 1.5;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawArc(rect, start, sweep, false, paint);
    if (value == null || value! <= 0) return;
    final angle = sweep * (value! / 100).clamp(0.0, 1.0);
    paint.shader = SweepGradient(
      startAngle: 0,
      endAngle: sweep,
      transform: const GradientRotation(start),
      colors: [Color.lerp(track, primary, .25)!, primary, primary],
      stops: const [0, .6, 1],
    ).createShader(rect);
    canvas.drawArc(rect, start, angle, false, paint);
    canvas.drawCircle(
      center +
          Offset(math.cos(start + angle), math.sin(start + angle)) * radius,
      2.8,
      Paint()..color = surface,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) =>
      value != oldDelegate.value ||
      primary != oldDelegate.primary ||
      track != oldDelegate.track ||
      surface != oldDelegate.surface;
}
