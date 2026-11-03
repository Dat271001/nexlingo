import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

enum NexLingoCardLevel { standard, interactive, featured }

/// Opaque card hierarchy. Sections and long lists retain their own layout.
final class NexLingoCard extends StatelessWidget {
  const NexLingoCard({
    required this.child,
    this.level = NexLingoCardLevel.standard,
    this.color,
    this.shadowColor,
    this.border,
    this.borderRadius,
    super.key,
  });

  final Widget child;
  final NexLingoCardLevel level;
  final Color? color;
  final Color? shadowColor;
  final BorderSide? border;
  final BorderRadiusGeometry? borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: color ?? theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      shadowColor: shadowColor ?? theme.cardTheme.shadowColor,
      elevation: switch (level) {
        NexLingoCardLevel.standard => 0,
        NexLingoCardLevel.interactive => 1,
        NexLingoCardLevel.featured => 2,
      },
      shape: RoundedRectangleBorder(
        borderRadius:
            borderRadius ??
            BorderRadius.circular(
              level == NexLingoCardLevel.featured
                  ? AppRadius.xLarge
                  : AppRadius.large,
            ),
        side: border ?? BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: child,
    );
  }
}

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
    final color = accent ?? colors.primary;
    final radius = BorderRadius.circular(AppRadius.large);
    return Semantics(
      button: true,
      child: NexLingoCard(
        level: NexLingoCardLevel.interactive,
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
    color: Theme.of(context).colorScheme.surface,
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
    this.compact = false,
    this.iconColor,
    this.trailing,
    super.key,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool tonalIcon;
  final bool compact;
  final Color? iconColor;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: ListTile(
      enabled: onTap != null,
      contentPadding: EdgeInsets.symmetric(
        vertical: compact ? AppSpacing.space0 : AppSpacing.space1,
      ),
      dense: compact,
      minTileHeight: compact ? AppMetrics.touchTarget : 56,
      horizontalTitleGap: compact ? AppSpacing.space3 : null,
      titleTextStyle: compact ? Theme.of(context).textTheme.titleSmall : null,
      subtitleTextStyle: compact
          ? Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            )
          : null,
      leading: ExcludeSemantics(
        child: tonalIcon
            ? Container(
                width: compact ? AppSpacing.space10 : AppMetrics.touchTarget,
                height: compact ? AppSpacing.space10 : AppMetrics.touchTarget,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(
                    compact ? AppRadius.small : AppRadius.medium,
                  ),
                ),
                child: Icon(
                  icon,
                  size: compact ? AppMetrics.iconSmall : null,
                  color:
                      iconColor ??
                      Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              )
            : Icon(
                icon,
                size: compact ? AppMetrics.iconSmall : null,
                color:
                    iconColor ?? Theme.of(context).colorScheme.onSurfaceVariant,
              ),
      ),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing:
          trailing ??
          ExcludeSemantics(
            child: Icon(
              Icons.chevron_right_rounded,
              size: compact ? AppMetrics.iconSmall : null,
            ),
          ),
      onTap: onTap,
    ),
  );
}
