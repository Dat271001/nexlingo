import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_loader.dart';

final class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({this.label, this.size = 28, super.key});

  final String? label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          NexLingoLoader(size: size, showBrand: false, semanticLabel: label),
          if (label != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            ExcludeSemantics(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
