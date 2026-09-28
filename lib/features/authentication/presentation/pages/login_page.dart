import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/domain/entities/oauth_failure.dart';
import 'package:nexlingo/features/authentication/domain/validators/email_validator.dart';
import 'package:nexlingo/features/authentication/domain/validators/password_validator.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_navigation_prompt.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_primary_button.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_text_field.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';
import 'package:nexlingo/shared/widgets/nexlingo_notice.dart';

final class LoginPage extends StatefulWidget {
  const LoginPage({required this.loginBloc, this.onRegisterPressed, super.key});

  final LoginBloc loginBloc;
  final VoidCallback? onRegisterPressed;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

final class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.loginBloc.add(const LoginOAuthCallbackResumed());
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginBloc>.value(
      value: widget.loginBloc,
      child: BlocListener<LoginBloc, LoginState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          final user = state.user;
          if (state.status == LoginStatus.success && user != null) {
            context.read<SessionBloc>().add(
              SessionAuthenticatedDetected(user, snapshot: state.snapshot),
            );
          }
        },
        child: Scaffold(
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(AppSpacing.space5),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppMetrics.modalWidth,
                    ),
                    child: AutofillGroup(
                      child: _LoginForm(
                        emailController: _emailController,
                        passwordController: _passwordController,
                        onRegisterPressed: widget.onRegisterPressed,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _LoginForm extends StatefulWidget {
  const _LoginForm({
    required this.emailController,
    required this.passwordController,
    required this.onRegisterPressed,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback? onRegisterPressed;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

final class _LoginFormState extends State<_LoginForm> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginBloc, LoginState>(
      builder: (context, state) {
        final l10n = context.l10n;
        final resolving =
            context.watch<SessionBloc>().state is SessionOnboardingResolving;
        final isLoading = state.isBusy || resolving;
        final googleLoading = switch (state.oauthPhase) {
          OAuthPhase.openingBrowser ||
          OAuthPhase.waitingForCallback ||
          OAuthPhase.exchangingCode => true,
          OAuthPhase.authenticated => resolving,
          _ => false,
        };
        final passwordLoading =
            state.status == LoginStatus.loading ||
            (resolving && state.oauthPhase == OAuthPhase.idle);
        return PopScope(
          canPop: !isLoading,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: AppSpacing.space6),
              Row(
                children: [
                  const NexLingoMascot(
                    animate: false,
                    size: AppMetrics.appBarHeight,
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: Text(
                      'NexLingo',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space8),
              Text(
                l10n.loginTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.space2),
              Text(
                l10n.loginFormDescription,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.space6),
              AuthTextField(
                fieldKey: const Key('loginEmailField'),
                controller: widget.emailController,
                label: l10n.emailLabel,
                prefixIcon: Icons.mail_outline,
                autofillHints: const <String>[AutofillHints.email],
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                enabled: state.status != LoginStatus.loading,
                errorText: _emailValidationMessage(context, state),
                onChanged: (_) => _onCredentialEdited(context),
              ),
              const SizedBox(height: AppSpacing.space4),
              AuthTextField(
                fieldKey: const Key('loginPasswordField'),
                controller: widget.passwordController,
                label: l10n.passwordLabel,
                prefixIcon: Icons.lock_outline,
                obscureText: state.obscurePassword,
                autofillHints: const <String>[AutofillHints.password],
                textInputAction: TextInputAction.done,
                enabled: state.status != LoginStatus.loading,
                onChanged: (_) => _onCredentialEdited(context),
                onSubmitted: (_) => _submit(context, state),
                errorText: _passwordValidationMessage(context, state),
                suffixIcon: IconButton(
                  key: const Key('toggleLoginPasswordVisibility'),
                  tooltip: state.obscurePassword
                      ? l10n.showPassword
                      : l10n.hidePassword,
                  onPressed: () => context.read<LoginBloc>().add(
                    const LoginPasswordVisibilityToggled(),
                  ),
                  icon: Icon(
                    state.obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space6),
              if (state.failure != null) ...[
                NexLingoNotice(
                  key: const Key('loginErrorNotice'),
                  tone: NexLingoNoticeTone.error,
                  message: _failureMessage(context, state),
                ),
                const SizedBox(height: AppSpacing.space4),
              ],
              AuthPrimaryButton(
                buttonKey: const Key('loginSubmitButton'),
                label: l10n.loginButton,
                loadingLabel: l10n.loginInProgress,
                isLoading: passwordLoading,
                onPressed: isLoading ? null : () => _submit(context, state),
              ),
              const SizedBox(height: AppSpacing.space5),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space4,
                    ),
                    child: Text(
                      l10n.authOr,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: AppSpacing.space5),
              Semantics(
                liveRegion: googleLoading,
                child: OutlinedButton(
                  key: const Key('loginGoogleButton'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.onSurface,
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    minimumSize: const Size.fromHeight(AppMetrics.buttonHeight),
                  ),
                  onPressed: isLoading
                      ? null
                      : () {
                          FocusScope.of(context).unfocus();
                          context.read<LoginBloc>().add(
                            const LoginGoogleRequested(),
                          );
                        },
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: AppMetrics.iconSmall,
                        child: googleLoading
                            ? CircularProgressIndicator(
                                strokeWidth: 2,
                                semanticsLabel: l10n.loginInProgress,
                              )
                            : null,
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      Expanded(
                        child: Text(
                          l10n.loginWithGoogle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(
                        width: AppMetrics.iconSmall + AppSpacing.space2,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space5),
              AuthNavigationPrompt(
                prompt: l10n.dontHaveAccountPrompt,
                actionLabel: l10n.createAccountPrompt,
                onPressed: isLoading ? null : widget.onRegisterPressed,
              ),
            ],
          ),
        );
      },
    );
  }

  String _failureMessage(BuildContext context, LoginState state) {
    final l10n = context.l10n;
    return switch (state.failure?.cause) {
      OAuthFailure.expired => l10n.oauthSessionExpired,
      OAuthFailure.accountLocked => l10n.oauthAccountLocked,
      OAuthFailure.invalidCallback ||
      OAuthFailure.unavailable => l10n.oauthLoginFailed,
      _ => switch (state.failure?.code) {
        AppErrorCode.networkUnavailable ||
        AppErrorCode.timeout => l10n.oauthNetworkError,
        _ =>
          state.oauthPhase == OAuthPhase.failure
              ? l10n.oauthLoginFailed
              : l10n.loginFailed,
      },
    };
  }

  String? _emailValidationMessage(BuildContext context, LoginState state) {
    if (!state.wasSubmitted) {
      return null;
    }
    return switch (EmailValidator.validate(widget.emailController.text)) {
      EmailValidationError.empty => context.l10n.requiredField,
      EmailValidationError.invalid => context.l10n.invalidEmail,
      null => null,
    };
  }

  String? _passwordValidationMessage(BuildContext context, LoginState state) {
    if (!state.wasSubmitted) {
      return null;
    }
    return switch (PasswordValidator.validateLoginCredential(
      widget.passwordController.text,
    )) {
      PasswordValidationError.empty => context.l10n.passwordRequired,
      PasswordValidationError.tooShort ||
      PasswordValidationError.missingLetter ||
      PasswordValidationError.missingNumber => context.l10n.invalidPassword,
      null => null,
    };
  }

  void _onCredentialEdited(BuildContext context) {
    final loginBloc = context.read<LoginBloc>();
    final state = loginBloc.state;
    if (state.status == LoginStatus.failure || state.failure != null) {
      loginBloc.add(const LoginFailureCleared());
    }
    if (state.wasSubmitted) {
      setState(() {});
    }
  }

  void _submit(BuildContext context, LoginState state) {
    if (state.isBusy ||
        context.read<SessionBloc>().state is SessionOnboardingResolving) {
      return;
    }

    final loginBloc = context.read<LoginBloc>()
      ..add(const LoginValidationActivated());
    final emailError = EmailValidator.validate(widget.emailController.text);
    final passwordError = PasswordValidator.validateLoginCredential(
      widget.passwordController.text,
    );
    if (emailError != null || passwordError != null) {
      return;
    }

    loginBloc.add(
      LoginSubmitted(
        email: widget.emailController.text,
        password: widget.passwordController.text,
      ),
    );
  }
}
