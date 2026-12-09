import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Samples arrive on the recorder clock. Repaint the meter once per change;
/// no idle ticker, synthetic waveform or per-bar layout pass.
final class AudioLevelMeter extends StatelessWidget {
  const AudioLevelMeter({
    required this.levels,
    required this.color,
    required this.height,
    this.width = double.infinity,
    this.barWidth,
    super.key,
  });
  final List<double> levels;
  final Color color;
  final double height, width;
  final double? barWidth;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SizedBox(
      height: height,
      width: width,
      child: CustomPaint(painter: _MeterPainter(levels, color, barWidth)),
    ),
  );
}

final class _MeterPainter extends CustomPainter {
  const _MeterPainter(this.levels, this.color, this.barWidth);
  final List<double> levels;
  final Color color;
  final double? barWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (levels.isEmpty || size.isEmpty) return;
    final step = size.width / levels.length;
    final width = (barWidth ?? step - 2).clamp(0.0, step);
    final paint = Paint()..color = color;
    for (var i = 0; i < levels.length; i++) {
      final h = levels[i].clamp(0.0, 1.0) * size.height;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset((i + .5) * step, size.height / 2),
            width: width,
            height: h,
          ),
          Radius.circular(width / 2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_MeterPainter old) =>
      old.color != color ||
      old.barWidth != barWidth ||
      !listEquals(old.levels, levels);
}
