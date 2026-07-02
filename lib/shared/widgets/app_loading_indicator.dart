import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({this.label, this.size = 28, super.key});

  final String? label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    return Center(
      child: Semantics(
        label: label,
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox.square(
              dimension: size,
              child: const CircularProgressIndicator(strokeWidth: 2.5),
            ),
            if (label != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
