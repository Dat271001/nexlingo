import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_notification_data.dart';

final class AppNotificationBanner extends MaterialBanner {
  AppNotificationBanner({
    required this.data,
    required this.onDismissed,
    this.onAction,
    Key? key,
  }) : super(
         key: key ?? const Key('appNotificationBanner'),
         content: Builder(
           builder: (context) {
             final variant = _AppNotificationVariant.from(context, data.type);
             return _AppNotificationCard(
               data: data,
               variant: variant,
               onDismissed: onDismissed,
               onAction: onAction,
             );
           },
         ),
         actions: const <Widget>[SizedBox.shrink()],
         margin: EdgeInsets.zero,
         padding: EdgeInsets.zero,
         leadingPadding: EdgeInsets.zero,
         backgroundColor: Colors.transparent,
         surfaceTintColor: Colors.transparent,
         shadowColor: Colors.transparent,
         dividerColor: Colors.transparent,
         elevation: 0,
         minActionBarHeight: 0,
       );

  final AppNotificationData data;
  final VoidCallback onDismissed;
  final VoidCallback? onAction;
}

final class _AppNotificationCard extends StatelessWidget {
  const _AppNotificationCard({
    required this.data,
    required this.variant,
    required this.onDismissed,
    required this.onAction,
  });

  final AppNotificationData data;
  final _AppNotificationVariant variant;
  final VoidCallback onDismissed;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final maxSurfaceHeight = (MediaQuery.sizeOf(context).height * 0.45)
        .clamp(160.0, 360.0)
        .toDouble();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space3,
        AppSpacing.space4,
        AppSpacing.space2,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxSurfaceHeight),
        child: Material(
          key: const Key('appNotificationSurface'),
          color: variant.background,
          elevation: 6,
          shadowColor: AppColors.neutral900.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.large),
          clipBehavior: Clip.antiAlias,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: variant.border),
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space4,
                  vertical: AppSpacing.space3,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Semantics(
                      container: true,
                      label: variant.semanticLabel,
                      child: ExcludeSemantics(
                        child: Icon(
                          variant.icon,
                          key: Key('appNotificationIcon-${data.type.name}'),
                          color: variant.accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space3),
                    Expanded(
                      child: _AppNotificationText(
                        data: data,
                        foreground: variant.foreground,
                        muted: variant.muted,
                        actionColor: variant.accent,
                        onAction: onAction,
                      ),
                    ),
                    if (data.dismissible) ...<Widget>[
                      const SizedBox(width: AppSpacing.space2),
                      IconButton(
                        key: const Key('appNotificationCloseButton'),
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonTooltip,
                        onPressed: onDismissed,
                        icon: Icon(Icons.close_rounded, color: variant.muted),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _AppNotificationText extends StatelessWidget {
  const _AppNotificationText({
    required this.data,
    required this.foreground,
    required this.muted,
    required this.actionColor,
    required this.onAction,
  });

  final AppNotificationData data;
  final Color foreground;
  final Color muted;
  final Color actionColor;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (data.title != null) ...<Widget>[
          Text(
            data.title!,
            style: textTheme.titleSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.space1),
        ],
        Text(
          data.message,
          style: textTheme.bodyMedium?.copyWith(color: foreground),
        ),
        if (data.actionLabel != null && onAction != null) ...<Widget>[
          const SizedBox(height: AppSpacing.space2),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const Key('appNotificationActionButton'),
              style: TextButton.styleFrom(foregroundColor: actionColor),
              onPressed: onAction,
              child: Text(data.actionLabel!),
            ),
          ),
        ],
      ],
    );
  }
}

final class _AppNotificationVariant {
  const _AppNotificationVariant({
    required this.icon,
    required this.semanticLabel,
    required this.background,
    required this.border,
    required this.accent,
    required this.foreground,
    required this.muted,
  });

  final IconData icon;
  final String semanticLabel;
  final Color background;
  final Color border;
  final Color accent;
  final Color foreground;
  final Color muted;

  factory _AppNotificationVariant.from(
    BuildContext context,
    AppNotificationType type,
  ) {
    final theme = Theme.of(context);
    final appColors =
        theme.extension<AppColorScheme>() ??
        (theme.brightness == Brightness.dark
            ? AppColorScheme.dark()
            : AppColorScheme.light());
    final colorScheme = theme.colorScheme;
    return switch (type) {
      AppNotificationType.error => _AppNotificationVariant(
        icon: Icons.error_outline_rounded,
        semanticLabel: context.l10n.notificationErrorLabel,
        background: colorScheme.errorContainer,
        border: colorScheme.error.withValues(alpha: 0.25),
        accent: colorScheme.error,
        foreground: colorScheme.onErrorContainer,
        muted: colorScheme.onErrorContainer.withValues(alpha: 0.72),
      ),
      AppNotificationType.success => _AppNotificationVariant(
        icon: Icons.check_circle_outline_rounded,
        semanticLabel: context.l10n.notificationSuccessLabel,
        background: theme.brightness == Brightness.dark
            ? appColors.success.withValues(alpha: 0.16)
            : AppColors.successBackground,
        border: appColors.success.withValues(alpha: 0.28),
        accent: appColors.success,
        foreground: appColors.body,
        muted: appColors.muted,
      ),
      AppNotificationType.warning => _AppNotificationVariant(
        icon: Icons.warning_amber_rounded,
        semanticLabel: context.l10n.notificationWarningLabel,
        background: theme.brightness == Brightness.dark
            ? appColors.warning.withValues(alpha: 0.18)
            : AppColors.warningBackground,
        border: appColors.warning.withValues(alpha: 0.3),
        accent: appColors.warning,
        foreground: appColors.body,
        muted: appColors.muted,
      ),
    };
  }
}
