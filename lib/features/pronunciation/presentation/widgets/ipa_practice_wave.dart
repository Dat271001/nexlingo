import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';

/// Static, inexpensive section separator matching the IPA practice reference.
final class IpaPracticeWave extends StatelessWidget {
  const IpaPracticeWave({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: AppSpacing.space6,
      width: double.infinity,
      child: CustomPaint(
        painter: _WavePainter(
          context.appColors.primarySubtle,
          context.appColors.progressSoft,
        ),
      ),
    ),
  );
}

final class _WavePainter extends CustomPainter {
  const _WavePainter(this.surface, this.accent);
  final Color surface, accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final back = Path()
      ..moveTo(0, h * .8)
      ..cubicTo(w * .4, -h * .5, w * .55, h * 1.6, w, 0)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(back, Paint()..color = accent);
    final front = Path()
      ..moveTo(0, h)
      ..cubicTo(w * .4, 0, w * .6, h * 1.5, w, h * .4)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(front, Paint()..color = surface);
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) =>
      oldDelegate.surface != surface || oldDelegate.accent != accent;
}
