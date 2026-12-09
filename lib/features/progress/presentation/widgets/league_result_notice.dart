import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/features/notifications/domain/notification_item.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';

Future<void> showLeagueResultNotice(
  BuildContext context,
  NotificationItem item,
) async {
  final colors = Theme.of(context).colorScheme;
  await showNexLingoDialog(
    context: context,
    icon: Icons.emoji_events_outlined,
    title: item.title.isEmpty ? context.l10n.leagueResultTitle : item.title,
    primaryLabel: MaterialLocalizations.of(context).closeButtonLabel,
    message: item.message,
    leading: MediaQuery.disableAnimationsOf(context)
        ? null
        : RepaintBoundary(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              builder: (_, t, child) => CustomPaint(
                painter: _Bursts(t, colors.primary, colors.tertiary),
                child: child,
              ),
              child: SizedBox(
                width: 120,
                height: 44,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Icon(
                    Icons.emoji_events_outlined,
                    size: 32,
                    color: colors.primary,
                  ),
                ),
              ),
            ),
          ),
  );
}

class _Bursts extends CustomPainter {
  const _Bursts(this.t, this.blue, this.accent);
  final double t;
  final Color blue, accent;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final p = ((t - i * .1) / .8).clamp(0.0, 1.0);
      final center = Offset(
        size.width * (.4 + .22 * i),
        size.height * (i.isEven ? .4 : .62),
      );
      pen.color = (i.isEven ? blue : accent).withValues(alpha: .55 * (1 - p));
      for (var ray = 0; ray < 8; ray++) {
        final direction = Offset.fromDirection(ray * math.pi / 4 + i);
        canvas.drawLine(
          center + direction * (p * 16),
          center + direction * (p * 22),
          pen,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Bursts old) =>
      old.t != t || old.blue != blue || old.accent != accent;
}
