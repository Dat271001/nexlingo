import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

enum NexLingoDialogResult { primary, secondary }

Future<NexLingoDialogResult?> showNexLingoDialog({
  required BuildContext context,
  required String title,
  required String primaryLabel,
  String? message,
  Widget? body,
  String? secondaryLabel,
  IconData? icon,
  bool destructive = false,
  bool barrierDismissible = true,
  Key? dialogKey,
  Key? primaryKey,
  Key? secondaryKey,
}) => showDialog<NexLingoDialogResult>(
  context: context,
  barrierDismissible: barrierDismissible,
  builder: (_) => NexLingoDialog(
    key: dialogKey,
    title: title,
    message: message,
    body: body,
    icon: icon,
    primaryLabel: primaryLabel,
    secondaryLabel: secondaryLabel,
    destructive: destructive,
    primaryKey: primaryKey,
    secondaryKey: secondaryKey,
  ),
);

final class NexLingoDialog extends StatelessWidget {
  const NexLingoDialog({
    required this.title,
    required this.primaryLabel,
    this.message,
    this.body,
    this.secondaryLabel,
    this.icon,
    this.destructive = false,
    this.primaryKey,
    this.secondaryKey,
    super.key,
  }) : assert(message == null || body == null);

  final String title;
  final String primaryLabel;
  final String? message;
  final Widget? body;
  final String? secondaryLabel;
  final IconData? icon;
  final bool destructive;
  final Key? primaryKey;
  final Key? secondaryKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.large),
    );
    const buttonPadding = EdgeInsets.symmetric(
      horizontal: AppSpacing.space4,
      vertical: AppSpacing.space3,
    );
    return Dialog(
      constraints: const BoxConstraints(maxWidth: AppMetrics.modalWidth),
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space4,
        vertical: AppSpacing.space6,
      ),
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.space6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (icon != null) ...[
              ExcludeSemantics(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Icon(
                    icon,
                    color: destructive ? colors.error : colors.primary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space3),
            ],
            Semantics(
              namesRoute: true,
              header: true,
              child: Text(title, style: theme.textTheme.titleLarge),
            ),
            if (message != null || body != null) ...[
              const SizedBox(height: AppSpacing.space3),
              DefaultTextStyle(
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                child: body ?? Text(message!),
              ),
            ],
            const SizedBox(height: AppSpacing.space6),
            LayoutBuilder(
              builder: (context, constraints) {
                final horizontal =
                    constraints.maxWidth >= 360 &&
                    MediaQuery.textScalerOf(context).scale(14) <= 18.2;
                final primary = FilledButton(
                  key: primaryKey,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 52),
                    padding: buttonPadding,
                    shape: buttonShape,
                    backgroundColor: destructive ? colors.error : null,
                    foregroundColor: destructive ? colors.onError : null,
                  ),
                  onPressed: () =>
                      Navigator.of(context).pop(NexLingoDialogResult.primary),
                  child: Text(primaryLabel, textAlign: TextAlign.center),
                );
                final secondary = secondaryLabel == null
                    ? null
                    : OutlinedButton(
                        key: secondaryKey,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 52),
                          padding: buttonPadding,
                          shape: buttonShape,
                          foregroundColor: colors.primary,
                          side: BorderSide(color: colors.outlineVariant),
                          textStyle: theme.textTheme.labelLarge,
                        ),
                        onPressed: () => Navigator.of(
                          context,
                        ).pop(NexLingoDialogResult.secondary),
                        child: Text(
                          secondaryLabel!,
                          textAlign: TextAlign.center,
                        ),
                      );
                return Flex(
                  direction: horizontal ? Axis.horizontal : Axis.vertical,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: horizontal
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.stretch,
                  spacing: AppSpacing.space3,
                  children: [
                    if (horizontal) Expanded(child: primary) else primary,
                    if (secondary != null)
                      if (horizontal) Expanded(child: secondary) else secondary,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
