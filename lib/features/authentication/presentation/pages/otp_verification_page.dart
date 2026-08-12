import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/otp_verification/otp_verification_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';

final class OtpVerificationPage extends StatefulWidget {
  const OtpVerificationPage({required this.otpVerificationBloc, super.key});

  final OtpVerificationBloc otpVerificationBloc;

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

final class _OtpVerificationPageState extends State<OtpVerificationPage> {
  final TextEditingController _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OtpVerificationBloc>.value(
      value: widget.otpVerificationBloc,
      child: BlocListener<OtpVerificationBloc, OtpVerificationState>(
        listener: (context, state) {
          final user = state.user;
          if (state.status == OtpVerificationStatus.success && user != null) {
            context.read<SessionBloc>().add(SessionAuthenticatedDetected(user));
          }
        },
        child: Scaffold(
          appBar: AppBar(),
          body: SafeArea(
            top: false,
            child: ResponsiveBuilder(
              builder: (context, info) {
                return SingleChildScrollView(
                  padding: ContentConstraints.pagePadding(info.width).copyWith(
                    bottom:
                        ContentConstraints.pagePadding(info.width).bottom +
                        info.viewInsets.bottom,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: ContentConstraints.formMaxWidth,
                      ),
                      child: _form(context),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    return BlocBuilder<OtpVerificationBloc, OtpVerificationState>(
      builder: (context, state) {
        final l10n = context.l10n;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.otpTitle,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.otpSubtitle),
            const SizedBox(height: AppSpacing.xl),
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              autofillHints: const <String>[AutofillHints.oneTimeCode],
              maxLength: 6,
              decoration: InputDecoration(labelText: l10n.otpLabel),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: state.status == OtpVerificationStatus.loading
                  ? null
                  : () {
                      context.read<OtpVerificationBloc>().add(
                        OtpSubmitted(otp: _otpController.text),
                      );
                    },
              child: Text(l10n.verifyOtpButton),
            ),
            TextButton(
              onPressed: () {
                context.read<OtpVerificationBloc>().add(
                  const OtpResendRequested(),
                );
              },
              child: Text(l10n.resendOtpButton),
            ),
          ],
        );
      },
    );
  }
}
