import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';

/// Preserve the resting label's bounds while displaying in-button progress.
final class NexLingoButtonContent extends StatelessWidget {
  const NexLingoButtonContent({
    required this.child,
    required this.loading,
    required this.loadingLabel,
    required this.color,
    super.key,
  });

  final Widget child;
  final bool loading;
  final String loadingLabel;
  final Color color;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      ExcludeSemantics(
        excluding: loading,
        child: Opacity(opacity: loading ? 0 : 1, child: child),
      ),
      if (loading)
        SizedBox.square(
          dimension: AppMetrics.iconSmall,
          child: CircularProgressIndicator(
            key: const ValueKey<String>('loading'),
            strokeWidth: 2,
            color: color,
            semanticsLabel: loadingLabel,
          ),
        ),
    ],
  );
}
