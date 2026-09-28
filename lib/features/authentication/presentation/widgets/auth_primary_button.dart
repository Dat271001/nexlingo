import 'package:flutter/material.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';

final class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    required this.label,
    required this.isLoading,
    required this.onPressed,
    this.buttonKey,
    this.loadingLabel,
    super.key,
  });

  final Key? buttonKey;
  final String label;
  final String? loadingLabel;
  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return NexLingoPrimaryButton(
      label: label,
      loadingLabel: loadingLabel,
      loading: isLoading,
      onPressed: onPressed,
      buttonKey: buttonKey,
    );
  }
}
