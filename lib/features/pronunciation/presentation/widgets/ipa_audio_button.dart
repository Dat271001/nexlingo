import 'package:flutter/material.dart';

final class IpaAudioButton extends StatelessWidget {
  const IpaAudioButton({
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.tooltip,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = enabled ? onPressed : null;
    return Tooltip(
      message: tooltip ?? label,
      child: OutlinedButton.icon(
        onPressed: effectiveOnPressed,
        icon: Icon(
          effectiveOnPressed == null
              ? Icons.volume_off_outlined
              : Icons.volume_up_outlined,
        ),
        label: Text(label),
      ),
    );
  }
}
