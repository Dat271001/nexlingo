import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_motion.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_button_action.dart';

/// Keeps the label and target stable while the caller owns submission state.
final class NexLingoPrimaryButton extends StatelessWidget {
  const NexLingoPrimaryButton({
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.buttonKey,
    this.icon,
    this.loadingLabel,
    super.key,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final Key? buttonKey;
  final IconData? icon;
  final String? loadingLabel;

  @override
  Widget build(BuildContext context) => NexLingoButtonAction(
    onPressed: onPressed,
    loading: loading,
    haptic: !AppMotion.reducedMotion(context),
    builder: (context, onPressed, loading) => SizedBox(
      width: double.infinity,
      child: FilledButton(
        key: buttonKey,
        style: ButtonStyle(
          backgroundBuilder: (context, states, child) {
            if (states.contains(WidgetState.disabled)) return child!;
            return CustomPaint(
              foregroundPainter: _ButtonEdge(
                Theme.of(context).colorScheme.shadow.withValues(alpha: .23),
                states.contains(WidgetState.pressed) ? 1 : 3,
              ),
              child: child,
            );
          },
          foregroundBuilder: (context, states, child) {
            if (AppMotion.reducedMotion(context)) {
              return child ?? const SizedBox.shrink();
            }
            return AnimatedScale(
              scale: states.contains(WidgetState.pressed) ? .98 : 1,
              duration: AppMotion.press,
              curve: AppMotion.curve,
              child: child,
            );
          },
        ),
        onPressed: onPressed,
        child: Row(
          children: [
            SizedBox.square(
              dimension: AppMetrics.iconSmall,
              child: loading
                  ? CircularProgressIndicator(
                      key: const ValueKey<String>('loading'),
                      strokeWidth: 2,
                      semanticsLabel: loadingLabel ?? label,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : icon == null
                  ? null
                  : Icon(icon, size: AppMetrics.iconSmall),
            ),
            const SizedBox(width: AppSpacing.space2),
            Expanded(
              child: loadingLabel == null
                  ? Text(label, textAlign: TextAlign.center)
                  : Stack(
                      alignment: Alignment.center,
                      children: [
                        ExcludeSemantics(
                          excluding: loading,
                          child: Opacity(
                            opacity: loading ? 0 : 1,
                            child: Text(label, textAlign: TextAlign.center),
                          ),
                        ),
                        ExcludeSemantics(
                          excluding: !loading,
                          child: Opacity(
                            opacity: loading ? 1 : 0,
                            child: Text(
                              loadingLabel!,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(width: AppMetrics.iconSmall + AppSpacing.space2),
          ],
        ),
      ),
    ),
  );
}

/// Solid lower lip; no shadow blur, extra layout space or moving hit target.
final class _ButtonEdge extends CustomPainter {
  const _ButtonEdge(this.color, this.depth);
  final Color color;
  final double depth;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = Radius.circular(AppRadius.large);
    final bounds = Offset.zero & size;
    final base = RRect.fromRectAndRadius(bounds, radius);
    final face = RRect.fromRectAndRadius(
      Rect.fromLTRB(0, 0, bounds.right, bounds.bottom - depth),
      radius,
    );
    canvas.drawDRRect(base, face, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ButtonEdge old) =>
      old.depth != depth || old.color != color;
}
