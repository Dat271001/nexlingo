import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';

enum NexLingoNoticeTone { information, success, warning, error }

/// Informational inline feedback. Errors use the shared transient banner.
final class NexLingoNotice extends StatelessWidget {
  const NexLingoNotice({
    required this.message,
    this.tone = NexLingoNoticeTone.information,
    this.action,
    super.key,
  });
  final String message;
  final NexLingoNoticeTone tone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    if (tone == NexLingoNoticeTone.error) {
      return AppErrorFeedback(
        message: message,
        child: action ?? const SizedBox.shrink(),
      );
    }
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;
    final (surface, accent, icon) = switch (tone) {
      NexLingoNoticeTone.information => (
        semantic.infoSurface,
        semantic.info,
        Icons.info_outline,
      ),
      NexLingoNoticeTone.success => (
        semantic.successSurface,
        semantic.success,
        Icons.check_circle_outline,
      ),
      NexLingoNoticeTone.warning => (
        semantic.warningSurface,
        semantic.warning,
        Icons.warning_amber_rounded,
      ),
      NexLingoNoticeTone.error => (
        colors.errorContainer,
        colors.error,
        Icons.error_outline,
      ),
    };
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          border: Border.all(color: accent.withValues(alpha: .2)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(child: Icon(icon, color: accent)),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(message, style: theme.textTheme.bodyMedium),
                    if (action != null) ...[
                      const SizedBox(height: AppSpacing.space2),
                      action!,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
