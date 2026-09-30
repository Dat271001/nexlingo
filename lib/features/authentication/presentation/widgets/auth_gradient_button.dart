import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class AuthGradientButton extends StatelessWidget {
  const AuthGradientButton({
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.loadingLabel,
    this.buttonKey,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final String? loadingLabel;
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final radius = BorderRadius.circular(AppRadius.large);
    return AnimatedOpacity(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMetrics.stateChange,
      opacity: enabled || loading ? 1 : .55,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            colors: [AppColors.blue70, AppColors.blue80, AppColors.blue90],
          ),
        ),
        child: FilledButton(
          key: buttonKey,
          onPressed: enabled
              ? () {
                  FocusScope.of(context).unfocus();
                  onPressed!();
                }
              : null,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            foregroundColor: AppColors.onPrimary,
            disabledForegroundColor: AppColors.onPrimary,
            shadowColor: Colors.transparent,
            elevation: 0,
            minimumSize: const Size(double.infinity, AppMetrics.touchTarget),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space4,
              vertical: AppSpacing.space3,
            ),
            shape: RoundedRectangleBorder(borderRadius: radius),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Visibility(
                visible: !loading,
                maintainState: true,
                maintainAnimation: true,
                maintainSize: true,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(child: Text(label, textAlign: TextAlign.center)),
                    const SizedBox(width: AppSpacing.space2),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: AppMetrics.iconSmall,
                    ),
                  ],
                ),
              ),
              if (loading)
                SizedBox.square(
                  dimension: AppMetrics.iconSmall,
                  child: CircularProgressIndicator(
                    key: const ValueKey<String>('loading'),
                    strokeWidth: 2,
                    color: AppColors.onPrimary,
                    semanticsLabel: loadingLabel ?? label,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
