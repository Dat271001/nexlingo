import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/navigation/app_external_links.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/domain/validators/email_validator.dart';
import 'package:nexlingo/features/authentication/domain/validators/password_validator.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/register/register_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_card.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_gradient_button.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_scaffold.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_secondary_button.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_text_field.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/registration_legal_notice.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';

final class RegisterPage extends StatefulWidget {
  const RegisterPage({
    required this.registerBloc,
    required this.onRegistrationSucceeded,
    this.onLoginPressed,
    this.openExternalLink = openAppExternalLink,
    super.key,
  });

  final RegisterBloc registerBloc;
  final VoidCallback onRegistrationSucceeded;
  final VoidCallback? onLoginPressed;
  final Future<bool> Function(Uri) openExternalLink;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

final class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  late final _fieldFocus = Listenable.merge([
    _nameFocus,
    _emailFocus,
    _passwordFocus,
    _confirmFocus,
  ]);

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocProvider<RegisterBloc>.value(
      value: widget.registerBloc,
      child: BlocListener<RegisterBloc, RegisterState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          if (state.status == RegisterStatus.success) {
            AppNotification.showSuccess(message: l10n.registerSuccessMessage);
            widget.onRegistrationSucceeded();
          }
        },
        child: Builder(
          builder: (context) => ListenableBuilder(
            listenable: _fieldFocus,
            builder: (context, child) => AuthScaffold(
              backgroundKey: const Key('registerBackground'),
              keyboardCardLift:
                  [
                    _nameFocus,
                    _emailFocus,
                    _passwordFocus,
                    _confirmFocus,
                  ].any((node) => node.hasFocus)
                  ? AppSpacing.space16
                  : 0,
              child: child!,
            ),
            child: _RegisterCard(
              nameFocus: _nameFocus,
              emailFocus: _emailFocus,
              passwordFocus: _passwordFocus,
              confirmFocus: _confirmFocus,
              nameController: _nameController,
              emailController: _emailController,
              passwordController: _passwordController,
              confirmController: _confirmController,
              obscurePassword: _obscurePassword,
              obscureConfirmPassword: _obscureConfirmPassword,
              onTogglePassword: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
              onToggleConfirmPassword: () {
                setState(() {
                  _obscureConfirmPassword = !_obscureConfirmPassword;
                });
              },
              onFieldEdited: () {
                if (widget.registerBloc.state.wasSubmitted) {
                  setState(() {});
                }
              },
              onSubmit: () => _submit(context),
              onLoginPressed: widget.onLoginPressed,
              openExternalLink: widget.openExternalLink,
            ),
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    context.read<RegisterBloc>().add(
      RegisterSubmitted(
        fullName: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        confirmPassword: _confirmController.text,
      ),
    );
  }
}

final class _RegisterCard extends StatelessWidget {
  const _RegisterCard({
    required this.nameFocus,
    required this.emailFocus,
    required this.passwordFocus,
    required this.confirmFocus,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmController,
    required this.obscurePassword,
    required this.obscureConfirmPassword,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
    required this.onFieldEdited,
    required this.onSubmit,
    required this.onLoginPressed,
    required this.openExternalLink,
  });

  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmController;
  final FocusNode nameFocus, emailFocus, passwordFocus, confirmFocus;

