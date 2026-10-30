import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/domain/validators/password_validator.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/forgot_password/forgot_password_cubit.dart';
import 'auth_card.dart';
import 'auth_gradient_button.dart';
import 'auth_text_field.dart';

final class AuthResetPasswordCard extends StatefulWidget {
  const AuthResetPasswordCard({
    required this.state,
    required this.onSubmit,
    required this.onNewCode,
    required this.onEditEmail,
    super.key,
  });
  final ForgotPasswordState state;
  final void Function(String password, String confirm) onSubmit;
  final VoidCallback onNewCode, onEditEmail;
  @override
  State<AuthResetPasswordCard> createState() => _AuthResetPasswordCardState();
}

final class _AuthResetPasswordCardState extends State<AuthResetPasswordCard> {
  final password = TextEditingController(), confirm = TextEditingController();
  bool hide = true, hideConfirm = true;
  late final Timer timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer.cancel();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context), s = widget.state;
    final now = DateTime.now();
    final expired = !now.isBefore(s.grantExpiresAt!);
    final blocked =
        s.otp?.blockedUntil != null && now.isBefore(s.otp!.blockedUntil!);
    void submit() {
      FocusScope.of(context).unfocus();
      if (!s.isBusy && !expired && !blocked) {
        widget.onSubmit(password.text, confirm.text);
      }
    }

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: AuthCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.lock_reset_rounded,
              size: 32,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.space3),
            Text(
              l.authResetTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              s.email,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.space4),
            AuthTextField(
              fieldKey: const Key('resetPasswordField'),
              controller: password,
              label: l.newPasswordLabel,
              prefixIcon: Icons.lock_outline,
              enabled: !s.isBusy && !expired,
              obscureText: hide,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
              autocorrect: false,
              enableSuggestions: false,
              errorText:
                  s.passwordSubmitted &&
                      PasswordValidator.validate(password.text) != null
                  ? l.invalidPassword
                  : null,
              onChanged: (_) => setState(() {}),
              suffixIcon: IconButton(
                tooltip: hide ? l.showPassword : l.hidePassword,
                onPressed: s.isBusy ? null : () => setState(() => hide = !hide),
                icon: Icon(
                  hide
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            AuthTextField(
              fieldKey: const Key('resetConfirmPasswordField'),
              controller: confirm,
              label: l.confirmPasswordLabel,
              prefixIcon: Icons.lock_outline,
              enabled: !s.isBusy && !expired,
              obscureText: hideConfirm,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              enableSuggestions: false,
              errorText: s.passwordSubmitted && password.text != confirm.text
                  ? l.passwordMismatch
                  : null,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => FocusScope.of(context).unfocus(),
              suffixIcon: IconButton(
                tooltip: hideConfirm ? l.showPassword : l.hidePassword,
                onPressed: s.isBusy
                    ? null
                    : () => setState(() => hideConfirm = !hideConfirm),
                icon: Icon(
                  hideConfirm
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            Text(
              expired ? l.authResetExpired : l.authPasswordRules,
              style: theme.textTheme.bodySmall?.copyWith(
                color: expired
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.space4),
            AuthGradientButton(
              buttonKey: const Key('resetPasswordSubmit'),
              label: l.authResetSubmit,
              loading: s.status == ForgotPasswordStatus.resetting,
              onPressed: s.isBusy || expired || blocked ? null : submit,
            ),
            const SizedBox(height: AppSpacing.space2),
            TextButton(
              key: const Key('resetPasswordNewCode'),
              onPressed: s.isBusy || s.otp?.canResend(now) != true
                  ? null
                  : widget.onNewCode,
              child: Text(
                s.status == ForgotPasswordStatus.resending
                    ? l.authOtpSending
                    : l.authOtpNewCode,
              ),
            ),
            TextButton(
              onPressed: s.isBusy ? null : widget.onEditEmail,
              child: Text(l.authOtpEditEmail),
            ),
          ],
        ),
      ),
    );
  }
}
