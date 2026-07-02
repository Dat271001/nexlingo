import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class AuthNavigationPrompt extends StatelessWidget {
  const AuthNavigationPrompt({
    required this.prompt,
    required this.actionLabel,
    required this.onPressed,
    super.key,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.space1,
      runSpacing: AppSpacing.space1,
      children: <Widget>[
        Text(prompt, style: textTheme.bodyMedium),
        TextButton(onPressed: onPressed, child: Text(actionLabel)),
      ],
    );
  }
}
