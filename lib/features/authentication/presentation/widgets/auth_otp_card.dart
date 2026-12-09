import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/domain/entities/email_request_limit.dart';
import 'package:nexlingo/features/authentication/presentation/email_otp_status.dart';
import 'package:pinput/pinput.dart';
import 'auth_card.dart';
import 'auth_gradient_button.dart';

final class AuthOtpCard extends StatefulWidget {
  const AuthOtpCard({
    required this.status,
    required this.onVerify,
    required this.onResend,
    required this.onEditEmail,
    this.busy = false,
    this.verifying = false,
    this.resending = false,
    this.invalidOtp = false,
    super.key,
  });
  final EmailOtpStatus status;
  final bool busy, verifying, resending, invalidOtp;
  final ValueChanged<String> onVerify;
  final VoidCallback onResend, onEditEmail;

  @override
  State<AuthOtpCard> createState() => _AuthOtpCardState();
}

final class _AuthOtpCardState extends State<AuthOtpCard> {
  final code = TextEditingController();
  final codeFocus = FocusNode();
  bool editedAfterInvalid = false;
  late final Timer timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didUpdateWidget(AuthOtpCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status.expiresAt != widget.status.expiresAt ||
        oldWidget.status.email != widget.status.email) {
      code.clear();
      editedAfterInvalid = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !widget.busy) codeFocus.requestFocus();
      });
    }
    if (!oldWidget.invalidOtp && widget.invalidOtp) editedAfterInvalid = false;
  }

  @override
  void dispose() {
    timer.cancel();
    code.dispose();
    codeFocus.dispose();
    super.dispose();
  }

  void verify() {
    FocusScope.of(context).unfocus();
    if (!widget.busy && widget.status.canVerify(DateTime.now())) {
      widget.onVerify(code.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context), now = DateTime.now();
    final expired = !now.isBefore(widget.status.expiresAt);
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: AuthCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.mark_email_read_outlined,
              size: 32,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.space3),
            Text(
              l.authOtpTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              l.otpSubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              widget.status.email,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.space5),
            LayoutBuilder(
              builder: (context, constraints) {
                final pinTheme = PinTheme(
                  width: ((constraints.maxWidth - 5 * AppSpacing.space2) / 6)
                      .clamp(0, 52),
                  height: 56,
                  textStyle: theme.textTheme.titleLarge,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                    borderRadius: BorderRadius.circular(AppRadius.small),
                  ),
                );
                return Semantics(
                  label: l.authOtpLabel,
                  child: Pinput(
                    key: const Key('authOtpField'),
                    length: 6,
                    controller: code,
                    focusNode: codeFocus,
                    enabled: !widget.busy && !expired,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    enableSuggestions: false,
                    closeKeyboardWhenCompleted: false,
                    pinAnimationType: PinAnimationType.none,
                    isCursorAnimationEnabled: false,
                    defaultPinTheme: pinTheme,
                    focusedPinTheme: pinTheme.copyDecorationWith(
                      border: Border.all(
                        color: theme.colorScheme.primary,
                        width: 2,
                      ),
                    ),
                    submittedPinTheme: pinTheme.copyDecorationWith(
                      border: Border.all(color: theme.colorScheme.primary),
                    ),
                    errorPinTheme: pinTheme.copyDecorationWith(
                      border: Border.all(color: theme.colorScheme.error),
                    ),
                    forceErrorState: widget.invalidOtp && !editedAfterInvalid,
                    showErrorWhenFocused: true,
                    errorText: widget.invalidOtp && !editedAfterInvalid
                        ? l.authOtpInvalid
                        : null,
                    errorTextStyle: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() => editedAfterInvalid = true),
                    onTapOutside: (_) => codeFocus.unfocus(),
                    onSubmitted: (_) => codeFocus.unfocus(),
                  ),
                );
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: const Key('authOtpResend'),
                style: const ButtonStyle(
                  side: WidgetStatePropertyAll(BorderSide.none),
                  shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
                  backgroundColor: WidgetStatePropertyAll(Colors.transparent),
                  padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(vertical: AppSpacing.space3),
                  ),
                ),
                onPressed: widget.busy || !widget.status.canResend(now)
                    ? null
                    : widget.onResend,
                child: Text(
                  widget.status.canResend(now)
                      ? l.authOtpResend
                      : '${l.authOtpResend} (${authRemaining(widget.status.blockedUntil != null && widget.status.blockedUntil!.isAfter(widget.status.resendAt) ? widget.status.blockedUntil! : widget.status.resendAt, now)})',
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            Text(
              expired
                  ? l.authOtpExpired
                  : l.authOtpExpires(
                      authRemaining(widget.status.expiresAt, now),
                    ),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: expired
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.space4),
            AuthGradientButton(
              buttonKey: const Key('authOtpVerify'),
              label: l.authOtpVerify,
              loading: widget.verifying,
              onPressed: widget.busy || !widget.status.canVerify(now)
                  ? null
                  : verify,
            ),
            const SizedBox(height: AppSpacing.space2),
            TextButton(
              key: const Key('authOtpEditEmail'),
              onPressed: widget.busy ? null : widget.onEditEmail,
              child: Text(l.authOtpEditEmail),
            ),
          ],
        ),
      ),
    );
  }
}

String authRemaining(DateTime deadline, DateTime now) {
  final seconds = ((deadline.difference(now).inMilliseconds + 999) ~/ 1000)
      .clamp(0, 8640000000000);
  return '${(seconds ~/ 60).toString().padLeft(2, '0')}:'
      '${(seconds % 60).toString().padLeft(2, '0')}';
}

String authOtpFailure(
  BuildContext context,
  AppFailure failure,
  String fallback,
) {
  final l = context.l10n;
  if (failure.cause is EmailRequestLimit) return l.authEmailRateLimited;
  if (failure.cause case EmailAuthError(:final code)) {
    return switch (code) {
      1006 => l.authResetExpired,
      1012 => l.authOtpIncorrect,
      1013 => l.authOtpExpired,
      1014 => l.authOtpAttemptsExceeded,
      1017 => l.authRegistrationExpired,
      2002 => l.authEmailExists,
      2003 => l.authPhoneExists,
      _ => fallback,
    };
  }
  return switch (failure.code) {
    AppErrorCode.networkUnavailable => l.errorNetworkConnection,
    AppErrorCode.timeout => l.authRequestTimeout,
    _ => fallback,
  };
}
