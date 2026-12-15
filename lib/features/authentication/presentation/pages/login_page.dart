import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/domain/entities/oauth_failure.dart';
import 'package:nexlingo/features/authentication/domain/validators/email_validator.dart';
import 'package:nexlingo/features/authentication/domain/validators/password_validator.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_card.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_gradient_button.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_scaffold.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_secondary_button.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_text_field.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';

final class LoginPage extends StatefulWidget {
  const LoginPage({
    required this.loginBloc,
    this.onRegisterPressed,
    this.initialEmail = '',
    this.onForgotPasswordPressed,
    super.key,
  });

  final LoginBloc loginBloc;
  final String initialEmail;
  final VoidCallback? onRegisterPressed;
  final ValueChanged<String>? onForgotPasswordPressed;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

final class _LoginPageState extends State<LoginPage> {
  late final TextEditingController _emailController = TextEditingController(
    text: widget.initialEmail,
  );

  @override
  void didUpdateWidget(LoginPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialEmail != widget.initialEmail) {
      _emailController.text = widget.initialEmail;
    }
  }

  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  late final Listenable _fieldFocus = Listenable.merge([
    _emailFocusNode,
    _passwordFocusNode,
  ]);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginBloc>.value(
      value: widget.loginBloc,
      child: ListenableBuilder(
        listenable: _fieldFocus,
        builder: (context, child) => AuthScaffold(
          backgroundKey: const Key('login-background'),
          keyboardCardLift:
              _emailFocusNode.hasFocus || _passwordFocusNode.hasFocus
              ? AppSpacing.space16
              : 0,
          child: child!,
        ),
        child: AutofillGroup(
          child: _LoginCard(
            emailController: _emailController,
            emailFocusNode: _emailFocusNode,
            passwordController: _passwordController,
            passwordFocusNode: _passwordFocusNode,
            onRegisterPressed: widget.onRegisterPressed,
            onForgotPasswordPressed: widget.onForgotPasswordPressed,
          ),
        ),
      ),
    );
  }
}

final class _LoginCard extends StatefulWidget {
  const _LoginCard({
    required this.emailController,
    required this.emailFocusNode,
    required this.passwordController,
    required this.passwordFocusNode,
    required this.onRegisterPressed,
    required this.onForgotPasswordPressed,
  });

  final TextEditingController emailController;
  final FocusNode emailFocusNode;
  final TextEditingController passwordController;
  final FocusNode passwordFocusNode;
  final VoidCallback? onRegisterPressed;
  final ValueChanged<String>? onForgotPasswordPressed;

  @override
  State<_LoginCard> createState() => _LoginCardState();
}

final class _LoginCardState extends State<_LoginCard> {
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

        final theme = Theme.of(context);
        return PopScope(
          canPop: !isLoading,
          child: AuthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.loginTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.space2),
                Text(
                  l10n.loginFormDescription,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.space5),
                AuthTextField(
                  compact: true,
                  fieldKey: const Key('loginEmailField'),
                  controller: widget.emailController,
                  focusNode: widget.emailFocusNode,
                  onSubmitted: (_) => widget.passwordFocusNode.requestFocus(),
                  enabled: state.status != LoginStatus.loading,
                  autofillHints: const [AutofillHints.email],
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  textCapitalization: TextCapitalization.none,
                  label: l10n.emailLabel,
                  prefixIcon: Icons.mail_outline_rounded,
                  errorText: _emailValidationMessage(context, state),
                  onChanged: (_) => _onCredentialEdited(context),
                ),
                const SizedBox(height: AppSpacing.space3),
                AuthTextField(
                  compact: true,
                  fieldKey: const Key('loginPasswordField'),
                  controller: widget.passwordController,
                  focusNode: widget.passwordFocusNode,
                  enabled: state.status != LoginStatus.loading,
                  autofillHints: const [AutofillHints.password],
                  obscureText: state.obscurePassword,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.done,
                  label: l10n.passwordLabel,
                  prefixIcon: Icons.lock_outline_rounded,
                  errorText: _passwordValidationMessage(context, state),
                  suffixIcon: IconButton(
                    key: const Key('toggleLoginPasswordVisibility'),
                    tooltip: state.obscurePassword
                        ? l10n.showPassword
                        : l10n.hidePassword,
                    onPressed: isLoading
                        ? null
                        : () => context.read<LoginBloc>().add(
                            const LoginPasswordVisibilityToggled(),
                          ),
                    icon: Icon(
                      state.obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: AppMetrics.iconSmall,
                    ),
                  ),
                  onChanged: (_) => _onCredentialEdited(context),
                ),
                if (!LoginBloc.googleEnabled &&
                    widget.onForgotPasswordPressed != null)
                  Text(
                    l10n.loginSetPasswordHint,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (widget.onForgotPasswordPressed != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      key: const Key('loginForgotPasswordButton'),
                      style: const ButtonStyle(
                        backgroundColor: WidgetStatePropertyAll(
                          Colors.transparent,
                        ),
                        side: WidgetStatePropertyAll(BorderSide.none),
                        shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
                        overlayColor: WidgetStatePropertyAll(
                          Colors.transparent,
                        ),
                        surfaceTintColor: WidgetStatePropertyAll(
                          Colors.transparent,
                        ),
                        splashFactory: NoSplash.splashFactory,
                        padding: WidgetStatePropertyAll(
                          EdgeInsets.symmetric(vertical: AppSpacing.space3),
                        ),
                        elevation: WidgetStatePropertyAll(0),
                        shadowColor: WidgetStatePropertyAll(Colors.transparent),
                      ),
                      onPressed: isLoading
                          ? null
                          : () {
                              FocusScope.of(context).unfocus();
                              widget.onForgotPasswordPressed?.call(
                                widget.emailController.text.trim(),
                              );
                            },
                      child: Text(l10n.forgotPasswordTitle),
                    ),
                  ),
                const SizedBox(height: AppSpacing.space5),
                if (state.failure != null)
                  AppErrorFeedback(
                    key: const Key('loginErrorNotice'),
                    message: _failureMessage(context, state),
                    errorIdentity: state.failure,
                  ),
                AuthGradientButton(
                  buttonKey: const Key('loginSubmitButton'),
                  label: l10n.loginButton,
                  loading: passwordLoading,
                  loadingLabel: l10n.loginInProgress,
                  onPressed: isLoading ? null : () => _submit(context, state),
                ),
                const SizedBox(height: AppSpacing.space4),
                AuthSecondaryButton(
                  buttonKey: const Key('loginRegisterButton'),
                  label: l10n.createAccountPrompt,
                  onPressed: isLoading ? null : widget.onRegisterPressed,
                ),
                if (LoginBloc.googleEnabled) ...[
                  const SizedBox(height: AppSpacing.space4),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space3,
                        ),
                        child: Text(
                          l10n.authOr,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  AuthSecondaryButton(
                    buttonKey: const Key('loginGoogleButton'),
                    label: l10n.loginWithGoogle,
                    onPressed: isLoading
                        ? null
                        : () {
                            FocusScope.of(context).unfocus();
                            context.read<LoginBloc>().add(
                              const LoginGoogleRequested(),
                            );
                          },
                    leading: googleLoading
                        ? CircularProgressIndicator(
                            strokeWidth: 2,
                            semanticsLabel: l10n.loginInProgress,
                          )
                        : SvgPicture.asset(
                            'assets/svg/ic_google.svg',
                            width: AppMetrics.iconSmall,
                            height: AppMetrics.iconSmall,
                            excludeFromSemantics: true,
                          ),
                  ),
                ],
              ],
            ),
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

    FocusScope.of(context).unfocus();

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
