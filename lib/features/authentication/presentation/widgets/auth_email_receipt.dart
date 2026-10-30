import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_card.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_gradient_button.dart';

final class AuthEmailReceipt extends StatelessWidget {
  const AuthEmailReceipt({
    required this.email,
    required this.description,
    required this.onLoginPressed,
    super.key,
  });

  final String email;
  final String description;
  final VoidCallback? onLoginPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return AuthCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space5),
                child: Icon(
                  Icons.mark_email_unread_outlined,
                  size: 40,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space5),
          Text(
            l10n.authCheckEmailTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.space3),
          Text(
            email,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.space3),
          Text(
            description,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.space3),
          Text(
            l10n.authCheckSpamHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.space6),
          AuthGradientButton(
            buttonKey: const Key('emailReceiptLoginButton'),
            label: l10n.authReturnToLogin,
            onPressed: onLoginPressed,
          ),
        ],
      ),
    );
  }
}
