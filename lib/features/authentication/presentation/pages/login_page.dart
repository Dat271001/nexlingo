import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/domain/validators/email_validator.dart';
import 'package:nexlingo/features/authentication/domain/validators/password_validator.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_background.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_navigation_prompt.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_primary_button.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_text_field.dart';

final class LoginPage extends StatefulWidget {
  const LoginPage({required this.loginBloc, this.onRegisterPressed, super.key});

  final LoginBloc loginBloc;
  final VoidCallback? onRegisterPressed;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

final class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  late final AnimationController _animationController;
  late final Animation<double> _headerAnimation;
  late final Animation<double> _cardAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _headerAnimation = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0, 0.72, curve: Curves.easeOutCubic),
    );
    _cardAnimation = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.08, 1, curve: Curves.easeOutCubic),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider<LoginBloc>.value(
      value: widget.loginBloc,
      child: BlocListener<LoginBloc, LoginState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          final user = state.user;
          if (state.status == LoginStatus.success && user != null) {
            context.read<SessionBloc>().add(SessionAuthenticatedDetected(user));
          }
        },
        child: AuthBackground(
          headerTitle: l10n.loginHeaderTitle,
          headerSubtitle: l10n.loginHeaderSubtitle,
          headerIcon: Icons.school_outlined,
          headerAnimation: _headerAnimation,
          cardAnimation: _cardAnimation,
          child: _LoginForm(
            emailController: _emailController,
            passwordController: _passwordController,
            onRegisterPressed: widget.onRegisterPressed,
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
        final isLoading = state.status == LoginStatus.loading;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.loginTitle,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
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
              enabled: !isLoading,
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
              enabled: !isLoading,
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
            if (state.status == LoginStatus.failure)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.space3),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.loginFailed,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.space2),
            AuthPrimaryButton(
              buttonKey: const Key('loginSubmitButton'),
              label: l10n.loginButton,
              isLoading: state.status == LoginStatus.loading,
              onPressed: () => _submit(context, state),
            ),
            const SizedBox(height: AppSpacing.space5),
            AuthNavigationPrompt(
              prompt: l10n.dontHaveAccountPrompt,
              actionLabel: l10n.createAccountPrompt,
              onPressed: widget.onRegisterPressed,
            ),
          ],
        );
      },
    );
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
    if (state.status == LoginStatus.loading) {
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
