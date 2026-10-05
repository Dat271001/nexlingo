import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';

final class IpaAudioButton extends StatelessWidget {
  const IpaAudioButton({
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.tooltip,
    this.iconOnly = false,
    this.showIcon = true,
    this.style,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final String? tooltip;
  final bool iconOnly;
  final bool showIcon;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = enabled ? onPressed : null;
    if (iconOnly) {
      return SizedBox.square(
        dimension: AppMetrics.touchTarget,
        child: IconButton(
          tooltip: tooltip ?? label,
          onPressed: effectiveOnPressed,
          iconSize: AppMetrics.iconSmall,
          icon: Icon(
            effectiveOnPressed == null
                ? Icons.volume_off_outlined
                : Icons.volume_up_outlined,
          ),
        ),
      );
    }
    return Tooltip(
      message: tooltip ?? label,
      child: showIcon
          ? OutlinedButton.icon(
              style: style,
              onPressed: effectiveOnPressed,
              icon: Icon(
                effectiveOnPressed == null
                    ? Icons.volume_off_outlined
                    : Icons.volume_up_outlined,
              ),
              label: Text(label, textAlign: TextAlign.center),
            )
          : OutlinedButton(
              style: style,
              onPressed: effectiveOnPressed,
              child: Text(label, textAlign: TextAlign.center),
            ),
    );
  }
}
