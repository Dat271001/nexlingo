import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

/// A destination preview, not a container for another card or a full list.
final class NexLingoFeatureCard extends StatelessWidget {
  const NexLingoFeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.accent,
    this.metric,
    super.key,
  });

  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  final Color? accent;
  final String? metric;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = accent ?? colors.onSurfaceVariant;
    final radius = BorderRadius.circular(AppRadius.large);
    return Semantics(
      button: true,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: colors.outlineVariant),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Row(
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: Color.alphaBlend(
                            color.withValues(alpha: .12),
                            colors.surface,
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                        child: SizedBox.square(
                          dimension: AppMetrics.touchTarget,
                          child: Icon(
                            icon,
                            color: color,
                            size: AppMetrics.icon,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.space3),
                _FeatureTitle(title: title),
                const SizedBox(height: AppSpacing.space1),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (metric != null) ...[
                  const SizedBox(height: AppSpacing.space3),
                  Text(metric!, style: theme.textTheme.labelLarge),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _FeatureTitle extends StatelessWidget {
  const _FeatureTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final style = DefaultTextStyle.of(
        context,
      ).style.merge(Theme.of(context).textTheme.titleMedium);
      final painter = TextPainter(
        text: TextSpan(text: title, style: style),
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
      )..layout();
      final wordWidth = painter.minIntrinsicWidth;
      painter.dispose();
      final text = Text(title, style: style);
      if (wordWidth <= constraints.maxWidth) return text;
      // Wrap normally first; only an unbreakable word needs fitting.
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: SizedBox(width: wordWidth, child: text),
      );
    },
  );
}

/// Flat, opaque summary band. Page sections remain unframed.
final class NexLingoSummaryBand extends StatelessWidget {
  const NexLingoSummaryBand({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: child,
    ),
  );
}

final class NexLingoNavigationRow extends StatelessWidget {
  const NexLingoNavigationRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.tonalIcon = false,
    super.key,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool tonalIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.space1),
      minTileHeight: 56,
      leading: ExcludeSemantics(
        child: tonalIcon
            ? Container(
                width: AppMetrics.touchTarget,
                height: AppMetrics.touchTarget,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                child: Icon(
                  icon,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              )
            : Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: const ExcludeSemantics(
        child: Icon(Icons.chevron_right_rounded),
      ),
      onTap: onTap,
    ),
  );
}
