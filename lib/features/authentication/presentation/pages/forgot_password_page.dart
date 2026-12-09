import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/forgot_password/forgot_password_cubit.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_card.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_gradient_button.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_otp_card.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_reset_password_card.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_scaffold.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_secondary_button.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_text_field.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_data.dart';

final class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({
    required this.onLoginPressed,
    this.initialEmail = '',
    this.onResetComplete,
    super.key,
  });

  final VoidCallback onLoginPressed;
  final ValueChanged<String>? onResetComplete;
  final String initialEmail;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

final class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  AppNotificationData? _errorBanner;

  void _dismissError() {
    if (_errorBanner != null &&
        identical(AppNotification.listenable.value, _errorBanner)) {
      AppNotification.dismissCurrent();
    }
    _errorBanner = null;
  }

  late final _email = TextEditingController(text: widget.initialEmail);

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _dismissError());
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<ForgotPasswordCubit>().submit(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.failure == null) _dismissError();
        if (state.failure != null &&
            (ModalRoute.isCurrentOf(context) ?? true) &&
            TickerMode.valuesOf(context).enabled) {
          AppNotification.showError(
            message: authOtpFailure(
              context,
              state.failure!,
              state.resendFailed
                  ? l10n.authOtpResendFailed
                  : state.grantExpiresAt != null
                  ? l10n.authResetFailed
                  : state.otp != null
                  ? l10n.authOtpFailed
                  : l10n.forgotPasswordFailed,
            ),
          );
          _errorBanner = AppNotification.listenable.value;
        }
        if (state.status == ForgotPasswordStatus.success) {
          FocusScope.of(context).unfocus();
          if (widget.onResetComplete != null) {
            widget.onResetComplete!(state.email);
          } else {
            widget.onLoginPressed();
          }
          AppNotification.showSuccess(message: l10n.authResetSuccess);
        }
      },
      builder: (context, state) {
        final loading = state.status == ForgotPasswordStatus.loading;
        final cubit = context.read<ForgotPasswordCubit>();
        return PopScope(
          canPop: !state.isBusy && state.otp == null,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && !state.isBusy) cubit.restart();
          },
          child: AuthScaffold(
            backgroundKey: const Key('forgotPasswordBackground'),
            child: state.grantExpiresAt != null
                ? AuthResetPasswordCard(
                    state: state,
                    onSubmit: cubit.reset,
                    onNewCode: cubit.resend,
                    onEditEmail: cubit.restart,
                  )
                : state.otp != null
                ? AuthOtpCard(
                    status: state.otp!,
                    busy: state.isBusy,
                    invalidOtp: state.invalidOtp,
                    verifying: state.status == ForgotPasswordStatus.verifying,
                    resending: state.status == ForgotPasswordStatus.resending,
                    onVerify: cubit.verify,
                    onResend: cubit.resend,
                    onEditEmail: cubit.restart,
                  )
                : AuthCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.forgotPasswordTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: AppSpacing.space3),
                        Text(
                          l10n.forgotPasswordDescription,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.space5),
                        AuthTextField(
                          fieldKey: const Key('forgotPasswordEmailField'),
                          controller: _email,
                          enabled: !loading,
                          label: l10n.emailLabel,
                          prefixIcon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.email],
                          autocorrect: false,
                          errorText: state.invalidEmail
                              ? l10n.invalidEmail
                              : null,
                          onSubmitted: (_) => FocusScope.of(context).unfocus(),
                        ),
                        const SizedBox(height: AppSpacing.space5),
                        AuthGradientButton(
                          buttonKey: const Key('forgotPasswordSubmitButton'),
                          label: state.retryBlocked
                              ? l10n.authEmailWait
                              : l10n.forgotPasswordSendLink,
                          loading: loading,
                          onPressed: loading || state.retryBlocked
                              ? null
                              : _submit,
                        ),
                        const SizedBox(height: AppSpacing.space3),
                        AuthSecondaryButton(
                          label: l10n.authReturnToLogin,
                          onPressed: loading ? null : widget.onLoginPressed,
                        ),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }
}
