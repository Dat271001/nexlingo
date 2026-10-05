import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class AuthTextField extends StatelessWidget {
  const AuthTextField({
    required this.controller,
    required this.label,
    required this.prefixIcon,
    this.fieldKey,
    this.focusNode,
    this.errorText,
    this.keyboardType,
    this.autofillHints,
    this.textInputAction,
    this.obscureText = false,
    this.enabled = true,
    this.suffixIcon,
    this.onChanged,
    this.onSubmitted,
    this.compact = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.textCapitalization = TextCapitalization.none,
    super.key,
  });

  final Key? fieldKey;
  final FocusNode? focusNode;
  final TextEditingController controller;
  final String label;
  final IconData prefixIcon;
  final String? errorText;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool enabled;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool compact;
  final bool autocorrect;
  final bool enableSuggestions;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.large),
      borderSide: BorderSide(color: colors.outlineVariant),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: compact ? AppMetrics.touchTarget : 54,
      ),
      child: TextField(
        key: fieldKey,
        controller: controller,
        focusNode: focusNode,
        keyboardType: keyboardType,
        autofillHints: autofillHints,
        textInputAction: textInputAction,
        obscureText: obscureText,
        enabled: enabled,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        autocorrect: autocorrect,
        enableSuggestions: enableSuggestions,
        textCapitalization: textCapitalization,
        style: compact
            ? theme.textTheme.bodyMedium?.copyWith(color: colors.onSurface)
            : null,
        decoration: compact
            ? InputDecoration(
                hintText: label,
                hintMaxLines: 4,
                hintStyle: theme.textTheme.bodyMedium,
                error: errorText == null ? null : Text(errorText!),
                prefixIcon: Icon(prefixIcon, size: AppMetrics.iconSmall),
                suffixIcon: suffixIcon,
                filled: true,
                fillColor: colors.surfaceContainerLow,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space4,
                  vertical: AppSpacing.space3,
                ),
                isDense: true,
                border: border,
                enabledBorder: border,
                disabledBorder: border,
                focusedBorder: border.copyWith(
                  borderSide: BorderSide(color: colors.primary),
                ),
                errorBorder: border.copyWith(
                  borderSide: BorderSide(color: colors.error),
                ),
                focusedErrorBorder: border.copyWith(
                  borderSide: BorderSide(color: colors.error),
                ),
              )
            : InputDecoration(
                labelText: label,
                errorText: errorText,
                prefixIcon: Icon(prefixIcon),
                suffixIcon: suffixIcon,
              ),
      ),
    );
  }
}
