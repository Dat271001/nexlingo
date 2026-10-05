import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/app_network_image.dart';

/// Avatar presentation only; image validation, loading and caching stay shared.
final class AppAvatar extends StatelessWidget {
  const AppAvatar({
    this.url,
    this.size = AppMetrics.touchTarget,
    this.initials,
    this.fallback,
    this.backgroundColor,
    this.semanticLabel,
    super.key,
  });

  final String? url, initials, semanticLabel;
  final double size;
  final Widget? fallback;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final letters = initials?.trim();
    final content = Center(
      child:
          fallback ??
          (letters?.isNotEmpty == true
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.space2),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(letters!, style: theme.textTheme.labelSmall),
                  ),
                )
              : Icon(
                  Icons.person_outline,
                  size: AppMetrics.iconSmall,
                  color: theme.colorScheme.onSurface,
                )),
    );
    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: ColoredBox(
          color: backgroundColor ?? theme.colorScheme.surfaceContainerHigh,
          child: AppNetworkImage(
            url: url,
            width: size,
            height: size,
            semanticLabel: semanticLabel,
            placeholder: content,
            errorWidget: content,
          ),
        ),
      ),
    );
  }
}
