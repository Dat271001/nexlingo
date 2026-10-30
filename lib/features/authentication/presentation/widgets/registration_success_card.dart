import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

import 'auth_card.dart';
import 'auth_gradient_button.dart';

final class RegistrationSuccessCard extends StatelessWidget {
  const RegistrationSuccessCard({required this.onLogin, super.key});

  final VoidCallback? onLogin;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return AuthCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            Icons.task_alt_rounded,
            size: 64,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.space5),
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              l.registrationSuccessTitle,
              key: const Key('registrationSuccessTitle'),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: AppSpacing.space3),
          Text(
            l.registrationSuccessDescription,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.space5),
          AuthGradientButton(
            buttonKey: const Key('registrationSuccessLogin'),
            label: l.authReturnToLogin,
            onPressed: onLogin,
          ),
        ],
      ),
    );
  }
}
