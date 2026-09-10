import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/domain/validators/email_validator.dart';
import 'package:nexlingo/features/authentication/domain/validators/password_validator.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/register/register_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_background.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_navigation_prompt.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_primary_button.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_text_field.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';

final class RegisterPage extends StatefulWidget {
  const RegisterPage({
    required this.registerBloc,
    required this.onRegistrationSucceeded,
    this.onLoginPressed,
    super.key,
  });

  final RegisterBloc registerBloc;
  final VoidCallback onRegistrationSucceeded;
  final VoidCallback? onLoginPressed;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

final class _RegisterPageState extends State<RegisterPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  late final AnimationController _animationController;
  late final Animation<double> _headerAnimation;
  late final Animation<double> _cardAnimation;
  bool _acceptedTerms = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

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
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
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
        child: AuthBackground(
          headerTitle: l10n.registerHeaderTitle,
          headerSubtitle: l10n.registerHeaderSubtitle,
          headerIcon: Icons.school_outlined,
          headerAnimation: _headerAnimation,
          cardAnimation: _cardAnimation,
          compact: true,
          child: _form(context),
        ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    return BlocBuilder<RegisterBloc, RegisterState>(
      builder: (context, state) {
        final l10n = context.l10n;
        final nameError =
            state.wasSubmitted && _nameController.text.trim().isEmpty
            ? l10n.requiredField
            : null;
        final emailError =
            state.wasSubmitted &&
                EmailValidator.validate(_emailController.text) != null
            ? l10n.invalidEmail
            : null;
        final passwordError =
            state.wasSubmitted &&
                PasswordValidator.validate(_passwordController.text) != null
            ? l10n.invalidPassword
            : null;
        final confirmError =
            state.wasSubmitted &&
                _confirmController.text != _passwordController.text
            ? l10n.passwordMismatch
            : null;
        final termsError = state.wasSubmitted && !_acceptedTerms
            ? l10n.termsRequired
            : null;
        final hasLocalValidationErrors =
            nameError != null ||
            emailError != null ||
            passwordError != null ||
            confirmError != null ||
            termsError != null;
        final showRegisterFailure =
            state.status == RegisterStatus.failure &&
            state.failure != null &&
            !hasLocalValidationErrors;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.registerTitle,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.space1),
            Text(
              l10n.registerFormDescription,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.space4),
            AuthTextField(
              fieldKey: const Key('registerFullNameField'),
              controller: _nameController,
              label: l10n.fullNameLabel,
              prefixIcon: Icons.person_outline,
              autofillHints: const <String>[AutofillHints.name],
              textInputAction: TextInputAction.next,
              errorText: nameError,
            ),
            const SizedBox(height: AppSpacing.space3),
            AuthTextField(
              fieldKey: const Key('registerEmailField'),
              controller: _emailController,
              label: l10n.emailLabel,
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const <String>[AutofillHints.email],
              textInputAction: TextInputAction.next,
              errorText: emailError,
            ),
            const SizedBox(height: AppSpacing.space3),
            AuthTextField(
              fieldKey: const Key('registerPasswordField'),
              controller: _passwordController,
              label: l10n.passwordLabel,
              prefixIcon: Icons.lock_outline,
              obscureText: _obscurePassword,
              autofillHints: const <String>[AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
              errorText: passwordError,
              suffixIcon: IconButton(
                key: const Key('toggleRegisterPasswordVisibility'),
                tooltip: _obscurePassword
                    ? l10n.showPassword
                    : l10n.hidePassword,
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            AuthTextField(
              fieldKey: const Key('registerConfirmPasswordField'),
              controller: _confirmController,
              label: l10n.confirmPasswordLabel,
              prefixIcon: Icons.lock_outline,
              obscureText: _obscureConfirmPassword,
              autofillHints: const <String>[AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(context),
              errorText: confirmError,
              suffixIcon: IconButton(
                key: const Key('toggleRegisterConfirmPasswordVisibility'),
                tooltip: _obscureConfirmPassword
                    ? l10n.showPassword
                    : l10n.hidePassword,
                onPressed: () {
                  setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  );
                },
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: CheckboxListTile(
                value: _acceptedTerms,
                onChanged: (value) {
                  setState(() => _acceptedTerms = value ?? false);
                },
                title: Text(l10n.termsLabel),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ),
            if (termsError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.space2),
                child: Text(
                  termsError,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (showRegisterFailure)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.space2),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.registerFailed,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.space1),
            AuthPrimaryButton(
              label: l10n.registerButton,
              isLoading: state.status == RegisterStatus.loading,
              onPressed: () => _submit(context),
            ),
            const SizedBox(height: AppSpacing.space3),
            AuthNavigationPrompt(
              prompt: l10n.alreadyHaveAccountPrompt,
              actionLabel: l10n.loginButton,
              onPressed: widget.onLoginPressed,
            ),
          ],
        );
      },
    );
  }

  void _submit(BuildContext context) {
    context.read<RegisterBloc>().add(
      RegisterSubmitted(
        fullName: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        confirmPassword: _confirmController.text,
        acceptedTerms: _acceptedTerms,
      ),
    );
  }
}
