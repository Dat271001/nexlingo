import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class AuthSecondaryButton extends StatelessWidget {
  const AuthSecondaryButton({
    required this.label,
    required this.onPressed,
    this.buttonKey,
    this.leading,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Key? buttonKey;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Text(label, textAlign: TextAlign.center);
    return OutlinedButton(
      key: buttonKey,
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: leading == null ? colors.primary : colors.onSurface,
        backgroundColor: colors.surface,
        minimumSize: const Size(double.infinity, AppMetrics.touchTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space4,
          vertical: AppSpacing.space3,
        ),
        side: BorderSide(
          color: leading == null ? colors.primary : colors.outlineVariant,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
      ),
      child: leading == null
          ? text
          : Row(
              children: [
                SizedBox.square(
                  dimension: AppMetrics.iconSmall,
                  child: leading,
                ),
                const SizedBox(width: AppSpacing.space2),
                Expanded(child: text),
                const SizedBox(width: AppMetrics.iconSmall + AppSpacing.space2),
              ],
            ),
    );
  }
}
