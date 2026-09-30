import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

/// Indeterminate progress; the caller owns operation state and navigation.
final class NexLingoLoader extends StatefulWidget {
  const NexLingoLoader({
    this.size = AppMetrics.loaderSize,
    this.showBrand = true,
    this.semanticLabel,
    super.key,
  }) : assert(size > 0 && size < double.infinity);

  final double size;
  final bool showBrand;
  final String? semanticLabel;

  @override
  State<NexLingoLoader> createState() => _NexLingoLoaderState();
}

final class _NexLingoLoaderState extends State<NexLingoLoader>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _rotation = AnimationController(
    vsync: this,
    duration: AppMetrics.loaderCycle,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _syncAnimation();

  void _syncAnimation() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final animate =
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true) &&
        (lifecycle == null || lifecycle == AppLifecycleState.resumed);
    if (animate && !_rotation.isAnimating) {
      _rotation.repeat();
    } else if (!animate) {
      _rotation.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _rotation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final l10n =
        Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        lookupAppLocalizations(const Locale('en'));
    final loading = widget.semanticLabel ?? l10n.loadingLabel;
    return Semantics(
      label: widget.showBrand ? 'NexLingo, $loading' : loading,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RepaintBoundary(
              child: SizedBox.square(
                dimension: widget.size,
                child: CustomPaint(
                  painter: _LoaderPainter(
                    rotation: _rotation,
                    track: dark ? AppColors.blue100 : AppColors.blue20,
                    active: dark ? AppColors.blue50 : AppColors.blue70,
                    accent: dark ? AppColors.blue70 : AppColors.blue40,
                  ),
                ),
              ),
            ),
            if (widget.showBrand) ...[
              const SizedBox(height: AppSpacing.space4),
              const NexLingoWordmark(),
            ],
          ],
        ),
      ),
    );
  }
}

/// One baseline, also used by recovery UI when no operation is running.
final class NexLingoWordmark extends StatelessWidget {
  const NexLingoWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: 'Nex',
              style: TextStyle(
                color: dark ? AppColors.blue40 : AppColors.blue100,
              ),
            ),
            TextSpan(
              text: 'Lingo',
              style: TextStyle(
                color: dark ? AppColors.blue60 : AppColors.blue70,
              ),
            ),
          ],
        ),
        semanticsLabel: 'NexLingo',
        maxLines: 1,
        softWrap: false,
        style: theme.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

final class _LoaderPainter extends CustomPainter {
  _LoaderPainter({
    required this.rotation,
    required this.track,
    required this.active,
    required this.accent,
  }) : super(repaint: rotation);

  final Animation<double> rotation;
  final Color track, active, accent;

  @override
  void paint(Canvas canvas, Size size) {
    final diameter = math.min(size.width, size.height);
    final stroke = math.min(AppMetrics.loaderStroke, diameter / 12);
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (diameter - stroke) / 2,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawOval(rect, paint);
    final phase = rotation.value * 2 * math.pi;
    final angle = phase - math.pi / 2;
    // Matching endpoints and derivatives keep the repeated sweep seamless.
    final sweep = math.pi * (.85 + .15 * math.cos(phase));
    canvas.drawArc(rect, angle, sweep, false, paint..color = active);
    canvas.drawArc(
      rect,
      angle + math.pi * 1.35,
      math.pi * .18,
      false,
      paint..color = accent,
    );
  }

  @override
  bool shouldRepaint(covariant _LoaderPainter oldDelegate) =>
      rotation != oldDelegate.rotation ||
      track != oldDelegate.track ||
      active != oldDelegate.active ||
      accent != oldDelegate.accent;
}