  final bool obscurePassword;
  final bool obscureConfirmPassword;

  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;
  final VoidCallback onFieldEdited;
  final VoidCallback onSubmit;
  final VoidCallback? onLoginPressed;
  final Future<bool> Function(Uri) openExternalLink;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegisterBloc, RegisterState>(
      builder: (context, state) {
        final l10n = context.l10n;

        final nameError =
            state.wasSubmitted && nameController.text.trim().isEmpty
            ? l10n.requiredField
            : null;

        final emailError =
            state.wasSubmitted &&
                EmailValidator.validate(emailController.text) != null
            ? l10n.invalidEmail
            : null;

        final passwordError =
            state.wasSubmitted &&
                PasswordValidator.validate(passwordController.text) != null
            ? l10n.invalidPassword
            : null;

        final confirmError =
            state.wasSubmitted &&
                confirmController.text != passwordController.text
            ? l10n.passwordMismatch
            : null;

        final hasLocalValidationErrors =
            nameError != null ||
            emailError != null ||
            passwordError != null ||
            confirmError != null;

        final showRegisterFailure =
            state.status == RegisterStatus.failure &&
            state.failure != null &&
            !hasLocalValidationErrors;

        final isLoading = state.status == RegisterStatus.loading;

        final theme = Theme.of(context);
        return PopScope(
          canPop: !isLoading,
          child: AuthCard(
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.registerTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  Text(
                    l10n.registerFormDescription,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.space5),
                  AuthTextField(
                    compact: true,
                    fieldKey: const Key('registerFullNameField'),
                    focusNode: nameFocus,
                    onSubmitted: (_) => emailFocus.requestFocus(),
                    controller: nameController,
                    enabled: !isLoading,
                    autofillHints: const [AutofillHints.name],
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    label: l10n.fullNameLabel,
                    prefixIcon: Icons.person_outline_rounded,
                    errorText: nameError,
                    onChanged: (_) => onFieldEdited(),
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  AuthTextField(
                    compact: true,
                    fieldKey: const Key('registerEmailField'),
                    focusNode: emailFocus,
                    onSubmitted: (_) => passwordFocus.requestFocus(),
                    controller: emailController,
                    enabled: !isLoading,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    textCapitalization: TextCapitalization.none,
                    autocorrect: false,
                    textInputAction: TextInputAction.next,
                    label: l10n.emailLabel,
                    prefixIcon: Icons.mail_outline_rounded,
                    errorText: emailError,
                    onChanged: (_) => onFieldEdited(),
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  AuthTextField(
                    compact: true,
                    fieldKey: const Key('registerPasswordField'),
                    focusNode: passwordFocus,
                    onSubmitted: (_) => confirmFocus.requestFocus(),
                    controller: passwordController,
                    enabled: !isLoading,
                    obscureText: obscurePassword,
                    autocorrect: false,
                    enableSuggestions: false,
                    autofillHints: const [AutofillHints.newPassword],
                    textInputAction: TextInputAction.next,
                    label: l10n.passwordLabel,
                    prefixIcon: Icons.lock_outline_rounded,
                    errorText: passwordError,
                    suffixIcon: IconButton(
                      key: const Key('toggleRegisterPasswordVisibility'),
                      tooltip: obscurePassword
                          ? l10n.showPassword
                          : l10n.hidePassword,
                      onPressed: isLoading ? null : onTogglePassword,
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: AppMetrics.iconSmall,
                      ),
                    ),
                    onChanged: (_) => onFieldEdited(),
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  AuthTextField(
                    compact: true,
                    fieldKey: const Key('registerConfirmPasswordField'),
                    focusNode: confirmFocus,
                    controller: confirmController,
                    enabled: !isLoading,
                    obscureText: obscureConfirmPassword,
                    autocorrect: false,
                    enableSuggestions: false,
                    autofillHints: const [AutofillHints.newPassword],
                    textInputAction: TextInputAction.done,
                    label: l10n.confirmPasswordLabel,
                    prefixIcon: Icons.verified_user_outlined,
                    errorText: confirmError,
                    suffixIcon: IconButton(
                      key: const Key('toggleRegisterConfirmPasswordVisibility'),
                      tooltip: obscureConfirmPassword
                          ? l10n.showPassword
                          : l10n.hidePassword,
                      onPressed: isLoading ? null : onToggleConfirmPassword,
                      icon: Icon(
                        obscureConfirmPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: AppMetrics.iconSmall,
                      ),
                    ),
                    onChanged: (_) => onFieldEdited(),
                  ),
                  if (showRegisterFailure)
                    AppErrorFeedback(
                      message: l10n.registerFailed,
                      errorIdentity: state.failure,
                    ),
                  const SizedBox(height: AppSpacing.space4),
                  AuthGradientButton(
                    buttonKey: const Key('registerSubmitButton'),
                    label: l10n.registerButton,
                    loading: isLoading,
                    onPressed: isLoading ? null : onSubmit,
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  AuthSecondaryButton(
                    buttonKey: const Key('registerLoginButton'),
                    label:
                        '${l10n.alreadyHaveAccountPrompt} ${l10n.loginButton}',
                    onPressed: isLoading ? null : onLoginPressed,
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  RegistrationLegalNotice(
                    enabled: !isLoading,
                    openExternalLink: openExternalLink,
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
