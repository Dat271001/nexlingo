import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';

/// Static decorative artwork bounded by its AppBar or SliverAppBar parent.
final class NexLingoArtisticAppBarBackground extends StatelessWidget {
  const NexLingoArtisticAppBarBackground({super.key});

  @override
  Widget build(BuildContext context) => const IgnorePointer(
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ArtisticAppBarPainter(),
          child: SizedBox.expand(),
        ),
      ),
    ),
  );
}

final class _ArtisticAppBarPainter extends CustomPainter {
  const _ArtisticAppBarPainter();

  static const _medium = Color(0xFF1764CC);
  static const _bright = Color(0xFF3688F5);
  static const _highlight = Color(0xFF82C4FF);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final w = size.width, h = size.height;
    canvas.save();
    canvas.clipRect(bounds);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.blue90, _medium, AppColors.primary],
          stops: [0, .55, 1],
        ).createShader(bounds),
    );

    // Accents stay below the main title field, including on short toolbars.
    final backWave = Path()
      ..moveTo(0, h * .80)
      ..cubicTo(w * .18, h * .48, w * .30, h * 1.15, w * .59, h * .86)
      ..cubicTo(w * .78, h * .66, w * .86, h * .54, w, h * .70)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      backWave,
      Paint()
        ..shader = LinearGradient(
          colors: [
            AppColors.blue100.withValues(alpha: .28),
            _bright.withValues(alpha: .65),
          ],
        ).createShader(bounds),
    );
    final ribbon = Path()
      ..moveTo(0, h * .92)
      ..cubicTo(w * .17, h * .64, w * .35, h * 1.07, w * .60, h * .90)
      ..cubicTo(w * .77, h * .78, w * .82, h * .64, w, h * .82)
      ..cubicTo(w * .82, h * .72, w * .76, h * .91, w * .61, h * .97)
      ..cubicTo(w * .34, h * 1.12, w * .17, h * .76, 0, h * .96)
      ..close();
    canvas.drawPath(
      ribbon,
      Paint()
        ..shader = LinearGradient(
          colors: [
            _bright.withValues(alpha: .10),
            _highlight.withValues(alpha: .76),
            _highlight.withValues(alpha: .08),
          ],
          stops: const [0, .62, 1],
        ).createShader(bounds),
    );
    final frontWave = Path()
      ..moveTo(0, h * .98)
      ..cubicTo(w * .24, h * .90, w * .41, h * 1.13, w * .66, h * .98)
      ..cubicTo(w * .82, h * .88, w * .92, h * .82, w, h * .88)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(frontWave, Paint()..color = _bright.withValues(alpha: .48));

    final bookWidth = math.min(76.0, w * .18);
    final bookHeight = math.min(26.0, h * .27);
    canvas.save();
    canvas.translate(w * .79, h * .97);
    for (final direction in [-1.0, 1.0]) {
      canvas.save();
      canvas.scale(direction, 1);
      final page = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(
          bookWidth * .18,
          -bookHeight * .42,
          bookWidth * .5,
          -bookHeight * .14,
        )
        ..lineTo(bookWidth * .43, -bookHeight * .94)
        ..quadraticBezierTo(
          bookWidth * .18,
          -bookHeight * 1.10,
          0,
          -bookHeight * .75,
        )
        ..close();
      final pageBounds = Rect.fromLTRB(0, -bookHeight * 1.1, bookWidth * .5, 0);
      canvas.drawPath(
        page.shift(const Offset(0, 1.5)),
        Paint()
          ..color = AppColors.blue90.withValues(alpha: .85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(
        page,
        Paint()
          ..shader = LinearGradient(
            colors: [
              AppColors.blue50.withValues(alpha: .85),
              Colors.white.withValues(alpha: .90),
              AppColors.blue30.withValues(alpha: .82),
            ],
            stops: const [0, .55, 1],
          ).createShader(pageBounds),
      );
      canvas.drawPath(
        page,
        Paint()
          ..color = Colors.white.withValues(alpha: .65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .8
          ..strokeJoin = StrokeJoin.round,
      );
      final ink = Paint()
        ..color = _medium.withValues(alpha: .40)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .75
        ..strokeCap = StrokeCap.round;
      for (final fraction in [.35, .53, .71]) {
        canvas.drawPath(
          Path()
            ..moveTo(bookWidth * .06, -bookHeight * fraction)
            ..quadraticBezierTo(
              bookWidth * .23,
              -bookHeight * (fraction + .24),
              bookWidth * .39,
              -bookHeight * (fraction + .12),
            ),
          ink,
        );
      }
      canvas.restore();
    }
    canvas.drawLine(
      Offset(0, -bookHeight * .75),
      Offset.zero,
      Paint()
        ..color = Colors.white.withValues(alpha: .75)
        ..strokeWidth = .8,
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ArtisticAppBarPainter oldDelegate) => false;
}
